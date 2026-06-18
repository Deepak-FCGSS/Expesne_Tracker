import 'dart:convert';

import 'package:expense/core/constants/app_constants.dart';
import 'package:expense/core/network/api_exception.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class GeminiClient {
  GeminiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  String get _apiKey => AppConstants.geminiApiKey;

  bool get hasApiKey => _apiKey.isNotEmpty;

  Future<String> generateText({
    required String prompt,
    Duration timeout = const Duration(seconds: AppConstants.apiTimeoutSeconds),
  }) async {
    _ensureApiKey();
    final url = _buildUrl();

    final response = await _client
        .post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {'text': prompt},
                ],
              },
            ],
          }),
        )
        .timeout(timeout);

    return _extractText(response);
  }

  Future<String> generateFromImage({
    required List<int> imageBytes,
    required String prompt,
    String mimeType = 'image/jpeg',
    bool jsonResponse = false,
    Duration timeout = const Duration(seconds: AppConstants.apiTimeoutSeconds),
  }) async {
    _ensureApiKey();

    if (imageBytes.isEmpty) {
      throw ApiException('Image data is empty');
    }

    final url = _buildUrl();
    if (kDebugMode) {
      debugPrint('Gemini image request: ${url.replace(query: 'key=***')}');
      debugPrint('Image size: ${imageBytes.length} bytes, mime: $mimeType');
    }

    final body = <String, dynamic>{
      'contents': [
        {
          'parts': [
            {
              'inline_data': {
                'mime_type': mimeType,
                'data': base64Encode(imageBytes),
              },
            },
            {'text': prompt},
          ],
        },
      ],
    };

    if (jsonResponse) {
      body['generationConfig'] = {
        'responseMimeType': 'application/json',
      };
    }

    final response = await _client
        .post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(timeout);

    if (kDebugMode) {
      debugPrint('Gemini response status: ${response.statusCode}');
    }

    return _extractText(response);
  }

  Uri _buildUrl() {
    return Uri.parse(
      '${AppConstants.geminiBaseUrl}/${AppConstants.geminiModel}:generateContent?key=$_apiKey',
    );
  }

  void _ensureApiKey() {
    if (!hasApiKey) {
      throw ApiException(
        'AI features require a Gemini API key.\n'
        'Add your key in app_constants.dart or run with '
        '--dart-define=GEMINI_API_KEY=your_key',
      );
    }
  }

  String _extractText(http.Response response) {
    if (response.statusCode != 200) {
      throw ApiException(
        _readApiError(response),
        statusCode: response.statusCode,
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = body['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      throw ApiException(_emptyCandidatesMessage(body));
    }

    final candidate = candidates.first as Map<String, dynamic>;
    final content = candidate['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>?;
    if (parts == null || parts.isEmpty) {
      throw ApiException(_candidateFailureMessage(candidate, body));
    }

    final text = parts.first['text'] as String?;
    if (text == null || text.trim().isEmpty) {
      throw ApiException(_candidateFailureMessage(candidate, body));
    }

    return text.trim();
  }

  String _readApiError(http.Response response) {
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final error = body['error'] as Map<String, dynamic>?;
      final message = error?['message'] as String?;
      if (message != null && message.isNotEmpty) {
        return message;
      }
      if (response.body.trim().isNotEmpty) {
        return response.body.trim();
      }
    } catch (_) {
      if (response.body.trim().isNotEmpty) {
        return response.body.trim();
      }
    }
    return 'API request failed (${response.statusCode})';
  }

  String _emptyCandidatesMessage(Map<String, dynamic> body) {
    final blockReason = body['promptFeedback']?['blockReason'] as String?;
    if (blockReason != null && blockReason.isNotEmpty) {
      return blockReason;
    }

    return jsonEncode(body);
  }

  String _candidateFailureMessage(
    Map<String, dynamic> candidate,
    Map<String, dynamic> body,
  ) {
    final finishReason = candidate['finishReason'] as String?;
    if (finishReason != null && finishReason.isNotEmpty) {
      return finishReason;
    }

    final blockReason = body['promptFeedback']?['blockReason'] as String?;
    if (blockReason != null && blockReason.isNotEmpty) {
      return blockReason;
    }

    return jsonEncode(body);
  }
}
