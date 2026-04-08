import 'dart:io';

import 'package:http/http.dart';
import 'package:test/test.dart';

void main() {
  final port = '8080';
  final host = 'http://0.0.0.0:$port';
  late Process p;

  setUp(() async {
    p = await Process.start(
      'dart',
      ['run', 'bin/app.dart'],
      environment: {'PORT': port},
    );
    // Wait for the server to start and print to stdout.
    await p.stdout.first;
  });

  tearDown(() => p.kill());

  test('Public root', () async {
    final response = await get(Uri.parse('$host/public/'));
    expect(response.statusCode, 200);
    expect(response.body, 'OK');
  });

  test('Public health', () async {
    final response = await get(Uri.parse('$host/public/health'));
    expect(response.statusCode, 200);
    expect(response.body, 'OK');
  });

  test('Authuser profile', () async {
    final response = await get(Uri.parse('$host/authuser/user/profile'));
    expect(response.statusCode, 200);
    expect(response.body, 'OK');
  });

  test('Service health', () async {
    final response = await get(Uri.parse('$host/service/health'));
    expect(response.statusCode, 200);
    expect(response.body, 'OK');
  });

  test('Service internal ping', () async {
    final response = await get(Uri.parse('$host/service/internal/ping'));
    expect(response.statusCode, 200);
    expect(response.body, 'pong');
  });

  test('404', () async {
    final response = await get(Uri.parse('$host/foobar'));
    expect(response.statusCode, 404);
  });
}
