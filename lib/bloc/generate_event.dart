part of 'generate_bloc.dart';

abstract class GenerateEvent {}

class GenerateRequested extends GenerateEvent {
  final String prompt;

  GenerateRequested(this.prompt);
}
