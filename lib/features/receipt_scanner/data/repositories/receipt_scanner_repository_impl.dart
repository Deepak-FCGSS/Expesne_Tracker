import 'dart:convert';

import 'package:expense/core/constants/app_constants.dart';
import 'package:expense/core/constants/error_messages.dart';
import 'package:expense/core/network/gemini_client.dart';
import 'package:expense/core/network/network_info.dart';
import 'package:expense/core/utils/date_formatter.dart';
import 'package:expense/features/receipt_scanner/domain/entities/receipt_data.dart';
import 'package:expense/features/receipt_scanner/domain/repositories/receipt_scanner_repository.dart';

class ReceiptScannerRepositoryImpl implements ReceiptScannerRepository {
  ReceiptScannerRepositoryImpl({
    required GeminiClient geminiClient,
    required NetworkInfo networkInfo,
  })  : _geminiClient = geminiClient,
        _networkInfo = networkInfo;

  final GeminiClient _geminiClient;
  final NetworkInfo _networkInfo;

  static const _prompt = '''
You are a receipt and bill scanner. Analyze the uploaded bill/receipt image carefully.
Extract these expense fields from the bill:
- merchant_name: store or business name
- date: transaction date in YYYY-MM-DD format
- amount: total amount paid as a number (no currency symbol)
- category: one of Food, Shopping, Travel, Utilities, Entertainment, Others

Return ONLY a JSON object with keys: merchant_name, date, amount, category.
Use null for any field you cannot find. No markdown, no explanation.
''';

  @override
  Future<ReceiptData> scanReceipt(
    List<int> imageBytes, {
    String mimeType = 'image/jpeg',
  }) async {
    if (!await _networkInfo.isConnected) {
      throw Exception(ErrorMessages.internetRequiredForScan);
    }

    if (imageBytes.isEmpty) {
      throw Exception(ErrorMessages.invalidReceiptImage);
    }

    final response = await _geminiClient.generateFromImage(
      imageBytes: imageBytes,
      prompt: _prompt,
      mimeType: mimeType,
      jsonResponse: true,
    );

    return _parseResponse(response);
  }

  ReceiptData _parseResponse(String response) {
    final jsonString = _extractJson(response);
    if (jsonString == null) {
      return const ReceiptData(extractionFailed: true);
    }

    try {
      final map = jsonDecode(jsonString) as Map<String, dynamic>;
      final merchant = _readString(map, ['merchant_name', 'merchant', 'title']);
      final amount = _readAmount(map);
      final date = _readDate(map);
      final category = _normalizeCategory(_readString(map, ['category']));

      final hasRequired = amount != null && date != null && category != null;
      final hasAny = merchant != null || amount != null || date != null || category != null;

      if (!hasAny) {
        return const ReceiptData(extractionFailed: true);
      }

      if (!hasRequired) {
        return ReceiptData(
          merchantName: merchant,
          amount: amount,
          date: date,
          category: category,
          partialExtraction: true,
        );
      }

      return ReceiptData(
        merchantName: merchant,
        amount: amount,
        date: date,
        category: category,
      );
    } catch (_) {
      return const ReceiptData(extractionFailed: true);
    }
  }

  String? _extractJson(String text) {
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start == -1 || end == -1 || end <= start) return null;
    return text.substring(start, end + 1);
  }

  String? _readString(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final value = map[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return null;
  }

  double? _readAmount(Map<String, dynamic> map) {
    final value = map['amount'] ?? map['total'];
    if (value == null) return null;
    if (value is num) return value.toDouble();
    final cleaned = value.toString().replaceAll(RegExp(r'[^\d.]'), '');
    return double.tryParse(cleaned);
  }

  DateTime? _readDate(Map<String, dynamic> map) {
    final value = _readString(map, ['date', 'transaction_date']);
    if (value == null) return null;
    return DateFormatter.fromIso(value);
  }

  String? _normalizeCategory(String? category) {
    if (category == null) return null;
    final normalized = category.trim();
    final match = AppConstants.categories.firstWhere(
      (c) => c.toLowerCase() == normalized.toLowerCase(),
      orElse: () => '',
    );
    return match.isEmpty ? 'Others' : match;
  }
}
