# API Integration Guide - Kede Grocery App

## 📚 Ringkasan

Dokumentasi ini menjelaskan bagaimana mengintegrasikan REST API Laravel 12 dengan Laravel Passport ke dalam Flutter aplikasi Kede Grocery.

## 🚀 Quick Start

### 1. Dependencies yang Diperlukan

Sudah ditambahkan ke `pubspec.yaml`:
```yaml
dependencies:
  http: ^1.1.0
  flutter_secure_storage: ^9.0.0
  shared_preferences: ^2.2.2
  provider: ^6.1.1
```

### 2. Struktur Project

```
lib/
├── models/
│   ├── user.dart                      # User model
│   ├── auth_response.dart             # Auth response model
│   ├── api_response.dart              # Generic API response wrapper
│   ├── users_pagination_response.dart # Pagination response
│   └── index.dart                     # Export semua models
├── services/
│   ├── api_client.dart                # HTTP client untuk API calls
│   ├── auth_service.dart              # Authentication service dengan Provider
│   ├── user_service.dart              # User management service
│   └── index.dart                     # Export semua services
├── screens/
│   ├── auth/
│   │   ├── signin_screen.dart         # Updated dengan API integration
│   │   └── create_account_screen.dart # Perlu diupdate
│   └── account/
│       └── profile_screen.dart        # Perlu diupdate
└── utils/
    └── api_documentation.dart         # Dokumentasi dan contoh
```

## 🔐 Authentication Flow

### Login
```dart
final authService = context.read<AuthService>();
final success = await authService.login(
  email: 'user@example.com',
  password: 'password123',
);

if (success) {
  // Token tersimpan otomatis di secure storage
  // User bisa akses authService.currentUser
  // User bisa akses authService.token
}
```

### Register
```dart
final success = await authService.register(
  name: 'John Doe',
  email: 'john@example.com',
  password: 'password123',
  passwordConfirmation: 'password123',
);
```

### Logout
```dart
final success = await authService.logout();
// Token dan user data akan dihapus
```

### Current User
```dart
Consumer<AuthService>(
  builder: (context, authService, _) {
    return Text(authService.currentUser?.name ?? 'Guest');
  },
)
```

## 👥 User Management

### Fetch All Users
```dart
final userService = context.read<UserService>();
await userService.fetchAllUsers(page: 1, perPage: 15);

// Akses users
final users = userService.users;
final totalUsers = userService.totalUsers;
final currentPage = userService.currentPage;
```

### Fetch Single User
```dart
await userService.fetchUserById(userId);
final user = userService.selectedUser;
```

### Update User
```dart
final success = await userService.updateUser(
  id: userId,
  name: 'New Name',
  email: 'newemail@example.com',
);
```

### Delete User
```dart
final success = await userService.deleteUser(userId);
```

## 🛠️ Configuration

### Base URL

Edit di `lib/services/api_client.dart`:

**Development:**
```dart
static const String baseUrl = 'http://localhost:8000/api';
```

**Production:**
```dart
static const String baseUrl = 'https://api.yourcompany.com/api';
```

## 🔒 Token Management

Tokens disimpan secara aman menggunakan `flutter_secure_storage`:
- Tokens tidak pernah di-log
- Tokens di-refresh otomatis saat expired
- Tokens dihapus saat logout

## ⚠️ Error Handling

### API Exceptions
```dart
try {
  await authService.login(email: email, password: password);
} on ApiException catch (e) {
  // Handle API errors
  print('Error: ${e.message}');
  print('Status: ${e.statusCode}');
} on NetworkException catch (e) {
  // Handle network errors
  print('Network error: ${e.message}');
}
```

### Service Error Tracking
```dart
Consumer<AuthService>(
  builder: (context, authService, _) {
    if (authService.error != null) {
      // Display error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authService.error!)),
      );
    }
  },
)
```

## 📋 API Endpoints Overview

### Authentication
- `POST /auth/register` - Register user baru
- `POST /auth/login` - Login user
- `GET /auth/me` - Get current user (Authenticated)
- `POST /auth/logout` - Logout user (Authenticated)
- `POST /auth/refresh` - Refresh token (Authenticated)

### User Management
- `GET /users` - Get semua users (Authenticated, Paginated)
- `GET /users/{id}` - Get user by ID (Authenticated)
- `PUT /users/{id}` - Update user (Authenticated)
- `DELETE /users/{id}` - Delete user (Authenticated)

## 🎯 Best Practices

1. **Selalu gunakan Consumer widget untuk UI updates:**
   ```dart
   Consumer<AuthService>(
     builder: (context, authService, _) {
       // UI rebuild otomatis saat state berubah
     },
   )
   ```

2. **Show loading indicators:**
   ```dart
   if (authService.isLoading) {
     return CircularProgressIndicator();
   }
   ```

3. **Validate input sebelum request:**
   ```dart
   if (email.isEmpty || password.isEmpty) {
     // Show error
     return;
   }
   ```

4. **Handle token refresh gracefully:**
   - Token refresh dilakukan otomatis
   - Jika refresh gagal, user di-redirect ke login

## 🧪 Testing

### Test Login
```bash
# Start Laravel server
cd kede_prak
php artisan serve

# Test dengan credentials yang sudah terdaftar
Email: user@example.com
Password: password
```

### API Testing Tools
- Postman (included: `Laravel_Passport_API.postman_collection.json`)
- REST Client (VS Code Extension)
- Thunder Client

## 📝 Next Steps

1. **Update CreateAccountScreen** - Integrate register API
2. **Update ProfileScreen** - Display current user data
3. **Add Password Change Screen** - Add endpoint untuk change password
4. **Add Product API** - Konsumsi product endpoints
5. **Add Cart API** - Integrasi shopping cart dengan backend
6. **Add Order API** - Handle order management

## 📞 Support

Untuk masalah atau pertanyaan:
1. Cek file `lib/utils/api_documentation.dart` untuk detailed examples
2. Lihat dokumentasi di folder `kede_prak/` untuk API spec lengkap
3. Periksa status code dan error messages di console
