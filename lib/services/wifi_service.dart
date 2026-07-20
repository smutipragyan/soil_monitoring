import 'dart:async';
import 'dart:convert';
import 'dart:io';

class WifiService {
  Future<bool> send(String host, Map<String, dynamic> data) async {
    try {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 3);
      final request = await client
          .post(host, 80, '/data')
          .timeout(const Duration(seconds: 4));
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(data));
      final response = await request.close().timeout(
        const Duration(seconds: 4),
      );
      client.close();
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }
}
