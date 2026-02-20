# Domain Layer

## Package Identity

Core business logic layer. Contains entities (data models), usecases (business operations), and repository interfaces. Pure Dart - no Flutter dependencies.

## Setup & Run

```bash
# Generate JSON serialization code for entities
dart run build_runner build --delete-conflicting-outputs
```

## Patterns & Conventions

### Entities (Data Models)

Location: `lib/domain/entities/`

**MUST use `json_serializable`:**

```dart
import 'package:json_annotation/json_annotation.dart';

part 'patient.g.dart';  // Generated file

@JsonSerializable()
class Patient {
  @JsonKey(name: "id")  // Maps JSON snake_case to Dart camelCase
  final int id;

  @JsonKey(name: "birth_date")
  final DateTime birthDate;

  // Constructor with named parameters
  Patient({
    required this.id,
    required this.birthDate,
  });

  // Generated factory methods
  factory Patient.fromJson(Map<String, dynamic> json) => _$PatientFromJson(json);
  Map<String, dynamic> toJson() => _$PatientToJson(this);
}
```

**DO:**

- `lib/domain/entities/patient.dart`
- `lib/domain/entities/doctor.dart`
- Use `@JsonKey` for JSON field mapping
- Use `required` for mandatory fields
- Generate `.g.dart` files

**DON'T:**

- Use `dart:io` or `dart:html` imports
- Add Flutter-specific code (MediaQuery, Theme, etc.)
- Write manual JSON parsing - use code generation

### Available Entities

| Entity              | File                                                | Description              |
| ------------------- | --------------------------------------------------- | ------------------------ |
| Patient             | `entities/patient.dart`                             | Patient demographic data |
| Doctor              | `entities/doctor.dart`                              | Doctor info              |
| DoctorSchedule      | `entities/doctor_schedule.dart`                     | Doctor availability      |
| ClinicService       | `entities/clinic_service.dart`                      | Medical services         |
| PatientReservation  | `entities/patient_reservation.dart`                 | Appointment data         |
| MedicalRecord       | `entities/medical_record.dart`                      | Patient medical records  |
| Payment             | `entities/payment.dart`                             | Payment transaction      |
| QRIS                | `entities/qris_generate.dart`, `qris_callback.dart` | QRIS payment             |
| User                | `entities/user.dart`                                | Authenticated user       |
| Region (Satu Sehat) | `entities/satu_sehat/region.dart`                   | Indonesian regions       |

### Usecases (Business Logic)

Location: `lib/domain/usecases/`

**Structure:**

```
usecase_name/
├── usecase_name.dart         # Usecase class
└── usecase_name_params.dart  # Params class (if needed)
```

**Pattern:**

```dart
// usecase.dart
import 'package:flutter_clinic/domain/usecases/usecase.dart';

class Login implements Usecase<Result<User>, LoginParams> {
  final AuthRepository _authRepository;

  Login({required AuthRepository authRepository})
      : _authRepository = authRepository;

  @override
  Future<Result<User>> call(LoginParams params) async {
    var result = await _authRepository.login(
      email: params.email,
      password: params.password,
    );

    return switch (result) {
      Success(value: final user) => Result.success(user),
      Failed(:final message) => Result.failed(message),
    };
  }
}

// params.dart
class LoginParams {
  final String email;
  final String password;

  LoginParams({
    required this.email,
    required this.password,
  });
}
```

**DO:**

- `lib/domain/usecases/auth/login/login.dart`
- `lib/domain/usecases/master/patient/create_patient/create_patient.dart`
- Implement `Usecase<R, P>` interface
- Return `Result<T>` type
- Use switch expression for Result handling

**DON'T:**

- Call datasources directly - use repositories
- Use BuildContext or any Flutter UI code
- Return raw exceptions - wrap in Result.failed()

### Result Pattern

Location: `lib/domain/entities/result.dart`

```dart
// Result is a sealed class for error handling
Result<User> result = await usecase(params);

switch (result) {
  case Success(value: final user):
    // Handle success
  case Failed(:final message):
    // Handle error
}

// Helper getters
result.isSuccess      // bool
result.isFailed       // bool
result.resultValue    // T? - value if success
result.errorMessage   // String? - message if failed
```

### Usecase Interface

Location: `lib/domain/usecases/usecase.dart`

```dart
abstract interface class Usecase<R, P> {
  Future<R> call(P params);
}
```

Use `void` for params if no parameters needed:

```dart
class GetDoctors implements Usecase<Result<List<Doctor>>, void> {
  @override
  Future<Result<List<Doctor>>> call(void params) async { ... }
}
```

## Key Files

### Repository Interfaces

Repository interfaces are defined in `lib/data/repositories/` but conceptually belong to domain layer:

| Feature     | Repository Interface                                                        |
| ----------- | --------------------------------------------------------------------------- |
| Auth        | `data/repositories/auth/auth_repository.dart`                               |
| Patient     | `data/repositories/master/patient/patient_repositories.dart`                |
| Doctor      | `data/repositories/master/doctor/doctor_repository.dart`                    |
| Reservation | `data/repositories/patient_reservation/patient_reservation_repository.dart` |

### Result Pattern

- **File:** `entities/result.dart`
- **Usage:** All usecases return `Result<T>` for type-safe error handling

## JIT Index Hints

### Find Entities

```bash
# List all entities
ls lib/domain/entities/

# Search entity by field
rg -n "class.*extends" lib/domain/entities/

# Find Satu Sehat entities
ls lib/domain/entities/satu_sehat/
```

### Find Usecases

```bash
# List all usecases
find lib/domain/usecases -name "*.dart" | grep -v params | grep -v usecase.dart

# Find usecase for specific feature
rg -n "class.*implements Usecase" lib/domain/usecases/master/patient
```

### Find Repository Interfaces

```bash
rg -n "abstract.*interface.*Repository" lib/data/repositories/
```

## Common Gotchas

1. **Code Generation:** After modifying any entity, run:

   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

   This generates `.g.dart` files for JSON serialization.

2. **JSON Keys:** Use `@JsonKey(name: "snake_case")` to map API fields to Dart camelCase:

   ```dart
   @JsonKey(name: "birth_date")
   final DateTime birthDate;
   ```

3. **DateTime:** Entities automatically handle ISO 8601 date strings via json_serializable.

4. **Nullable Fields:** Use `final Type? fieldName` for optional fields from API.

5. **Repository Pattern:** Domain defines interfaces, Data implements them. Never import Data layer from Domain.

6. **Usecase Naming:**
   - Action: `CreatePatient`, `UpdateDoctor`, `DeleteReservation`
   - Query: `GetPatients`, `GetMedicalRecords`

7. **Params Pattern:** Create separate params class when usecase needs >2 parameters:

   ```dart
   // Good - single param
   class GetPatient implements Usecase<Result<Patient>, int> { ... }

   // Good - multiple params via class
   class CreatePatient implements Usecase<Result<Patient>, CreatePatientParams> { ... }
   ```

## Pre-PR Checks

```bash
# Verify no Flutter imports in domain
dart analyze lib/domain --fatal-infos

# Generate code
dart run build_runner build --delete-conflicting-outputs

# Check for analysis issues
flutter analyze lib/domain
```
