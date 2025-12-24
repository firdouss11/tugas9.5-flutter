# 🚀 Quick Start Guide - API Integration

## 5 Menit Setup

### 1. Update Dependencies
```bash
flutter pub get
```

### 2. Initialize Services (main.dart)
Sudah dilakukan! ✅

### 3. Gunakan di Screen
```dart
import 'package:provider/provider.dart';
import 'package:uts_kelompok1/services/auth_service.dart';

// Login
final authService = context.read<AuthService>();
await authService.login(
  email: 'user@example.com',
  password: 'password123',
);

// Show loading state
Consumer<AuthService>(
  builder: (context, authService, _) {
    if (authService.isLoading) return CircularProgressIndicator();
    return Text('Logged in as: ${authService.currentUser?.name}');
  },
)
```

## API Endpoints Reference

### Authentication
```
POST   /api/auth/register       - Daftar user baru
POST   /api/auth/login          - Login
GET    /api/auth/me             - Get current user (needs token)
POST   /api/auth/logout         - Logout (needs token)
POST   /api/auth/refresh        - Refresh token (needs token)
```

### Users
```
GET    /api/users               - Get all users (needs token)
GET    /api/users/{id}          - Get user by ID (needs token)
PUT    /api/users/{id}          - Update user (needs token)
DELETE /api/users/{id}          - Delete user (needs token)
```

## Service Usage

### AuthService
```dart
// Available properties
authService.isAuthenticated    // bool
authService.currentUser        // User?
authService.token              // String?
authService.isLoading          // bool
authService.error              // String?

// Available methods
await authService.login()
await authService.register()
await authService.logout()
await authService.refreshToken()
authService.clearError()
```

### UserService
```dart
// Available properties
userService.users              // List<User>
userService.selectedUser       // User?
userService.isLoading          // bool
userService.error              // String?
userService.currentPage        // int
userService.totalPages         // int
userService.totalUsers         // int

// Available methods
await userService.fetchAllUsers()
await userService.fetchUserById()
await userService.updateUser()
await userService.deleteUser()
userService.clearError()
```

## Error Handling Example

```dart
try {
  final success = await authService.login(
    email: email,
    password: password,
  );
  
  if (success) {
    // Success
  } else {
    // Check authService.error
    showErrorDialog(authService.error ?? 'Login failed');
  }
} catch (e) {
  showErrorDialog(e.toString());
}
```

## Important Notes

1. **Token Auto-Refresh**: Token refresh otomatis dilakukan saat expired
2. **Secure Storage**: Token disimpan di flutter_secure_storage, tidak di SharedPreferences
3. **App Initialization**: AuthService auto-load token saat app start
4. **State Management**: Semua service adalah ChangeNotifier, gunakan Consumer untuk UI rebuild

## Testing Endpoints dengan Postman

Gunakan file: `kede_prak/Laravel_Passport_API.postman_collection.json`

**Setup:**
1. Import collection ke Postman
2. Set environment variable `base_url` = `http://localhost:8000/api`
3. Login dengan test user untuk mendapatkan token
4. Set token di authorization header

## Common Tasks

### Task: Show User List
```dart
Consumer<UserService>(
  builder: (context, userService, _) {
    if (userService.isLoading) return CircularProgressIndicator();
    if (userService.error != null) return Text('Error: ${userService.error}');
    
    return ListView.builder(
      itemCount: userService.users.length,
      itemBuilder: (context, index) {
        final user = userService.users[index];
        return ListTile(
          title: Text(user.name),
          subtitle: Text(user.email),
        );
      },
    );
  },
)
```

### Task: Prevent Unauthorized Access
```dart
Consumer<AuthService>(
  builder: (context, authService, _) {
    if (!authService.isAuthenticated) {
      return Center(
        child: ElevatedButton(
          onPressed: () => Navigator.pushNamed(context, '/signin'),
          child: Text('Please login'),
        ),
      );
    }
    
    return YourContent();
  },
)
```

### Task: Add Loading Overlay
```dart
if (authService.isLoading) {
  return Stack(
    children: [
      YourContent(),
      Positioned.fill(
        child: Container(
          color: Colors.black.withOpacity(0.3),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      ),
    ],
  );
}
```

## Files to Know

| File | Purpose |
|------|---------|
| `lib/services/api_client.dart` | HTTP client & API communication |
| `lib/services/auth_service.dart` | Authentication logic |
| `lib/services/user_service.dart` | User management logic |
| `lib/models/user.dart` | User data model |
| `API_INTEGRATION_README.md` | Full documentation |
| `lib/utils/api_documentation.dart` | Code examples & best practices |

## Next: Adding More Endpoints

To add new endpoints (e.g., Products):

1. Create model: `lib/models/product.dart`
2. Add methods to ApiClient in `lib/services/api_client.dart`
3. Create service: `lib/services/product_service.dart` (extends ChangeNotifier)
4. Add provider in `main.dart`
5. Use in screens: `context.read<ProductService>()`

---

**Ready to use!** Start testing the login/register screens. 🎉
