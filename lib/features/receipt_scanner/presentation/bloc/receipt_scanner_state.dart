import 'package:equatable/equatable.dart';
import 'package:expense/features/receipt_scanner/domain/entities/receipt_data.dart';

abstract class ReceiptScannerState extends Equatable {
  const ReceiptScannerState();

  @override
  List<Object?> get props => [];
}

class ReceiptInitial extends ReceiptScannerState {
  const ReceiptInitial();
}

class ReceiptLoading extends ReceiptScannerState {
  const ReceiptLoading({this.message = 'Scanning Receipt...'});

  final String message;

  @override
  List<Object?> get props => [message];
}

class ReceiptSuccess extends ReceiptScannerState {
  const ReceiptSuccess(this.data, {this.warning});

  final ReceiptData data;
  final String? warning;

  @override
  List<Object?> get props => [data, warning];
}

class ReceiptFailure extends ReceiptScannerState {
  const ReceiptFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
