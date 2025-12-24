# 🧪 Testing Guide - API Integration

## Prerequisites

### 1. Backend Setup
```bash
cd kede_prak
php artisan serve
# Server akan jalan di http://localhost:8000
```

### 2. Database Setup
```bash
# Pastikan database sudah di-setup dan migrated
php artisan migrate
# (Jika belum ada test data)
php artisan db:seed
```

### 3. Flutter Setup
```bash
# Di folder: Kede - Grocery Mobile App
flutter pub get
flutter run
```

---

## 📋 Manual Testing Checklist

### Test 1: User Registration
**Scenario:** Daftar user baru
**Steps:**
1. Open app, go to "CREATE AN ACCOUNT" screen
2. Fill form:
   - First Name: "John"
   - Last Name: "Doe"
   - Email: "john@example.com"
   - Password: "password123"
   - Confirm: "password123"
3. Tap "CREATE AN ACCOUNT"

**Expected:**
- ✅ Loading indicator shows
- ✅ Success message appears
- ✅ Auto-redirect to sign in screen
- ✅ No errors in console
- ✅ User visible in database

**Debug If Fails:**
```
1. Check Laravel error logs:
   tail -f storage/logs/laravel.log

2. Check network response:
   Add print statements di api_client.dart untuk lihat response

3. Verify user created:
   php artisan tinker
   >>> App\Models\User::latest()->first()
```

---

### Test 2: User Login
**Scenario:** Login dengan user yang baru didaftar
**Steps:**
1. On Sign In screen
2. Enter email: "john@example.com"
3. Enter password: "password123"
4. Tap "SIGN IN"

**Expected:**
- ✅ Loading indicator shows
- ✅ Success message (Welcome, John Doe)
- ✅ Navigate to home screen
- ✅ No errors in console
- ✅ Token saved in secure storage

**Debug If Fails:**
```dart
// Add di signin_screen.dart untuk debug:
print('Email: $email');
print('Response: ${authService.error}');
```

---

### Test 3: Token Persistence
**Scenario:** Token bertahan setelah app restart
**Steps:**
1. Login successfully
2. Close app (hot exit, tidak hot reload)
3. Reopen app
4. Should skip signin dan langsung ke home

**Expected:**
- ✅ App auto-logs-in user
- ✅ Token loaded dari secure storage
- ✅ User data displayed
- ✅ No need to login again

**Debug If Fails:**
```
Check secure storage:
1. Android: Database di /data/data/package/secure_storage
2. iOS: Keychain
3. Use flutter_secure_storage package untuk debug
```

---

### Test 4: Logout
**Scenario:** User logout
**Steps:**
1. On home/profile screen
2. Tap logout button (setup dulu di profile screen)
3. Should redirect ke sign in

**Expected:**
- ✅ Token deleted
- ✅ User data cleared
- ✅ Navigate to sign in screen
- ✅ Reopen app masuk ke sign in screen

---

### Test 5: Error Handling
**Scenario:** Test berbagai error cases

**Test 5a: Invalid Credentials**
- Email: "john@example.com"
- Password: "wrongpassword"
- Expected: "Invalid credentials" error message

**Test 5b: Email Not Found**
- Email: "notexist@example.com"
- Password: "anypassword"
- Expected: "Invalid credentials" error message

**Test 5c: Email Already Exists (Register)**
- Register dengan email yang sudah ada
- Expected: "The email has already been taken." error

**Test 5d: Password Mismatch (Register)**
- Password: "password123"
- Confirm: "password456"
- Expected: Client-side validation error

**Test 5e: Network Error**
- Stop Laravel server
- Try login
- Expected: "Network error" message

---

### Test 6: User Management (Requires Auth)
**Scenario:** Fetch dan manage users
**Steps:**
1. Login dulu
2. Navigate ke screen yang fetch users (setup dulu)
3. Should show list of users

**Expected:**
- ✅ Users loaded dari API
- ✅ Pagination info shown
- ✅ No errors

---

## 🧑‍💻 Postman Testing

### Setup Postman

**1. Import Collection**
- Open Postman
- Click "Import"
- Select: `kede_prak/Laravel_Passport_API.postman_collection.json`
- Collection imported ✅

**2. Set Environment**
- Create new environment: "Kede Local"
- Add variable:
  ```
  base_url: http://localhost:8000/api
  token: (will be filled after login)
  ```

**3. Configure Pre-request Script** (Optional)
```javascript
// Automatically set token in headers
if (pm.environment.get("token")) {
    pm.request.headers.add({
        key: "Authorization",
        value: "Bearer " + pm.environment.get("token")
    });
}
```

---

### Postman Test Flow

**Step 1: Register New User**
```
POST /auth/register

Body (raw JSON):
{
  "name": "Test User",
  "email": "testuser@example.com",
  "password": "password123",
  "password_confirmation": "password123"
}

Expected Response (201):
{
  "success": true,
  "message": "User registered successfully",
  "data": {
    "id": 2,
    "name": "Test User",
    "email": "testuser@example.com"
  }
}
```

**Step 2: Login**
```
POST /auth/login

Body:
{
  "email": "testuser@example.com",
  "password": "password123"
}

Expected Response (200):
{
  "success": true,
  "message": "Login successful",
  "data": {
    "user": {
      "id": 2,
      "name": "Test User",
      "email": "testuser@example.com"
    },
    "access_token": "eyJ0eXAi...",
    "token_type": "Bearer"
  }
}

⚠️ COPY TOKEN untuk Step 3-6
```

**Step 3: Get Current User** (Authenticated)
```
GET /auth/me

Headers:
Authorization: Bearer {access_token}

Expected Response (200):
{
  "success": true,
  "data": {
    "id": 2,
    "name": "Test User",
    "email": "testuser@example.com"
  }
}
```

**Step 4: Get All Users** (Authenticated)
```
GET /users?page=1&per_page=15

Headers:
Authorization: Bearer {access_token}

Expected Response (200):
{
  "success": true,
  "data": {
    "data": [
      { "id": 1, "name": "...", "email": "..." },
      { "id": 2, "name": "Test User", "email": "testuser@example.com" }
    ],
    "links": { ... },
    "meta": { "current_page": 1, "total": 2, ... }
  }
}
```

**Step 5: Get Single User** (Authenticated)
```
GET /users/2

Headers:
Authorization: Bearer {access_token}

Expected Response (200):
{
  "success": true,
  "data": {
    "id": 2,
    "name": "Test User",
    "email": "testuser@example.com"
  }
}
```

**Step 6: Update User** (Authenticated)
```
PUT /users/2

Headers:
Authorization: Bearer {access_token}

Body:
{
  "name": "Updated Name",
  "email": "updated@example.com"
}

Expected Response (200):
{
  "success": true,
  "data": {
    "id": 2,
    "name": "Updated Name",
    "email": "updated@example.com"
  }
}
```

**Step 7: Refresh Token** (Authenticated)
```
POST /auth/refresh

Headers:
Authorization: Bearer {old_access_token}

Expected Response (200):
{
  "success": true,
  "message": "Token refreshed successfully",
  "data": {
    "access_token": "eyJ0eXAi...",
    "token_type": "Bearer"
  }
}

⚠️ TOKEN BERUBAH, update untuk next requests
```

**Step 8: Delete User** (Authenticated)
```
DELETE /users/2

Headers:
Authorization: Bearer {access_token}

Expected Response (200):
{
  "success": true,
  "message": "User deleted successfully"
}
```

**Step 9: Logout** (Authenticated)
```
POST /auth/logout

Headers:
Authorization: Bearer {access_token}

Expected Response (200):
{
  "success": true,
  "message": "Logout successful"
}
```

---

## 🐛 Debugging Tips

### 1. Check API Response
Add logging di `api_client.dart`:
```dart
print('Request: $method $endpoint');
print('Response Status: ${response.statusCode}');
print('Response Body: ${response.body}');
```

### 2. Check Token Storage
```dart
// Di main.dart atau any screen
final storage = FlutterSecureStorage();
final token = await storage.read(key: 'access_token');
print('Stored Token: $token');
```

### 3. Check AuthService State
```dart
Consumer<AuthService>(
  builder: (context, authService, _) {
    print('isAuthenticated: ${authService.isAuthenticated}');
    print('currentUser: ${authService.currentUser}');
    print('error: ${authService.error}');
    print('isLoading: ${authService.isLoading}');
    return SizedBox.shrink();
  },
)
```

### 4. Check Network Request
Use DevTools or logging:
```dart
// Add interceptor di ApiClient untuk log all requests
```

---

## ✅ Final Checklist

- [ ] Registration works
- [ ] Login works
- [ ] Token persists after restart
- [ ] Logout clears token
- [ ] Get current user works
- [ ] Error messages display correctly
- [ ] Loading indicators show
- [ ] API responses handled correctly
- [ ] No errors in Flutter console
- [ ] No errors in Laravel logs

---

## 📊 Success Criteria

✅ **All tests pass** = API integration successful
❌ **Any test fails** = Debug & fix before proceeding

---

## 📞 Need Help?

1. Check Flutter console for error messages
2. Check Laravel logs: `tail -f storage/logs/laravel.log`
3. Verify API is running: `curl http://localhost:8000/api/auth/login -X POST`
4. Check database: `php artisan tinker`
5. Review code in `lib/services/` folder

---

**Happy Testing! 🚀**
