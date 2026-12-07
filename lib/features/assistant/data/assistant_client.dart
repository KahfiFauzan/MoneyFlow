import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import '../domain/online_conversation.dart';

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
    503 => 'Gemini dan OpenRouter tidak tersedia (503). Periksa konfigurasi key, model dan kuota.',
    _ => 'Server AI mengembalikan HTTP $status.',
  });

  static AssistantFailure responseFailure(http.Response response) {
    if (response.statusCode != 503) return statusFailure(response.statusCode);
    try {
      final data = jsonDecode(response.body);
      if (data is Map && data['error'] == 'GATEWAY_UNAVAILABLE') {
        return const AssistantFailure('Gateway AI sedang bermasalah (503). Periksa log Worker.');
      }
      if (data is Map && data['attempts'] is List) {
        final codes = <String>[];
        for (final attempt in (data['attempts'] as List).take(4)) {
          if (attempt is! Map) { continue; }
          final provider = attempt['provider'];
          final code = attempt['code'];
          if (!['gemini','openrouter'].contains(provider) || code is! String ||
              !RegExp(r'^(HTTP_[1-5][0-9]{2}|TIMEOUT|INVALID_MODEL|PAID_MODEL_DISABLED|INCOMPLETE_MODEL_RESPONSE|INVALID_MODEL_RESPONSE|NETWORK_OR_RESPONSE_ERROR)$').hasMatch(code)) { continue; }
          final label = '${provider == 'gemini' ? 'Gemini' : 'OpenRouter'}: $code';
          if (!codes.contains(label)) { codes.add(label); }
        }
        if (codes.isNotEmpty) return AssistantFailure('Layanan AI belum merespons. ${codes.join(' • ')}. Coba kirim ulang; mode online tetap dipilih.');
      }
    } on FormatException { /* Older gateways still receive a generic error. */ }
    return statusFailure(response.statusCode);
  }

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
    final response = await _network(() => http.get(uri).timeout(const Duration(seconds: 8)));
    if (response.statusCode == 503) {
      throw const AssistantFailure('Worker tersambung, tetapi konfigurasi AI belum siap (503). Periksa secret dan rate limit.');
    }
    if (response.statusCode != 200) throw statusFailure(response.statusCode);
    try {
      final data = jsonDecode(response.body);
      if (data is! Map || data['service'] != 'moneyflow-assistant' || data['status'] != 'ok' || data['apiVersion'] != 2) {
        throw const FormatException('Invalid health response');
      }
      if (data['conversationVersion'] != 1) {
        throw const AssistantFailure('Gateway masih versi lama. Deploy ulang Worker MoneyFlow agar percakapan online berfungsi.');
      }
    } on FormatException {
      throw const AssistantFailure('Respons health Worker tidak valid.');
    }
  }

  Future<AssistantReply> ask(String question, Map<String, Object?> summary, {
      List<Map<String, String>> history = const []}) async {
    if (!configured) throw const AssistantFailure('Endpoint AI belum dikonfigurasi.');
    if (!OnlineConversation.canSend(question)) {
      throw const AssistantFailure('Pesan ini tetap di perangkat untuk melindungi informasi pribadi.');
    }
    final publicHistory = OnlineConversation.safeHistory(history);
    final english = RegExp(r'\b(how|why|what|explain|compare|should|advice|suggest|hello|hi|test|testing)\b',caseSensitive:false).hasMatch(question);
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw const AssistantFailure('Masuk dengan akun Firebase untuk menggunakan AI online.');
    Future<http.Response> request(bool refresh) async {
      final token = await _network(() => user.getIdToken(refresh).timeout(const Duration(seconds:12)));
      if (token == null) throw const AssistantFailure('Sesi sudah berakhir. Masuk kembali.');
      return _network(() => http.post(Uri.parse(endpoint),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
        // Only public general chat in explicitly selected online mode.
        // Never serialize the account summary, local answers or ledger.
        body: jsonEncode({'mode':'conversation','conversationVersion':1,
          'question':question.trim(),'history':publicHistory,'language':english ? 'en' : 'id'}),
      ).timeout(const Duration(seconds: 55)));
    }
    var response = await request(false);
    if (response.statusCode == 401) {
      response = await request(true);
    }
    if (response.statusCode != 200) throw responseFailure(response);
    try {
      final data = jsonDecode(response.body);
      if (data is! Map || data['answer'] is! String || (data['answer'] as String).trim().isEmpty ||
          !['generative','scope','privacy'].contains(data['source'])) {
        throw const FormatException('Invalid answer');
      }
      return AssistantReply((data['answer'] as String).trim(), data['source'] as String, (data['model'] ?? '').toString());
    } on FormatException {
      throw const AssistantFailure('Respons AI tidak valid.');
    }
  }
}
