part of 'generate_bloc.dart';

abstract class GenerateState {}

class GenerateInitial extends GenerateState {}

class GenerateLoading extends GenerateState {}

class GenerateSuccess extends GenerateState {
  final String imageUrl;
  GenerateSuccess(this.imageUrl);
}

class GenerateFailure extends GenerateState {
  final String message;
  GenerateFailure(this.message);
}
