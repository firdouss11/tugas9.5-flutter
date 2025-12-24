/// API Integration Documentation and Examples
/// This file contains examples of how to use the API services

/*
  ========================================
  SETUP & INITIALIZATION
  ========================================
  
  1. Dependencies diperlukan di pubspec.yaml:
     - http: ^1.1.0
     - provider: ^6.1.1
     - flutter_secure_storage: ^9.0.0
     - shared_preferences: ^2.2.2
  
  2. Service Initialization (dalam main.dart):
     ```dart
     final apiClient = ApiClient();
     final authService = AuthService(apiClient: apiClient);
     await authService.initialize();
     
     MultiProvider(
       providers: [
         Provider<ApiClient>.value(value: apiClient),
         ChangeNotifierProvider.value(value: authService),
         ChangeNotifierProvider(
           create: (_) => UserService(apiClient: apiClient),
         ),
       ],
       child: MyApp(),
     )
     ```

  ========================================
  AUTHENTICATION EXAMPLES
  ========================================
  
  A. LOGIN
  --------
  ```dart
  final authService = context.read<AuthService>();
  final success = await authService.login(
    email: 'user@example.com',
    password: 'password123',
  );
  
  if (success) {
    final user = authService.currentUser;
    print('User: \${user?.firstName} \${user?.lastName}');
    print('Token: \${authService.token}');
  } else {
    print('Error: \${authService.error}');
  }
  ```
  
  B. REGISTER
  -----------
  ```dart
  final authService = context.read<AuthService>();
  final success = await authService.register(
    name: 'John Doe',
    email: 'john@example.com',
    password: 'password123',
    passwordConfirmation: 'password123',
  );
  
  if (success) {
    // After registration, user can login
    await authService.login(
      email: 'john@example.com',
      password: 'password123',
    );
  }
  ```
  
  C. LOGOUT
  ---------
  ```dart
  final authService = context.read<AuthService>();
  final success = await authService.logout();
  
  if (success) {
    Navigator.pushReplacementNamed(context, '/signin');
  }
  ```
  
  D. GET CURRENT USER
  -------------------
  ```dart
  Consumer<AuthService>(
    builder: (context, authService, _) {
      if (authService.isAuthenticated) {
        final user = authService.currentUser;
        final displayName = user != null ? '${user.firstName} ${user.lastName}' : 'User';
        return Text(displayName);
      }
      return Text('Not logged in');
    },
  )
  ```
  
  E. TOKEN REFRESH (Auto-handled)
  --------------------------------
  ```dart
  final authService = context.read<AuthService>();
  final success = await authService.refreshToken();
  ```

  ========================================
  USER MANAGEMENT EXAMPLES
  ========================================
  
  A. GET ALL USERS
  ----------------
  ```dart
  final userService = context.read<UserService>();
  
  // Fetch first page
  await userService.fetchAllUsers(page: 1, perPage: 15);
  
  Consumer<UserService>(
    builder: (context, userService, _) {
      if (userService.isLoading) return CircularProgressIndicator();
      
      if (userService.error != null) {
        return Text('Error: \${userService.error}');
      }
      
      return ListView.builder(
        itemCount: userService.users.length,
        itemBuilder: (context, index) {
          final user = userService.users[index];
          return ListTile(
            title: Text('${user.firstName} ${user.lastName}'),
            subtitle: Text(user.email),
          );
        },
      );
    },
  )
  ```
  
  B. GET SINGLE USER
  ------------------
  ```dart
  final userService = context.read<UserService>();
  await userService.fetchUserById(1);
  
  if (userService.selectedUser != null) {
    final user = userService.selectedUser;
    print('User: \${user?.firstName} \${user?.lastName}');
  }
  ```
  
  C. UPDATE USER
  ---------------
  ```dart
  final userService = context.read<UserService>();
  final success = await userService.updateUser(
    id: 1,
    name: 'New Name',
    email: 'newemail@example.com',
  );
  ```
  
  D. DELETE USER
  ---------------
  ```dart
  final userService = context.read<UserService>();
  final success = await userService.deleteUser(1);
  ```

  ========================================
  ERROR HANDLING
  ========================================
  
  1. API Exceptions:
  ```dart
  try {
    await authService.login(email: email, password: password);
  } on ApiException catch (e) {
    print('Status: \${e.statusCode}');
    print('Message: \${e.message}');
    print('Errors: \${e.errors}');
  } on NetworkException catch (e) {
    print('Network Error: \${e.message}');
  }
  ```
  
  2. Service Error Handling:
  ```dart
  Consumer<AuthService>(
    builder: (context, authService, _) {
      if (authService.error != null) {
        return AlertDialog(
          title: Text('Error'),
          content: Text(authService.error!),
          actions: [
            TextButton(
              onPressed: () {
                authService.clearError();
              },
              child: Text('OK'),
            ),
          ],
        );
      }
      return SizedBox.shrink();
    },
  )
  ```

  ========================================
  BEST PRACTICES
  ========================================
  
  1. Always check auth status before making requests:
     ```dart
     if (authService.isAuthenticated) {
       // Proceed with authenticated requests
     }
     ```
  
  2. Show loading indicators:
     ```dart
     if (userService.isLoading) {
       return Center(child: CircularProgressIndicator());
     }
     ```
  
  3. Handle tokens securely:
     - Tokens are stored in flutter_secure_storage
     - Never log tokens in production
     - Refresh tokens before they expire
  
  4. Use Consumer widget for UI updates:
     ```dart
     Consumer<AuthService>(
       builder: (context, authService, _) {
         // UI will rebuild when authService changes
       },
     )
     ```

  ========================================
  CONFIGURATION
  ========================================
  
  API Base URL can be modified in api_client.dart:
  
  ```dart
  static const String baseUrl = 'http://localhost:8000/api';
  ```
  
  Change to your production URL when deploying:
  ```dart
  static const String baseUrl = 'https://api.yourcompany.com/api';
  ```

*/

class ApiDocumentation {
  static const String documentation = '''
    API Integration Documentation
    
    This is a complete REST API integration for Flutter.
    See comments above for detailed usage examples.
  ''';
}
