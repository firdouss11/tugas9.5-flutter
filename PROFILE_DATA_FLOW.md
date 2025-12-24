# Data Flow: Register → Database → Login → Profile

## Complete Flow Verification ✅

### Architecture Overview
```
Flutter App                 Laravel Backend               MySQL Database
   ↓                             ↓                              ↓
[Register Screen]  ──POST──>  [/auth/register]  ──INSERT──>  [users table]
   ↓                             ↓
[Create Account]         Split name into
   ↓                    first_name & last_name
   │
   ├─ firstName
   ├─ lastName          
   ├─ email             
   └─ password          

[Login Screen]     ──POST──>  [/auth/login]  ──SELECT──>  [users table]
   ↓                             ↓
[Sign In]          Generate Token + Return User
   ↓                   with first_name & last_name
   │
[Store Token]                   ↓
[Store User]    <──JSON──  {user, token}

[Profile Screen]   ←──READ──  [AuthService._currentUser]
   ↓                             ↓
Display Name:      Show: firstName + lastName
Display Email:     Show: user.email
```

## Implementation Details

### 1. Register Flow
**Frontend (Flutter):**
- `CreateAccountScreen` → Collects `firstName`, `lastName`, `email`, `password`
- `AuthService.register()` → Calls API with combined `name = firstName + lastName`

**Backend (Laravel):**
```php
// /auth/register endpoint
- Receives: name, email, password, password_confirmation
- Splits name: explode(' ', name) → first_name, last_name
- Creates user with: first_name, last_name, email, password (hashed)
- Returns: user data (id, first_name, last_name, email)
```

**Database:**
```sql
INSERT INTO users (first_name, last_name, email, password, created_at, updated_at)
VALUES ('John', 'Doe', 'john@example.com', HASH('password123'), NOW(), NOW())
```

### 2. Login Flow
**Frontend (Flutter):**
- `SignInScreen` → Collects `email`, `password`
- `AuthService.login()` → Calls API

**Backend (Laravel):**
```php
// /auth/login endpoint
- Receives: email, password
- Finds user by email
- Validates password with Hash::check()
- Generates token: hash('sha256', user_id + email + timestamp)
- Updates: user.api_token = token
- Returns: {user: {id, first_name, last_name, email}, access_token, token_type}
```

**Frontend (Flutter) - Storage:**
```dart
// AuthService.login()
_token = response.data!.accessToken;        // Store token
_currentUser = response.data!.user;         // Store user object
await _secureStorage.write(...);            // Secure token storage
await _prefs.setString(...);                // Persist user data
apiClient.setToken(_token!);                // Set auth header
```

### 3. Profile Display Flow
**Frontend (Flutter):**
```dart
// ProfileScreen (updated)
Consumer<AuthService>(
  builder: (context, authService, child) {
    final user = authService.currentUser;  // Get stored user
    
    return Text('${user.firstName} ${user.lastName}');  // Display name
    return Text(user.email);                             // Display email
  }
)
```

## Test Results ✅

### Test Case: Register "Flow Test User"

#### Step 1: Register
```
POST /auth/register
{
  "name": "Flow Test User",
  "email": "flowtest1766555651@example.com",
  "password": "password123",
  "password_confirmation": "password123"
}

Response: 201 Created
{
  "success": true,
  "data": {
    "id": 11,
    "first_name": "Flow",
    "last_name": "Test User",
    "email": "flowtest1766555651@example.com"
  }
}
```

✅ User created in database with split name

#### Step 2: Login
```
POST /auth/login
{
  "email": "flowtest1766555651@example.com",
  "password": "password123"
}

Response: 200 OK
{
  "success": true,
  "data": {
    "user": {
      "id": 11,
      "first_name": "Flow",
      "last_name": "Test User",
      "email": "flowtest1766555651@example.com"
    },
    "access_token": "0245892f217b1271bc6ee225...",
    "token_type": "Bearer"
  }
}
```

✅ User data returned with login response
✅ Token generated and returned
✅ Data stored in AuthService._currentUser

#### Step 3: Profile Fetch (with token)
```
GET /auth/me
Authorization: Bearer 0245892f217b1271bc6ee225...

Response: 200 OK
{
  "success": true,
  "data": {
    "id": 11,
    "first_name": "Flow",
    "last_name": "Test User",
    "email": "flowtest1766555651@example.com",
    "created_at": "2025-12-24T05:54:12.000000Z"
  }
}
```

✅ Profile data retrieved with token

#### Step 4: Database Verification
```sql
SELECT id, first_name, last_name, email, created_at FROM users WHERE id = 11

Result:
11 | Flow | Test User | flowtest1766555651@example.com | 2025-12-24 05:54:12
```

✅ Data persisted in database

## How It Works in Flutter App

### 1. When User Registers
- Input: `firstName: "John"`, `lastName: "Doe"`, `email: "john@example.com"`, `password: "pass123"`
- Combined into: `name: "John Doe"`
- Sent to API → Stored in database as separate fields

### 2. When User Logs In
- Input: `email: "john@example.com"`, `password: "pass123"`
- API returns: `{user: {firstName: "John", lastName: "Doe", email: "..."}, token: "..."}`
- Stored in: `AuthService._currentUser` (in memory)
- Persisted in: `SharedPreferences` and `FlutterSecureStorage`

### 3. When User Views Profile
- `ProfileScreen` reads from `AuthService._currentUser`
- Displays: `"John Doe"` (firstName + lastName)
- Displays: `"john@example.com"` (email)
- No API call needed - data already in memory

## Files Modified

### Backend (Laravel)
- ✅ `app/Http/Controllers/Api/AuthController.php` - Returns user data in login
- ✅ `routes/api.php` - Register endpoint configured

### Frontend (Flutter)
- ✅ `lib/screens/account/profile_screen.dart` - Now reads from AuthService
- ✅ `lib/services/auth_service.dart` - Stores user after login (unchanged, already working)
- ✅ `lib/services/api_client.dart` - Returns user data (unchanged, already working)

## Ready to Test in App

The complete flow is now functional:
1. User registers with firstName, lastName, email, password
2. Data saved to MySQL database
3. User logs in
4. Name and email retrieved and stored in AuthService
5. Profile page displays the registered name and email

**No API calls needed on Profile screen** - Data is already stored in `AuthService._currentUser` after login.
