import 'package:expense/features/receipt_scanner/domain/entities/receipt_data.dart';

abstract class ReceiptScannerRepository {
  Future<ReceiptData> scanReceipt(
    List<int> imageBytes, {
    String mimeType = 'image/jpeg',
  });
}
