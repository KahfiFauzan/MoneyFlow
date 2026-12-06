import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

class AssistantClient {
  static const endpoint = String.fromEnvironment('MONEYFLOW_AI_ENDPOINT');
  bool get configured {
    final uri = Uri.tryParse(endpoint);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty && uri.userInfo.isEmpty;
  }
  Future<String> ask(String question, Map<String, Object?> summary) async {
    if (!configured) throw StateError('Endpoint AI belum dikonfigurasi.');
    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (token == null) throw StateError('Sesi sudah berakhir.');
    final response = await http.post(Uri.parse(endpoint),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token},
      body: jsonEncode({'question': question, 'summary': summary}),
    ).timeout(const Duration(seconds: 25));
    if (response.statusCode != 200) throw StateError('Layanan AI tidak tersedia.');
    final data = jsonDecode(response.body);
    if (data is! Map || data['answer'] is! String || (data['answer'] as String).trim().isEmpty) {
      throw StateError('Respons AI tidak valid.');
    }
    return (data['answer'] as String).trim();
  }
}
