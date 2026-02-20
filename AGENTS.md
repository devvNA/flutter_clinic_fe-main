# FIC Clinic - Flutter Frontend

## Project Snapshot
A comprehensive clinic management application built with Flutter, following Clean Architecture and BLoC state management. Integrates with Indonesia's "Satu Sehat" health system and supports QRIS payments.

## Root Setup Commands
```bash
# Install dependencies
flutter pub get

# Generate models (freezed/json_serializable)
dart run build_runner build --delete-conflicting-outputs

# Run the app
flutter run

# Format code
dart format .

# Check for issues
flutter analyze
```

## Universal Conventions
- **Clean Architecture:** Strictly separate `data`, `domain`, and `presentation` layers
- **State Management:** Use `flutter_bloc` (BLoC or Cubit) - see [lib/presentation/AGENTS.md](lib/presentation/AGENTS.md)
- **Routing:** Use `go_router` - see [lib/router/AGENTS.md](lib/router/AGENTS.md)
- **Serialization:** Use `freezed` and `json_serializable` for entities/models
- **Naming:** Follow Dart's camelCase for variables/functions and PascalCase for classes
- **Async:** Use `Result` pattern for error handling in domain/data layers

## JIT Index
### Core Layers
- **Presentation:** `lib/presentation/` -> [see Presentation details](lib/presentation/AGENTS.md)
- **Domain:** `lib/domain/` -> [see Domain details](lib/domain/AGENTS.md)
- **Data:** `lib/data/` -> [see Data details](lib/data/AGENTS.md)
- **Router:** `lib/router/` -> [see Router details](lib/router/AGENTS.md)

### Quick Find Commands
- Search Screen: `rg -n "class .*Screen" lib/presentation/screens`
- Find BLoC: `rg -n "class .*Bloc" lib/presentation/blocs`
- Find Entity: `ls lib/domain/entities/`
- Find API endpoint: `rg -n "dio.get|dio.post" lib/data/datasources/`
- Find Usecase: `rg -n "class .* implements Usecase" lib/domain/usecases/`

## Definition of Done
- No linter errors (run `flutter analyze`)
- Code formatted with `dart format .`
- `build_runner` completed successfully (if models changed)
- Logic verified through manual/automated testing
- Follow existing patterns in the codebase
