import 'package:equatable/equatable.dart';
import 'package:expense/features/insights/domain/entities/insights_report.dart';

abstract class InsightsState extends Equatable {
  const InsightsState();

  @override
  List<Object?> get props => [];
}

class InsightsInitial extends InsightsState {
  const InsightsInitial();
}

class InsightsLoading extends InsightsState {
  const InsightsLoading();
}

class InsightsLoaded extends InsightsState {
  const InsightsLoaded(this.report);

  final InsightsReport report;

  @override
  List<Object?> get props => [report];
}

class InsightsFailure extends InsightsState {
  const InsightsFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
