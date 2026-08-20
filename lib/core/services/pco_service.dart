import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_colors.dart';

class PcoService {
  static const _appIdKey = 'pco_application_id';
  static const _secretKey = 'pco_secret';
  static const _baseUrl = 'https://api.planningcenteronline.com/services/v2';

  String? _applicationId;
  String? _secret;

  bool get isConfigured => _applicationId != null && _secret != null;

  String? get _authHeader {
    if (!isConfigured) return null;
    return 'Basic ${base64.encode(utf8.encode('$_applicationId:$_secret'))}';
  }

  Future<void> loadCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    _applicationId = prefs.getString(_appIdKey);
    _secret = prefs.getString(_secretKey);
  }

  Future<void> saveCredentials(String appId, String secret) async {
    _applicationId = appId;
    _secret = secret;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_appIdKey, appId);
    await prefs.setString(_secretKey, secret);
  }

  Future<void> clearCredentials() async {
    _applicationId = null;
    _secret = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_appIdKey);
    await prefs.remove(_secretKey);
  }

  Future<List<Map<String, dynamic>>> fetchSetlists({
    DateTime? from,
    DateTime? to,
  }) async {
    final auth = _authHeader;
    if (auth == null) return [];

    try {
      final params = <String, String>{
        'per_page': '100',
        'order': '-sort_date',
      };
      if (from != null) params['where[sort_date][gte]'] = from.toIso8601String();
      if (to != null) params['where[sort_date][lte]'] = to.toIso8601String();

      final uri = Uri.parse('$_baseUrl/service_plans').replace(queryParameters: params);
      final response = await http.get(uri, headers: {'Authorization': auth});

      if (response.statusCode != 200) return [];
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final data = body['data'] as List<dynamic>? ?? [];
      return data.map((item) {
        final attrs = item['attributes'] as Map<String, dynamic>? ?? {};
        return {
          'id': item['id'],
          'title': attrs['title'] ?? 'Untitled',
          'date': attrs['sort_date'] ?? '',
          'notes': attrs['notes'] ?? '',
        };
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchSetlistItems(String planId) async {
    final auth = _authHeader;
    if (auth == null) return [];

    try {
      final uri = Uri.parse('$_baseUrl/service_plans/$planId/items');
      final response = await http.get(uri, headers: {'Authorization': auth});
      if (response.statusCode != 200) return [];

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final data = body['data'] as List<dynamic>? ?? [];
      final items = <Map<String, dynamic>>[];
      for (final item in data) {
        final attrs = item['attributes'] as Map<String, dynamic>? ?? {};
        final itemType = attrs['item_type'] ?? '';
        if (itemType == 'song') {
          final songAttrs = attrs['song'] as Map<String, dynamic>? ?? attrs;
          items.add({
            'title': songAttrs['title'] ?? 'Untitled',
            'type': 'song',
            'key': songAttrs['key'] ?? '',
            'position': attrs['sequence'] ?? 0,
          });
        } else {
          items.add({
            'title': attrs['title'] ?? 'Untitled',
            'type': itemType,
            'key': '',
            'position': attrs['sequence'] ?? 0,
          });
        }
      }
      return items;
    } catch (_) {
      return [];
    }
  }

  static Future<void> showConfigDialog(BuildContext context, {VoidCallback? onSaved}) async {
    final appIdCtrl = TextEditingController();
    final secretCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1C1C1E),
        title: const Text('Planning Center Sync', style: TextStyle(color: Colors.white, fontSize: 15)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Enter your Planning Center Online API credentials.\n'
              'Get these from your PCO account → Developer → Personal Access Tokens.\n\n'
              'Permissions needed: Services',
              style: TextStyle(color: Colors.grey, fontSize: 12, height: 1.5),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: appIdCtrl,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: const InputDecoration(
                labelText: 'Application ID',
                labelStyle: TextStyle(color: Colors.grey, fontSize: 13),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: secretCtrl,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Secret',
                labelStyle: TextStyle(color: Colors.grey, fontSize: 13),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              if (appIdCtrl.text.isNotEmpty && secretCtrl.text.isNotEmpty) {
                Navigator.pop(ctx, {'appId': appIdCtrl.text, 'secret': secretCtrl.text});
              }
            },
            child: const Text('Save', style: TextStyle(color: AppColors.accent)),
          ),
        ],
      ),
    ).then((result) {
      if (result != null && onSaved != null) onSaved();
    });

    appIdCtrl.dispose();
    secretCtrl.dispose();
  }
}
