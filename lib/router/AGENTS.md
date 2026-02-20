# Router Layer

## Package Identity
Centralized routing configuration using `go_router`. Handles navigation, route parameters, extra data passing, and BLoC injection per route.

## Setup & Run
```bash
# Router is configured in lib/router/router.dart
# No additional setup needed - it's imported in main.dart
```

## Patterns & Conventions

### Router Structure
Single file configuration: `lib/router/router.dart`

```dart
import 'package:go_router/go_router.dart';

// Global navigator key for context-less navigation
GlobalKey<NavigatorState> routerKey = GlobalKey<NavigatorState>();

// Main router instance
final router = GoRouter(
  navigatorKey: routerKey,
  routes: [
    // Routes defined here
  ],
);
```

### Route Configuration Pattern
```dart
GoRoute(
  path: ScreenName.routerName,      // Static const from Screen
  name: ScreenName.routerName,
  builder: (context, state) => const ScreenName(),
  pageBuilder: (context, state) => buildPageWithDefaultTransition(
    context: context,
    state: state,
    child: const ScreenName(),
  ),
),
```

### Page Transitions
All routes use custom fade transition:
```dart
CustomTransitionPage buildPageWithDefaultTransition({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) =>
    CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (context, animation, secondaryAnimation, child) => 
          FadeTransition(
        opacity: animation,
        child: child,
      ),
    );
```

### Screen Route Names
Every screen MUST define static routerName:
```dart
class PatientsScreen extends StatefulWidget {
  static const routerName = 'patients';  // Used in go_router
  const PatientsScreen({super.key});
  // ...
}
```

### BLoC Injection in Routes
**Simple BLoC:**
```dart
GoRoute(
  path: LoginScreen.routerName,
  name: LoginScreen.routerName,
  pageBuilder: (context, state) => buildPageWithDefaultTransition(
    context: context,
    state: state,
    child: BlocProvider(
      create: (context) => LoginBloc(AuthExternalDatasource()),
      child: const LoginScreen(),
    ),
  ),
),
```

**Multiple BLoCs:**
```dart
GoRoute(
  path: AddPatientScreen.routerName,
  pageBuilder: (context, state) => buildPageWithDefaultTransition(
    context: context,
    state: state,
    child: MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => CreatePatientBloc(...)),
        BlocProvider(create: (context) => SsGetProvincesBloc(...)),
        BlocProvider(create: (context) => SsGetCitiesBloc(...)),
      ],
      child: const AddPatientScreen(),
    ),
  ),
),
```

### Passing Data Between Screens
**Via extra (for objects):**
```dart
// Navigate with object
goRouter.pushNamed(
  EditPatientScreen.routerName,
  extra: patient,  // Pass Patient object
);

// Receive in route
GoRoute(
  builder: (context, state) => EditPatientScreen(
    patient: state.extra as Patient,  // Cast to type
  ),
)
```

**Via query parameters (for simple values):**
```dart
// Navigate with query params
goRouter.pushNamed(
  DetailMedicalRecordScreen.routerName,
  queryParameters: {'reservationId': id.toString()},
);

// Receive in route
GoRoute(
  builder: (context, state) => DetailMedicalRecordScreen(
    reservationId: state.uri.queryParameters['reservationId']!,
  ),
)
```

### Nested Routes
Routes can have children for sub-navigation:
```dart
GoRoute(
  path: MainScreen.routerName,
  routes: [
    GoRoute(
      path: PatientsScreen.routerName,  // Relative path
      routes: [
        GoRoute(
          path: AddPatientScreen.routerName,
          // ...
        ),
      ],
    ),
  ],
)
```

## Key Files

| File | Purpose |
|------|---------|
| `router.dart` | Main router configuration with all routes |

## Route Reference

| Screen | Route Name | Parameters |
|--------|------------|------------|
| Splash | `/` | - |
| Login | `/login` | - |
| Main | `/main` | - |
| Doctors | `doctors` | - |
| Add Doctor | `add-doctor` | - |
| Edit Doctor | `edit-doctor` | `extra: Doctor` |
| Patients | `patients` | - |
| Add Patient | `add-patient` | - |
| Edit Patient | `edit-patient` | `extra: Patient` |
| Clinic Services | `clinic-services` | - |
| Add Service | `add-clinic-service` | - |
| Edit Service | `edit-clinic-service` | `extra: ClinicService` |
| Doctor Schedules | `doctor-schedules` | - |
| Patient Reservations | `patient-reservations` | - |
| Add Reservation | `add-patient-reservation` | `extra: Patient` |
| Add Medical Record | `add-medical-record` | `extra: PatientReservation` |
| Detail Medical Record | `detail-medical-record` | `query: reservationId` |
| Select Clinic Services | `select-clinic-services` | - |
| Medical Records | `medical-records` | - |
| Transactions | `transactions` | - |
| Checkout Transaction | `checkout-transaction` | `extra: MedicalRecord`, `query: paymentMethod` |

## Navigation Patterns

### Navigate to Route
```dart
import 'package:go_router/go_router.dart';

// Push (add to stack)
context.pushNamed(PatientsScreen.routerName);

// Go (replace current)
context.goNamed(MainScreen.routerName);

// Push with data
context.pushNamed(
  EditPatientScreen.routerName,
  extra: patient,
);

// Push with query params
context.pushNamed(
  DetailMedicalRecordScreen.routerName,
  queryParameters: {'reservationId': id},
);
```

### Navigate from BLoC (Context-less)
```dart
// Use global key
import 'package:flutter_clinic/router/router.dart';

routerKey.currentContext?.pushNamed(LoginScreen.routerName);
```

### Go Back
```dart
context.pop();

// With result
context.pop(result);
```

## JIT Index Hints

### List All Routes
```bash
rg -n "routerName" lib/presentation/screens/ | grep "static const"
```

### Find Route Configuration
```bash
rg -n "GoRoute" lib/router/router.dart
```

### Find Navigation Calls
```bash
rg -n "pushNamed|goNamed|pop" lib/presentation/
```

## Common Gotchas

1. **Route Names Must Match:** Screen's `routerName` must match go_router's path/name:
   ```dart
   // In Screen
   static const routerName = 'patients';
   
   // In Router
   path: PatientsScreen.routerName,  // 'patients'
   name: PatientsScreen.routerName,  // 'patients'
   ```

2. **Extra Data Type Safety:** Always cast `state.extra` to expected type:
   ```dart
   builder: (context, state) => EditPatientScreen(
     patient: state.extra as Patient,  // Cast!
   ),
   ```

3. **Query Parameters are Strings:** Convert to appropriate types:
   ```dart
   reservationId: state.uri.queryParameters['reservationId']!,
   // Parse if needed: int.parse(state.uri.queryParameters['id']!)
   ```

4. **BLoC Lifecycle:** BLoCs provided in `pageBuilder` are disposed when route is popped.

5. **Deep Linking:** Routes with `/` prefix are absolute, without are relative to parent.

6. **Transition Consistency:** Always use `buildPageWithDefaultTransition` for consistent UX.

7. **Root Navigator Key:** Use `routerKey` for navigation without BuildContext:
   ```dart
   // In services/BLoCs without context
   routerKey.currentContext?.goNamed(MainScreen.routerName);
   ```

8. **Null Safety with Extra:** Handle null extra gracefully or use `!` if guaranteed:
   ```dart
   // If extra might be null
   patient: state.extra as Patient?,  // Nullable cast
   
   // If extra is required
   patient: state.extra as Patient,   // Will throw if null
   ```

## Pre-PR Checks
```bash
# Verify all screens have routerName
rg -n "static const routerName" lib/presentation/screens/ | wc -l

# Check for hardcoded route strings (should use Screen.routerName)
rg -n "pushNamed.*\"" lib/presentation/ | grep -v routerName

# Analyze
dart analyze lib/router
```
