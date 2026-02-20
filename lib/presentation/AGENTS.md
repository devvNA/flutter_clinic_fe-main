# Presentation Layer

## Package Identity
UI layer containing screens, widgets, BLoCs, and extensions. Uses BLoC pattern for state management and follows a "methods" pattern for breaking down large widgets.

## Setup & Run
```bash
# No special setup needed - just run the app
flutter run

# If BLoC files need regeneration:
dart run build_runner build --delete-conflicting-outputs
```

## Patterns & Conventions

### BLoC Structure
Every BLoC MUST have 4 files using `freezed`:
```
bloc_name/
├── bloc_name_bloc.dart        # Main bloc logic
├── bloc_name_bloc.freezed.dart # Generated (don't edit)
├── bloc_name_event.dart       # Events
└── bloc_name_state.dart       # States
```

**Example from real code:**
- DO: `lib/presentation/blocs/auth/login/login_bloc.dart`
- DON'T: Mix multiple features in one BLoC

### BLoC Implementation Pattern
```dart
// DO: Use freezed for events/states
part 'login_bloc.freezed.dart';
part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final AuthRepository _authRepository;
  
  LoginBloc(this._authRepository) : super(const _Initial()) {
    on<_DoLogin>((event, emit) async {
      emit(const _Loading());
      // ... logic
      result.when(
        success: (user) => emit(_Success(user: user)),
        failed: (message) => emit(_Failed(message: message)),
      );
    });
  }
}
```

### Screen Structure
Screens use a "methods" pattern for organization:
```
screen_name/
├── screen_name_screen.dart          # Main screen widget
└── methods/                         # Widget builders
    ├── screen_appbar.dart
    ├── screen_list.dart
    └── screen_form.dart
```

**DO:**
- `lib/presentation/screens/master/patient/patients_screen.dart`
- `lib/presentation/screens/master/patient/methods/patient_list.dart`

**DON'T:**
- Put all widget building in one giant build method
- Mix business logic in screen widgets

### Screen Implementation Pattern
```dart
// DO: Use static routerName for go_router
class PatientsScreen extends StatefulWidget {
  static const routerName = 'patients';  // For go_router
  const PatientsScreen({super.key});
  // ...
}

// DO: Access BLoC from context
@override
void initState() {
  context.read<GetPatientsBloc>().add(const GetPatientsEvent.getFirst(patient: ''));
  super.initState();
}

// DO: Watch state changes
User? user = context.watch<GetUserBloc>().state.whenOrNull(success: (user) => user);
```

### Extension Files (Reusable UI Components)
Location: `lib/presentation/extension/`

| File | Purpose |
|------|---------|
| `clinic_form.dart` | Form field widgets |
| `clinic_dropdown.dart` | Dropdown widgets |
| `clinic_alert.dart` | Alert/notification widgets |
| `clinic_loading.dart` | Loading indicators |
| `search_form.dart` | Search input with debounce |
| `rupiah_formatter.dart` | Currency formatting |
| `datetime_formatter.dart` | Date/time formatting |

### Theme & Styling
Location: `lib/presentation/misc/`
- `clinic_theme.dart` - Light/dark theme definitions
- `clinic_color.dart` - Color palette
- `clinic_textstyle.dart` - Typography
- `clinic_font_weight.dart` - Font weights
- `spacing.dart` - Spacing constants
- `debouncer.dart` - Search debouncing utility

## Key Files

### Critical BLoCs
| Feature | BLoC Path |
|---------|-----------|
| Auth | `blocs/auth/login/login_bloc.dart` |
| Patient CRUD | `blocs/master/patient/*_patient_bloc/` |
| Doctor CRUD | `blocs/master/doctor/*_doctor_bloc/` |
| Reservation | `blocs/patient_reservation/*/` |
| Medical Record | `blocs/medical_record/*/` |
| Payment/QRIS | `blocs/payment/*/` |
| Satu Sehat | `blocs/satu_sehat/*/` |

### Critical Screens
| Screen | Path |
|--------|------|
| Login | `screens/login/login_screen.dart` |
| Main Dashboard | `screens/main/main_screen.dart` |
| Patient List | `screens/master/patient/patients_screen.dart` |
| Doctor List | `screens/master/doctor/doctors_screen.dart` |
| Reservations | `screens/patient_reservation/patient_reservations_screen.dart` |
| Medical Records | `screens/medical_record/medical_records_screen.dart` |
| Transactions | `screens/transaction/transactions_screen.dart` |

## JIT Index Hints

### Find BLoCs
```bash
# List all BLoCs
rg -n "class .*Bloc" lib/presentation/blocs

# Find specific feature BLoC
rg -n "class .*Bloc" lib/presentation/blocs/master/patient
```

### Find Screens
```bash
# List all screens
rg -n "class .*Screen" lib/presentation/screens

# Find specific screen
rg -n "class .*Screen" lib/presentation/screens/master
```

### Find Widgets
```bash
# List all reusable widgets
ls lib/presentation/widgets/

# Find specific widget
rg -n "class .*Card" lib/presentation/widgets
```

### Find Extensions
```bash
ls lib/presentation/extension/
```

## Common Gotchas

1. **BLoC Generation:** Always run `build_runner` after modifying BLoC events/states or entities
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

2. **Router Names:** Every Screen must have `static const routerName` for go_router navigation

3. **Context Access:** 
   - Use `context.read<Bloc>()` for one-time access
   - Use `context.watch<Bloc>()` for reactive updates
   - Use `context.select<Bloc, T>()` for selecting specific fields

4. **Freezed Pattern:** Always use the generated when methods for state handling:
   ```dart
   state.when(
     initial: () => Container(),
     loading: () => LoadingWidget(),
     success: (data) => DataWidget(data),
     failed: (message) => ErrorWidget(message),
   );
   ```

5. **Method Pattern:** When screen build method > 100 lines, extract to `methods/*.dart` files

## Pre-PR Checks
```bash
flutter analyze && dart format lib/presentation --set-exit-if-changed
```
