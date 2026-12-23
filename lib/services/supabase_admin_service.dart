import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/supabase_config.dart';

/// طبقة مزامنة مباشرة بين لوحة التحكم وقاعدة بيانات Supabase (REST API)
class SupabaseAdminService {
  String get _rest => SupabaseConfig.restUrl;
  Map<String, String> get _headers => SupabaseConfig.headers;

  Future<List>> fetchTable(
    String table, {
    String? query,
  }) async {
    final q = (query == null || query.isEmpty) ? '' : '?$query';
    final uri = Uri.parse('$_rest/$table$q');
    final res = await http
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) return [];
    final decoded = jsonDecode(res.body);
    if (decoded is List) {
      return decoded.cast>();
    }
    return [];
  }

  Future?> insertRow(
    String table,
    Map<String, dynamic> data,
  ) async {
    final uri = Uri.parse('$_rest/$table');
    final res = await http
        .post(uri, headers: _headers, body: jsonEncode(data))
        .timeout(const Duration(seconds: 12));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final decoded = jsonDecode(res.body);
      if (decoded is List && decoded.isNotEmpty) {
        return decoded.first as Map<String, dynamic>;
      }
    }
    return null;
  }

  Future<bool> updateById(
    String table,
    String id,
    Map<String, dynamic> data,
  ) async {
    final uri = Uri.parse('$_rest/$table?id=eq.$id');
    final res = await http
        .patch(uri, headers: _headers, body: jsonEncode(data))
        .timeout(const Duration(seconds: 12));
    return res.statusCode >= 200 && res.statusCode < 300;
  }

  Future<bool> updateSettings(Map<String, dynamic> data) async {
    final uri = Uri.parse('$_rest/app_settings?id=eq.1');
    final res = await http
        .patch(uri, headers: _headers, body: jsonEncode(data))
        .timeout(const Duration(seconds: 12));
    return res.statusCode >= 200 && res.statusCode < 300;
  }

  Future<bool> deleteById(String table, String id) async {
    final uri = Uri.parse('$_rest/$table?id=eq.$id');
    final res = await http
        .delete(uri, headers: _headers)
        .timeout(const Duration(seconds: 12));
    return res.statusCode >= 200 && res.statusCode < 300;
  }
}
