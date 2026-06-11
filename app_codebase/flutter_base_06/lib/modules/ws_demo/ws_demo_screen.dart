import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../core/ws/ws_client.dart';
import '../../core/ws/ws_config.dart';

class WsDemoScreen extends StatefulWidget {
  const WsDemoScreen({super.key});

  @override
  State<WsDemoScreen> createState() => _WsDemoScreenState();
}

class _WsDemoScreenState extends State<WsDemoScreen> {
  final _log = <String>[];
  final _dartClient = WsClient();
  final _flaskClient = WsClient();
  final _subs = <StreamSubscription<Map<String, dynamic>>>[];
  String? _accessToken;
  bool _busy = false;

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _dartClient.disconnect();
    _flaskClient.disconnect();
    super.dispose();
  }

  void _append(String line) {
    setState(() => _log.insert(0, line));
  }

  Future<void> _devLogin() async {
    setState(() => _busy = true);
    try {
      final uri = Uri.parse('${WsConfig.flaskRestBase}/public/auth/dev-login');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user_id': 'flutter-ws-demo'}),
      );
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (body['ok'] != true) {
        _append('dev-login failed: ${response.body}');
        return;
      }
      final data = body['data'] as Map<String, dynamic>;
      _accessToken = data['access_token']?.toString();
      _append('dev-login ok');
    } catch (e) {
      _append('dev-login error: $e');
    } finally {
      setState(() => _busy = false);
    }
  }

  Future<void> _connectBoth() async {
    if (_accessToken == null || _accessToken!.isEmpty) {
      _append('Run dev-login first');
      return;
    }
    setState(() => _busy = true);
    try {
      for (final sub in _subs) {
        await sub.cancel();
      }
      _subs.clear();
      await _connectOne('Dart', _dartClient, WsConfig.dartAuthuserUrl);
      await _connectOne('Flask', _flaskClient, WsConfig.flaskAuthuserUrl);
    } finally {
      setState(() => _busy = false);
    }
  }

  Future<void> _connectOne(
    String label,
    WsClient client,
    String url,
  ) async {
    try {
      _subs.add(
        client.messages.listen(
          (data) => _append('$label ← $data'),
          onError: (e) => _append('$label error: $e'),
        ),
      );
      await client.connect(url: url, accessToken: _accessToken);
      _append('$label connected → $url');
    } catch (e) {
      _append('$label connect error: $e');
    }
  }

  Future<void> _ping(WsClient client, String label) async {
    try {
      await client.send(type: 'ping', channel: 'system');
      _append('$label ping sent');
    } catch (e) {
      _append('$label ping error: $e');
    }
  }

  Future<void> _echo(WsClient client, String label) async {
    try {
      await client.send(
        type: 'event',
        channel: 'demo/echo',
        payload: {'text': 'hello from $label'},
      );
      _append('$label echo sent');
    } catch (e) {
      _append('$label echo error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'WebSocket demo',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        const Text(
          'Uses REST dev-login for JWT, then connects to Dart and Flask '
          '/ws/authuser with the shared protocol.',
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(
              onPressed: _busy ? null : _devLogin,
              child: const Text('1. Dev login (Flask REST)'),
            ),
            FilledButton(
              onPressed: _busy ? null : _connectBoth,
              child: const Text('2. Connect both WS'),
            ),
            OutlinedButton(
              onPressed: () => _ping(_dartClient, 'Dart'),
              child: const Text('Ping Dart'),
            ),
            OutlinedButton(
              onPressed: () => _ping(_flaskClient, 'Flask'),
              child: const Text('Ping Flask'),
            ),
            OutlinedButton(
              onPressed: () => _echo(_dartClient, 'Dart'),
              child: const Text('Echo Dart'),
            ),
            OutlinedButton(
              onPressed: () => _echo(_flaskClient, 'Flask'),
              child: const Text('Echo Flask'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Log', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ..._log.take(20).map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  line,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ),
      ],
    );
  }
}
