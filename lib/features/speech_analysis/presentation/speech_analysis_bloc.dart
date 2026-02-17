import 'package:equatable/equatable.dart';
import '../domain/entities/speech_analysis.dart';

/// Speech Analysis Events
abstract class SpeechAnalysisEvent extends Equatable {
  const SpeechAnalysisEvent();

  @override
  List<Object?> get props => [];
}

class SpeechAnalysisStarted extends SpeechAnalysisEvent {
  final String transcript;
  final String? prompt;

  const SpeechAnalysisStarted({
    required this.transcript,
    this.prompt,
  });

  @override
  List<Object?> get props => [transcript, prompt];
}

class SpeechRecordingStarted extends SpeechAnalysisEvent {
  const SpeechRecordingStarted();
}

class SpeechRecordingStopped extends SpeechAnalysisEvent {
  const SpeechRecordingStopped();
}

class SpeechAnalysisCleared extends SpeechAnalysisEvent {
  const SpeechAnalysisCleared();
}

class SpeechAnalysisHistoryRequested extends SpeechAnalysisEvent {
  const SpeechAnalysisHistoryRequested();
}

class SpeechAnalysisSaved extends SpeechAnalysisEvent {
  final SpeechAnalysisResult analysis;

  const SpeechAnalysisSaved({required this.analysis});

  @override
  List<Object?> get props => [analysis];
}

class SpeechAnalysisDeleted extends SpeechAnalysisEvent {
  final String id;

  const SpeechAnalysisDeleted({required this.id});

  @override
  List<Object?> get props => [id];
}

/// Speech Analysis States
abstract class SpeechAnalysisState extends Equatable {
  const SpeechAnalysisState();

  @override
  List<Object?> get props => [];
}

class SpeechAnalysisInitial extends SpeechAnalysisState {
  const SpeechAnalysisInitial();
}

class SpeechRecordingInProgress extends SpeechAnalysisState {
  final String currentText;
  final double confidence;

  const SpeechRecordingInProgress({
    required this.currentText,
    required this.confidence,
  });

  @override
  List<Object?> get props => [currentText, confidence];
}

class SpeechAnalysisLoading extends SpeechAnalysisState {
  const SpeechAnalysisLoading();
}

class SpeechAnalysisSuccess extends SpeechAnalysisState {
  final SpeechAnalysisResult analysis;

  const SpeechAnalysisSuccess({required this.analysis});

  @override
  List<Object?> get props => [analysis];
}

class SpeechAnalysisError extends SpeechAnalysisState {
  final String message;

  const SpeechAnalysisError({required this.message});

  @override
  List<Object?> get props => [message];
}

class SpeechAnalysisHistoryLoaded extends SpeechAnalysisState {
  final List<SpeechAnalysisResult> history;

  const SpeechAnalysisHistoryLoaded({required this.history});

  @override
  List<Object?> get props => [history];
}
