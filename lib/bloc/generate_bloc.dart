import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/mock_api.dart';

part 'generate_event.dart';
part 'generate_state.dart';

class GenerateBloc extends Bloc<GenerateEvent, GenerateState> {
  final MockApi api;

  GenerateBloc(this.api) : super(GenerateInitial()) {
    on<GenerateRequested>(_onGenerateRequested);
  }

  Future<void> _onGenerateRequested(
    GenerateRequested event,
    Emitter<GenerateState> emit,
  ) async {
    emit(GenerateLoading());
    try {
      final url = await api.generate(event.prompt);
      emit(GenerateSuccess(url));
    } catch (e) {
      emit(GenerateFailure(e.toString()));
    }
  }
}
