# PersonaMirror AI - Architecture Documentation

## Project Overview
PersonaMirror AI is an advanced Flutter application for AI-powered communication, speech, and personality insights.

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         PRESENTATION LAYER                               │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────────────┐    │
│  │   Login Page    │  │  Text Analysis  │  │     Dashboard Page     │    │
│  │   Register Page │  │     Screen      │  │   (fl_chart widgets)   │    │
│  └────────┬────────┘  └────────┬────────┘  └───────────┬─────────────┘    │
│           │                    │                        │                  │
│  ┌────────┴────────────────────┴────────────────────────┴─────────────┐    │
│  │                      AUTH BLOC / SPEECH BLOC                       │    │
│  │               (flutter_bloc for state management)                   │    │
│  └───────────────────────────────┬─────────────────────────────────────┘    │
└────────────────────────────────┼────────────────────────────────────────────┘
                                 │
┌────────────────────────────────┼────────────────────────────────────────────┐
│                         DOMAIN LAYER                                      │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │                         USE CASES                                   │   │
│  │  ┌──────────────┐ ┌──────────────┐ ┌────────────────────────────┐  │   │
│  │  │ LoginUseCase │ │TextAnalysis │ │ GenerateFollowUpQuestions  │  │   │
│  │  │LogoutUseCase │ │   UseCase   │ │      UseCase               │  │   │
│  │  └──────────────┘ └──────────────┘ └────────────────────────────┘  │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                                 │                                         │
│  ┌──────────────────────────────┴──────────────────────────────────────┐   │
│  │                        ENTITIES                                      │   │
│  │  User, TextAnalysisResult, SpeechAnalysisResult, CombinedAnalysis  │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
└────────────────────────────────┼────────────────────────────────────────────┘
                                 │
┌────────────────────────────────┼────────────────────────────────────────────┐
│                         DATA LAYER                                        │
│  ┌──────────────────────────────┴──────────────────────────────────────┐   │
│  │                      REPOSITORIES                                     │   │
│  │  ┌────────────────┐ ┌────────────────┐ ┌─────────────────────────┐  │   │
│  │  │ AuthRepository │ │ TextAnalysis  │ │ SpeechAnalysisRepository │  │   │
│  │  │                │ │  Repository   │ │                         │  │   │
│  │  └────────┬───────┘ └───────┬───────┘ └───────────┬─────────────┘  │   │
│  └───────────┼─────────────────┼─────────────────────┼─────────────────┘   │
│              │                 │                     │                      │
│  ┌───────────┼─────────────────┼─────────────────────┼─────────────────┐   │
│  │           ▼                 ▼                     ▼                 │   │
│  │  ┌─────────────────────────────────────────────────────────────┐   │   │
│  │  │                    DATA SOURCES                             │   │   │
│  │  │  ┌─────────────┐ ┌─────────────┐ ┌────────────────────────┐ │   │   │
│  │  │  │Firebase Auth│ │  NLP API    │ │   Speech-to-Text      │ │   │   │
│  │  │  │   Service    │ │  Service    │ │   Service             │ │   │   │
│  │  │  └─────────────┘ └─────────────┘ └────────────────────────┘ │   │   │
│  │  │                        │                                   │   │   │
│  │  │              ┌─────────┴─────────┐                         │   │   │
│  │  │              │   Hive Local      │                         │   │   │
│  │  │              │   Storage         │                         │   │   │
│  │  │              └───────────────────┘                         │   │   │
│  │  └─────────────────────────────────────────────────────────────┘   │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
└──────────────────────────────────────────────────────────────────────────┘
```

## Folder Structure

```
lib/
├── core/
│   ├── constants/          # App-wide constants
│   │   └── app_constants.dart
│   ├── error/             # Failure classes
│   │   └── failures.dart
│   ├── usecase/           # Base use case classes
│   │   └── usecase.dart
│   ├── theme/             # App theming
│   │   └── app_theme.dart
│   ├── network/           # API services
│   │   └── api_service.dart
│   └── data/              # Data layer utilities
│       └── local_storage_service.dart
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   └── auth_repository.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── user.dart
│   │   │   └── usecases/
│   │   │       └── auth_usecases.dart
│   │   └── presentation/
│   │       └── auth_bloc.dart
│   ├── text_analysis/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── text_analysis.dart
│   │   │   │   └── combined_analysis.dart
│   │   │   └── usecases/
│   │   └── presentation/
│   │       └── text_analysis_bloc.dart
│   └── speech_analysis/
│       ├── domain/
│       │   ├── entities/
│       │   │   └── speech_analysis.dart
│       │   └── services/
│       │       └── speech_analysis_service.dart
│       └── presentation/
│           └── speech_analysis_bloc.dart
├── injection_container.dart    # Dependency injection
└── main.dart                  # App entry point
```

## Key Design Patterns

### 1. Clean Architecture Layers
- **Presentation**: UI widgets, Blocs, state management
- **Domain**: Business logic, use cases, entities
- **Data**: Repositories, data sources, network calls

### 2. Repository Pattern
Abstracts data sources behind repository interfaces:

```dart
abstract class AuthRepository {
  Future<User> login({required String email, required String password});
  Future<void> logout();
  Future<User?> getCurrentUser();
}
```

### 3. Bloc State Management
```dart
abstract class AuthState {}
class AuthAuthenticated extends AuthState {
  final User user;
}
```

### 4. Dependency Injection
Using get_it for service locator pattern:

```dart
final sl = GetIt.instance;
sl.registerLazySingleton<AuthRepository>(() => FirebaseAuthRepository());
```

## NLP Analysis Flow

```
User Input Text
      │
      ▼
┌─────────────────┐
│  Text Analysis  │──► Call NLP API
│     Screen      │◄── Receive Analysis
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  API Service    │──► Send text to NLP
│   (dio/http)   │◄── Receive scores
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Parse Response │──► Extract metrics
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│   Update Bloc   │──► Emit new state
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Display Results│──► Show scores & insights
└─────────────────┘
```

## Speech Analysis Flow

```
Start Recording
      │
      ▼
┌─────────────────┐
│ SpeechToText    │──► Capture audio
│ Service         │◄── Transcribe speech
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Metrics Analyzer│──► Calculate WPM
│ (WPM, fillers)  │◄── Detect filler words
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Combine with    │
│ NLP Analysis    │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Generate Overall│──► Calculate final score
│ Communication   │   (0-100)
│ Score           │
└─────────────────┘
```

## Analytics Dashboard

Using fl_chart for visualization:

- **Line Chart**: Performance over time (score history)
- **Radar Chart**: Skill breakdown (clarity, confidence, leadership, etc.)
- **Score Cards**: Average score, weakest skill, progress percentage

## Error Handling

Comprehensive error hierarchy:

```
Failure (base)
├── ServerFailure
├── NetworkFailure
├── AuthFailure
│   ├── invalidCredentials
│   ├── sessionExpired
│   └── userNotFound
├── SpeechFailure
│   ├── permissionDenied
│   └── notAvailable
├── AnalysisFailure
│   ├── textTooShort
│   └── recordingTooShort
├── ValidationFailure
└── StorageFailure
```

## Future ML Integration

The architecture supports future ML integration:

1. **TensorFlow Lite**: On-device model inference
2. **Custom NLP Models**: Fine-tuned for personality analysis
3. **Voice Analysis Models**: Real-time pronunciation feedback

## Security Considerations

See [SECURITY.md](SECURITY.md) for detailed security practices including:
- API key management
- Authentication security
- Data encryption
- Input validation
- Privacy compliance
