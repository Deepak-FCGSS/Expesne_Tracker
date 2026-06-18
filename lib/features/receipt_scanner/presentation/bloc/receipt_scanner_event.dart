import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';

abstract class ReceiptScannerEvent extends Equatable {
  const ReceiptScannerEvent();

  @override
  List<Object?> get props => [];
}

class PickImage extends ReceiptScannerEvent {
  const PickImage(this.source);

  final ImageSource source;

  @override
  List<Object?> get props => [source];
}

class ScanReceipt extends ReceiptScannerEvent {
  const ScanReceipt(this.imageBytes, {this.mimeType = 'image/jpeg'});

  final List<int> imageBytes;
  final String mimeType;

  @override
  List<Object?> get props => [imageBytes, mimeType];
}

class ResetReceiptScanner extends ReceiptScannerEvent {
  const ResetReceiptScanner();
}
