import 'dart:async';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../errors/api_error.dart';
import 'contracts/ws_client_contract.dart';
import 'ws_message.dart';

/// Connect, auth handshake, send/receive JSON WebSocket frames.
class WsClient implements WsClientContract {
  WsClient();

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  final _messages = StreamController<Map<String, dynamic>>.broadcast();

  @override
  Stream<Map<String, dynamic>> get messages => _messages.stream;

  @override
  bool get isConnected => _channel != null;

  @override
  Future<void> connect({
    required String url,
    String? accessToken,
    String? serviceKey,
  }) async {
    await disconnect();
    _channel = WebSocketChannel.connect(Uri.parse(url));
    _subscription = _channel!.stream.listen(
      (event) {
        try {
          final msg = WsMessage.parse(event.toString());
          if (msg.ok && msg.data != null) {
            _messages.add(msg.data!);
          } else {
            _messages.addError(
              ApiError(
                code: ApiErrorCode.parse(msg.errorCode ?? 'internal_error'),
                message: msg.errorMessage ?? 'WebSocket error',
                rawCode: msg.errorCode ?? 'internal_error',
              ),
            );
          }
        } catch (e) {
          _messages.addError(e);
        }
      },
      onError: _messages.addError,
      onDone: () async {
        await disconnect();
      },
    );

    if (accessToken != null && accessToken.isNotEmpty) {
      await send(
        type: 'auth',
        channel: 'system',
        payload: {'access_token': accessToken},
      );
    } else if (serviceKey != null && serviceKey.isNotEmpty) {
      await send(
        type: 'auth',
        channel: 'system',
        payload: {'service_key': serviceKey},
      );
    }
  }

  @override
  Future<void> send({
    required String type,
    required String channel,
    Map<String, dynamic>? payload,
  }) async {
    final channel_ = _channel;
    if (channel_ == null) {
      throw StateError('Not connected');
    }
    channel_.sink.add(
      WsMessage.encodeClient(
        type: type,
        channel: channel,
        payload: payload,
      ),
    );
  }

  @override
  Future<void> disconnect() async {
    await _subscription?.cancel();
    _subscription = null;
    await _channel?.sink.close();
    _channel = null;
  }
}

/// Back-compat alias — prefer [ApiError] for new code.
typedef WsClientException = ApiError;
