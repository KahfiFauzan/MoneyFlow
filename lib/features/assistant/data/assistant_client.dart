import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

class AssistantReply {
  const AssistantReply(this.answer, this.source, this.model);
  final String answer, source, model;
}

class AssistantFailure implements Exception {
  const AssistantFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

class AssistantClient {
  static const endpoint = String.fromEnvironment(
    'MONEYFLOW_AI_ENDPOINT',
    defaultValue: 'https://moneyflow-assistant.fauzankahfi28.workers.dev/assistant',
  );
  bool get configured {
    final uri = Uri.tryParse(endpoint);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty && uri.userInfo.isEmpty;
  }

  static AssistantFailure statusFailure(int status) => AssistantFailure(switch (status) {
    400 => 'Data permintaan tidak diterima server (400).',
    401 => 'Sesi Firebase ditolak (401). Keluar dan masuk kembali.',
    403 => 'Origin browser tidak diizinkan (403). Periksa konfigurasi ALLOWED_ORIGINS.',
    404 => 'Endpoint Worker tidak ditemukan (404). Periksa URL /assistant.',
    429 => 'Batas permintaan tercapai (429). Coba lagi nanti.',
    503 => 'Workers AI belum tersedia (503). Periksa binding AI, model, dan kuota Cloudflare.',
    _ => 'Server AI mengembalikan HTTP $status.',
  });

  Future<T> _network<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on TimeoutException {
      throw const AssistantFailure('Waktu respons server habis. Coba lagi.');
    } on FirebaseAuthException catch (error) {
      if (error.code == 'network-request-failed') {
        throw const AssistantFailure('Tidak dapat memperbarui sesi Firebase. Periksa koneksi internet.');
      }
      throw const AssistantFailure('Sesi Firebase tidak dapat diverifikasi. Masuk kembali ke MoneyFlow.');
    } on http.ClientException {
      throw const AssistantFailure('Tidak dapat menjangkau Worker. Periksa jaringan, URL, atau izin CORS browser.');
    }
  }

  Future<void> checkHealth() async {
    if (!configured) throw const AssistantFailure('Endpoint AI belum dikonfigurasi.');
    final uri = Uri.parse(endpoint).replace(path: '/health', query: '');
    final response = await _network(() => http.get(uri).timeout(const Duration(seconds: 12)));
    if (response.statusCode != 200) throw statusFailure(response.statusCode);
    try {
      final data = jsonDecode(response.body);
      if (data is! Map || data['service'] != 'moneyflow-assistant' || data['status'] != 'ok') {
        throw const FormatException('Invalid health response');
      }
    } on FormatException {
      throw const AssistantFailure('Respons health Worker tidak valid.');
    }
  }

  Future<AssistantReply> ask(String question, Map<String, Object?> summary, {
      List<Map<String, String>> history = const []}) async {
    if (!configured) throw const AssistantFailure('Endpoint AI belum dikonfigurasi.');
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw const AssistantFailure('Masuk dengan akun Firebase untuk menggunakan Cloudflare AI.');
    Future<http.Response> request(bool refresh) async {
      final token = await _network(() => user.getIdToken(refresh).timeout(const Duration(seconds:12)));
      if (token == null) throw const AssistantFailure('Sesi sudah berakhir. Masuk kembali.');
      return _network(() => http.post(Uri.parse(endpoint),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
        body: jsonEncode({'question': question, 'summary': summary, 'history': history}),
      ).timeout(const Duration(seconds: 45)));
    }
    var response = await request(false);
    if (response.statusCode == 401) {
      response = await request(true);
    }
    if (response.statusCode != 200) throw statusFailure(response.statusCode);
    try {
      final data = jsonDecode(response.body);
      if (data is! Map || data['answer'] is! String || (data['answer'] as String).trim().isEmpty ||
          !['generative','scope'].contains(data['source'])) {
        throw const FormatException('Invalid answer');
      }
      return AssistantReply((data['answer'] as String).trim(), data['source'] as String, (data['model'] ?? '').toString());
    } on FormatException {
      throw const AssistantFailure('Respons AI tidak valid.');
    }
  }
}
