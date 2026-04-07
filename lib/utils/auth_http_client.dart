import 'package:http/http.dart' as http;

/// HTTP client that adds Bearer token to requests for Google APIs.
class AuthHttpClient extends http.BaseClient {
  AuthHttpClient(this._token);

  final String _token;
  final http.Client _inner = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers['Authorization'] = 'Bearer $_token';
    return _inner.send(request);
  }
}
