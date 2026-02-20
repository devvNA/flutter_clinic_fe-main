# Data Layer

## Package Identity
Data access layer. Implements repository interfaces, handles API calls via Dio, local storage via SharedPreferences. Converts external data to domain entities.

## Setup & Run
```bash
# No special setup needed
```

## Patterns & Conventions

### Repository Implementation Pattern
Repository interfaces are defined here but conceptually belong to domain layer.

```dart
// 1. Define interface
abstract interface class PatientRepository {
  Future<Result<Patient>> createPatient({required CreatePatientParams params});
  Future<Result<List<Patient>>> getPatients({required String patient});
  // ...
}

// 2. Implement in datasource
class PatientExternalDatasource implements PatientRepository {
  final Dio _dio;
  String baseUrl = dotenv.get('BASE_URL');
  
  PatientExternalDatasource({Dio? dio}) : _dio = dio ?? Dio();
  
  @override
  Future<Result<Patient>> createPatient({required CreatePatientParams params}) async {
    try {
      String apiUrl = '$baseUrl/patient';
      String? token = await AuthLocalDatasource().getToken();
      
      var response = await _dio.post(
        apiUrl,
        data: params.toJson(),
        options: Options(headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        }),
      );
      
      var result = response.data;
      if (result['status'] == true) {
        return Result.success(Patient.fromJson(result['data']));
      } else {
        return Result.failed(result['message']);
      }
    } on DioException catch (e) {
      return Result.failed(e.response?.data['message'] ?? 'Internal Server Error');
    }
  }
}
```

**DO:**
- `lib/data/repositories/master/patient/patient_repositories.dart`
- `lib/data/datasources/master/patient/patient_external_datasource.dart`
- Always implement repository interface
- Use `DioException` catch block for error handling
- Return `Result<T>` always

**DON'T:**
- Return raw responses - always parse to entities
- Throw exceptions - wrap in Result.failed()
- Access UI layer from datasources

### Datasource Structure
```
datasources/
├── auth/
│   ├── auth_external_datasource.dart    # API calls
│   └── auth_local_datasource.dart       # Local storage
├── master/
│   ├── patient/
│   ├── doctor/
│   ├── clinic_service/
│   └── doctor_schedule/
├── patient_reservation/
├── medical_record/
├── payment/
└── satu_sehat/
```

### External Datasource Pattern
```dart
class FeatureExternalDatasource implements FeatureRepository {
  final Dio _dio;
  String baseUrl = dotenv.get('BASE_URL');
  
  FeatureExternalDatasource({Dio? dio}) : _dio = dio ?? Dio();
  
  // CRUD operations return Result<T>
  // Always use try-catch with DioException
  // Always check result['status'] for API success
  // Parse JSON to Entity using .fromJson()
}
```

### Local Datasource Pattern
```dart
class AuthLocalDatasource {
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }
  
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }
  
  Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }
  
  // For complex objects, encode to JSON
  Future<void> saveAuthData(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_data', jsonEncode(user.toJson()));
  }
}
```

### Error Handling Pattern
```dart
try {
  var response = await _dio.get(apiUrl, options: ...);
  var result = response.data;
  
  if (result['status'] == true) {
    return Result.success(Entity.fromJson(result['data']));
  } else {
    return Result.failed(result['message']);
  }
} on DioException catch (e) {
  // Handle specific Dio errors
  if (e.response?.statusCode == 401) {
    await AuthLocalDatasource().removeToken();
  }
  return Result.failed(e.response?.data['message'] ?? 'Internal Server Error');
} catch (e) {
  return Result.failed('Unexpected error: $e');
}
```

### API Response Handling
Standard API response format expected:
```json
{
  "status": true,
  "message": "Success",
  "data": { ... },
  "meta": { ... }  // Optional pagination
}
```

Handle accordingly:
```dart
if (result['status'] == true) {
  // Parse data
  if (result['data'] is List) {
    return Result.success(
      (result['data'] as List).map((e) => Entity.fromJson(e)).toList()
    );
  }
  return Result.success(Entity.fromJson(result['data']));
} else {
  return Result.failed(result['message']);
}
```

## Key Files

### Repository Interfaces
| Repository | Path |
|------------|------|
| Auth | `repositories/auth/auth_repository.dart` |
| Patient | `repositories/master/patient/patient_repositories.dart` |
| Doctor | `repositories/master/doctor/doctor_repository.dart` |
| Clinic Service | `repositories/master/clinic_service/clinic_service_repository.dart` |
| Doctor Schedule | `repositories/master/doctor_schedule/doctor_schedule_repository.dart` |
| Patient Reservation | `repositories/patient_reservation/patient_reservation_repository.dart` |
| Medical Record | `repositories/medical_record/medical_record_repository.dart` |
| Payment | `repositories/payment/payment_repository.dart` |
| Satu Sehat | `repositories/satu_sehat/satu_sehat_repository.dart` |

### External Datasources
| Datasource | Path |
|------------|------|
| Auth | `datasources/auth/auth_external_datasource.dart` |
| Patient | `datasources/master/patient/patient_external_datasource.dart` |
| Doctor | `datasources/master/doctor/doctor_external_datasource.dart` |
| Clinic Service | `datasources/master/clinic_service/clinic_service_external_datasource.dart` |
| Doctor Schedule | `datasources/master/doctor_schedule/doctor_schedule_external_datasource.dart` |
| Patient Reservation | `datasources/patient_reservation/patient_reservation_external_datasource.dart` |
| Medical Record | `datasources/medical_record/medical_record_external_datasource.dart` |
| Payment/QRIS | `datasources/payment/payment_external_datasource.dart` |
| Satu Sehat | `datasources/satu_sehat/satu_sehat_external_datasource.dart` |

### Local Datasources
| Datasource | Path | Purpose |
|------------|------|---------|
| Auth Local | `datasources/auth/auth_local_datasource.dart` | Token, user data |
| Theme Local | `datasources/theme/theme_local_datasource.dart` | Dark/light mode |
| Satu Sehat Local | `datasources/satu_sehat/satu_sehat_local_datasource.dart` | SS tokens |

## JIT Index Hints

### Find Repository Interfaces
```bash
rg -n "abstract.*interface.*Repository" lib/data/repositories/
```

### Find Datasources
```bash
# List all external datasources
rg -n "class.*ExternalDatasource" lib/data/datasources/

# Find specific feature
rg -n "class.*ExternalDatasource" lib/data/datasources/master/
```

### Find API Endpoints
```bash
# List all API calls
rg -n "dio.get|dio.post|dio.put|dio.delete" lib/data/datasources/

# Find specific method
rg -n "dio.post" lib/data/datasources/auth/
```

### Find Local Storage Usage
```bash
rg -n "SharedPreferences" lib/data/datasources/
```

## Common Gotchas

1. **Base URL:** Always read from `.env`:
   ```dart
   String baseUrl = dotenv.get('BASE_URL');
   ```

2. **Authorization Header:** Most APIs need Bearer token:
   ```dart
   String? token = await AuthLocalDatasource().getToken();
   options: Options(headers: {
     'Authorization': 'Bearer $token',
   })
   ```

3. **FormData vs JSON:** 
   - Use `FormData.fromMap()` for multipart/form-data (file uploads)
   - Use direct `Map` for JSON APIs
   ```dart
   // Form data (for file uploads)
   data: FormData.fromMap({
     'field': value,
     'file': await MultipartFile.fromFile(path),
   })
   
   // JSON
   data: {'field': value}
   ```

4. **DioException Handling:** Always check `e.response?.data['message']` first, fallback to generic message.

5. **Token Expiry:** On 401 errors, clear local auth data:
   ```dart
   if (e.response?.statusCode == 401) {
     await AuthLocalDatasource().removeAuthData();
     await AuthLocalDatasource().removeToken();
   }
   ```

6. **Logging:** Use `dart:developer` log for debugging API calls:
   ```dart
   import 'dart:developer';
   log('API URL: $apiUrl');
   log('Response: ${response.data}');
   ```

7. **HTTP Override:** For development with self-signed SSL:
   ```dart
   // lib/common/http_override.dart
   class MyHttpOverrides extends HttpOverrides {
     @override
     HttpClient createHttpClient(SecurityContext? context) {
       return super.createHttpClient(context)
         ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
     }
   }
   ```

8. **Base URL Trailing Slash:** Be careful with URL construction:
   ```dart
   // Good
   '$baseUrl/patient'
   
   // Bad (double slash if baseUrl ends with /)
   '$baseUrl/patient'
   ```

## Pre-PR Checks
```bash
# Check for hardcoded URLs (should use dotenv)
rg -n "http://|https://" lib/data/datasources/ | grep -v dotenv | grep -v log

# Verify error handling
grep -r "DioException" lib/data/datasources/ | wc -l  # Should match number of API calls

# Analyze
dart analyze lib/data
```
