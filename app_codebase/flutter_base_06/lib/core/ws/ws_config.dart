/// Default WebSocket base URLs — override with dart-define at build time.
class WsConfig {
  const WsConfig._();

  static const flaskAuthuserUrl = String.fromEnvironment(
    'WF_TEMPLATE_FLASK_WS_URL',
    defaultValue: 'ws://127.0.0.1:5000/ws/authuser',
  );

  static const dartAuthuserUrl = String.fromEnvironment(
    'WF_TEMPLATE_DART_WS_URL',
    defaultValue: 'ws://127.0.0.1:8080/ws/authuser',
  );

  static const flaskRestBase = String.fromEnvironment(
    'WF_TEMPLATE_FLASK_REST_URL',
    defaultValue: 'http://127.0.0.1:5000',
  );
}
