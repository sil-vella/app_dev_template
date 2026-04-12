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
    await p.stdout.first;
  });

  tearDown(() => p.kill());

  test('placeholder root', () async {
    final response = await get(Uri.parse(host));
    expect(response.statusCode, 200);
    expect(
      response.body,
      contains('HTTP placeholder'),
    );
  });
}
