import 'package:expense/features/receipt_scanner/domain/entities/receipt_data.dart';
import 'package:expense/features/receipt_scanner/domain/repositories/receipt_scanner_repository.dart';

class ScanReceiptUseCase {
  ScanReceiptUseCase(this._repository);

  final ReceiptScannerRepository _repository;

  Future<ReceiptData> call(List<int> imageBytes, {String mimeType = 'image/jpeg'}) =>
      _repository.scanReceipt(imageBytes, mimeType: mimeType);
}
