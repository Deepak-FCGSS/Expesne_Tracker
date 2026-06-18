import 'package:expense/core/constants/error_messages.dart';
import 'package:expense/core/network/api_exception.dart';
import 'package:expense/core/utils/image_mime_type.dart';
import 'package:expense/features/receipt_scanner/domain/usecases/scan_receipt_usecase.dart';
import 'package:expense/features/receipt_scanner/presentation/bloc/receipt_scanner_event.dart';
import 'package:expense/features/receipt_scanner/presentation/bloc/receipt_scanner_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class ReceiptScannerBloc
    extends Bloc<ReceiptScannerEvent, ReceiptScannerState> {
  ReceiptScannerBloc({required ScanReceiptUseCase scanReceipt})
      : _scanReceipt = scanReceipt,
        super(const ReceiptInitial()) {
    on<PickImage>(_onPickImage);
    on<ScanReceipt>(_onScanReceipt);
    on<ResetReceiptScanner>((_, emit) => emit(const ReceiptInitial()));
  }

  final ScanReceiptUseCase _scanReceipt;
  final ImagePicker _picker = ImagePicker();

  Future<void> _onPickImage(
    PickImage event,
    Emitter<ReceiptScannerState> emit,
  ) async {
    final hasPermission = await _requestPermission(event.source);
    if (!hasPermission) {
      emit(ReceiptFailure(
        event.source == ImageSource.camera
            ? ErrorMessages.cameraPermissionRequired
            : ErrorMessages.galleryPermissionRequired,
      ));
      return;
    }

    try {
      final file = event.source == ImageSource.camera
          ? await _picker.pickImage(
              source: ImageSource.camera,
              preferredCameraDevice: CameraDevice.rear,
            )
          : await _picker.pickImage(source: ImageSource.gallery);
      if (file == null) return;

      final bytes = await file.readAsBytes();
      final mimeType = ImageMimeType.detect(bytes, filePath: file.path);
      add(ScanReceipt(bytes, mimeType: mimeType));
    } catch (_) {
      emit(const ReceiptFailure(ErrorMessages.invalidReceiptImage));
    }
  }

  Future<void> _onScanReceipt(
    ScanReceipt event,
    Emitter<ReceiptScannerState> emit,
  ) async {
    emit(const ReceiptLoading());
    try {
      final data = await _scanReceipt(event.imageBytes, mimeType: event.mimeType);

      if (data.extractionFailed) {
        emit(const ReceiptFailure(ErrorMessages.extractFailed));
        return;
      }

      String? warning;
      if (data.partialExtraction) {
        warning = 'Some fields could not be extracted. Please review.';
      }

      emit(ReceiptSuccess(data, warning: warning));
    } catch (e) {
      emit(ReceiptFailure(_failureMessage(e)));
    }
  }

  String _failureMessage(Object error) {
    if (error is ApiException) {
      return error.message;
    }
    return error.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
  }

  Future<bool> _requestPermission(ImageSource source) async {
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      return status.isGranted;
    }
    if (await Permission.photos.request().isGranted) return true;
    final storage = await Permission.storage.request();
    return storage.isGranted;
  }
}
