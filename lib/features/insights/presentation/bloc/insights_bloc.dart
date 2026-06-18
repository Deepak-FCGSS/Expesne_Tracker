import 'package:expense/features/insights/domain/usecases/generate_insights_usecase.dart';
import 'package:expense/features/insights/presentation/bloc/insights_event.dart';
import 'package:expense/features/insights/presentation/bloc/insights_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class InsightsBloc extends Bloc<InsightsEvent, InsightsState> {
  InsightsBloc({required GenerateInsightsUseCase generateInsights})
      : _generateInsights = generateInsights,
        super(const InsightsInitial()) {
    on<GenerateInsights>(_onGenerateInsights);
    on<ResetInsights>((_, emit) => emit(const InsightsInitial()));
  }

  final GenerateInsightsUseCase _generateInsights;

  Future<void> _onGenerateInsights(
    GenerateInsights event,
    Emitter<InsightsState> emit,
  ) async {
    emit(const InsightsLoading());
    try {
      final report = await _generateInsights(event.expenses);
      emit(InsightsLoaded(report));
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      emit(InsightsFailure(message));
    }
  }
}
