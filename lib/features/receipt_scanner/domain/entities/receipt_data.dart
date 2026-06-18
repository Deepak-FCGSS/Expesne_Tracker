import 'package:equatable/equatable.dart';

class ReceiptData extends Equatable {
  const ReceiptData({
    this.merchantName,
    this.amount,
    this.date,
    this.category,
    this.notes,
    this.partialExtraction = false,
    this.extractionFailed = false,
  });

  final String? merchantName;
  final double? amount;
  final DateTime? date;
  final String? category;
  final String? notes;
  final bool partialExtraction;
  final bool extractionFailed;

  bool get hasAnyData =>
      merchantName != null ||
      amount != null ||
      date != null ||
      category != null;

  ReceiptData copyWith({
    String? merchantName,
    double? amount,
    DateTime? date,
    String? category,
    String? notes,
    bool? partialExtraction,
    bool? extractionFailed,
  }) {
    return ReceiptData(
      merchantName: merchantName ?? this.merchantName,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      partialExtraction: partialExtraction ?? this.partialExtraction,
      extractionFailed: extractionFailed ?? this.extractionFailed,
    );
  }

  @override
  List<Object?> get props => [
        merchantName,
        amount,
        date,
        category,
        notes,
        partialExtraction,
        extractionFailed,
      ];
}
