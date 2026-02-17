import 'package:equatable/equatable.dart';
import '../domain/entities/text_analysis.dart';

/// Text Analysis Events
abstract class TextAnalysisEvent extends Equatable {
  const TextAnalysisEvent();

  @override
  List<Object?> get props => [];
}

class TextAnalysisStarted extends TextAnalysisEvent {
  final String text;
  final String? prompt;

  const TextAnalysisStarted({
    required this.text,
    this.prompt,
  });

  @override
  List<Object?> get props => [text, prompt];
}

class TextAnalysisCleared extends TextAnalysisEvent {
  const TextAnalysisCleared();
}

class TextAnalysisHistoryRequested extends TextAnalysisEvent {
  const TextAnalysisHistoryRequested();
}

class TextAnalysisSaved extends TextAnalysisEvent {
  final TextAnalysisResult analysis;

  const TextAnalysisSaved({required this.analysis});

  @override
  List<Object?> get props => [analysis];
}

class TextAnalysisDeleted extends TextAnalysisEvent {
  final String id;

  const TextAnalysisDeleted({required this.id});

  @override
  List<Object?> get props => [id];
}

/// Text Analysis States
abstract class TextAnalysisState extends Equatable {
  const TextAnalysisState();

  @override
  List<Object?> get props => [];
}

class TextAnalysisInitial extends TextAnalysisState {
  const TextAnalysisInitial();
}

class TextAnalysisLoading extends TextAnalysisState {
  const TextAnalysisLoading();
}

class TextAnalysisSuccess extends TextAnalysisState {
  final TextAnalysisResult analysis;

  const TextAnalysisSuccess({required this.analysis});

  @override
  List<Object?> get props => [analysis];
}

class TextAnalysisError extends TextAnalysisState {
  final String message;

  const TextAnalysisError({required this.message});

  @override
  List<Object?> get props => [message];
}

class TextAnalysisHistoryLoaded extends TextAnalysisState {
  final List<TextAnalysisResult> history;

  const TextAnalysisHistoryLoaded({required this.history});

  @override
  List<Object?> get props => [history];
}
