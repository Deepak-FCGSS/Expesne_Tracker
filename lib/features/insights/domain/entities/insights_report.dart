import 'package:equatable/equatable.dart';

class InsightsReport extends Equatable {
  const InsightsReport({required this.content});

  final String content;

  @override
  List<Object?> get props => [content];
}
