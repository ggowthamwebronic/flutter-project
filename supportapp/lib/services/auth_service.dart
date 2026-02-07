// services/auth_service.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class LoginResult {
  final bool success;
  final String message;

  LoginResult({
    required this.success,
    required this.message,
  });
}

class AuthService {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _accessTokenExpiryKey = 'access_token_expiry';
  static const String _usernameKey = 'username';
  static const String _passwordKey = 'password';
  static const String _environment = "demo";
  static const String _userEmailKey = 'user_email';
  static const String _baseUrl = "https://tawapi.obemannadbutik.se/v1"; // Your base URL here

  // Token expiry buffer (5 minutes)
  static const int _tokenExpiryBuffer = 300;

  String? _fcmToken;
  String? get fcmToken => _fcmToken;
   String? _userEmail;
  String? get userEmail => _userEmail;
  // Singleton
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  String? _accessToken;
  String? _refreshToken;
  DateTime? _accessTokenExpiry;
  String? _username;
  String? _password;

  // NEW: Callback for token expiry to navigate to login
  Function()? onTokenExpired;

  bool get isLoggedIn => _accessToken != null;

  // Getters
  String? get accessToken => _accessToken;
  bool get isAccessTokenExpired => _isAccessTokenExpired;

  Future<void> setFcmToken(String token) async {
    _fcmToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fcm_token', token);
  }

  Future<void> loadFcmToken() async {
    final prefs = await SharedPreferences.getInstance();
    _fcmToken = prefs.getString('fcm_token');
  }

  // Initialize from preferences
  Future<void> init() async {
    print(" AuthService.init → Loading saved data...");
    final prefs = await SharedPreferences.getInstance();

    _accessToken = prefs.getString(_accessTokenKey);
    _refreshToken = prefs.getString(_refreshTokenKey);
    _username = prefs.getString(_usernameKey);
    _password = prefs.getString(_passwordKey);
 _userEmail = prefs.getString(_userEmailKey);
    if (_accessToken != null) {
      final expiryString = prefs.getString(_accessTokenExpiryKey);
      if (expiryString != null) {
        _accessTokenExpiry = DateTime.parse(expiryString);
        print(" Loaded expiry from storage: $_accessTokenExpiry");
      } else {
        _accessTokenExpiry = _parseTokenExpiry(_accessToken!);
        print(" Parsed expiry from JWT: $_accessTokenExpiry");
      }
    }

    print(" Init complete. Logged in: $isLoggedIn");
    if (isLoggedIn) {
      print("   Access token: ${_accessToken != null}");
      print("   Refresh token: ${_refreshToken != null}");
      print("   Stored credentials: ${_username != null && _password != null}");
      print("   Token expiry: $_accessTokenExpiry");
      print("   Is expired: $_isAccessTokenExpired");
    }
  }

  // LOGIN API
  Future<LoginResult> login(String username, String password, {bool rememberMe = false}) async {
    print(" Login attempt → $username");
    try {
      final response = await http.post(
        Uri.parse("$_baseUrl/app/auth/login"),
        headers: {
          'Accept': 'application/json',
          'env': _environment,
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'email': username,
          'password': password,
        }),
      );

      print(" Login response: ${response.statusCode}");
final body =
    response.body.isNotEmpty ? json.decode(response.body) : null;
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Extract tokens
        if (data['tokens'] != null) {
          final tokens = data['tokens'];
          _accessToken = tokens['access']?['token'];
          _refreshToken = tokens['refresh']?['token'];
          
          if (tokens['access']?['expires'] != null) {
            final expiryString = tokens['access']['expires'];
            _accessTokenExpiry = DateTime.parse(expiryString);
          }
        } else {
          _accessToken = data['access_token'];
          _refreshToken = data['refresh_token'];
          
          if (_accessToken != null) {
            _accessTokenExpiry = _parseTokenExpiry(_accessToken!);
          }
        }
         _userEmail = username;

        // Save tokens and credentials if rememberMe is true
        final prefs = await SharedPreferences.getInstance();
         await prefs.setString(_userEmailKey, username);
        if (rememberMe && _accessToken != null && _refreshToken != null) {
          print(" Saving tokens and credentials (rememberMe = true)");
          
          _username = username;
          _password = password;
          
          await prefs.setString(_accessTokenKey, _accessToken!);
          await prefs.setString(_refreshTokenKey, _refreshToken!);
          await prefs.setString(_usernameKey, username);
          await prefs.setString(_passwordKey, password);
          
          if (_accessTokenExpiry != null) {
            await prefs.setString(_accessTokenExpiryKey, _accessTokenExpiry!.toIso8601String());
          }
        }

        print(" Login success");
         return LoginResult(
        success: _accessToken != null,
        message: 'Login successful',
      );
      } else {
        final serverMessage =
    body?['message'] ??
    body?['error'] ??
    'Invalid username and password';

        print(" Login failed → ${response.statusCode}: ${response.body}");
        return LoginResult(
          success: false,
          message: serverMessage,
        );
      }
    } catch (e) {
      print(" Login error: $e");
     return LoginResult(
  success: false,
  message: 'Something went wrong. Please try again.',
);

    }
  }

  Future<bool> refreshAccessToken() async {
  print("Refreshing access token...");

  // Must have stored login credentials
  if (_username == null || _password == null) {
    print("No stored credentials to re-login");
    return false;
  }

  try {
    if (_refreshToken != null) {
      print("Attempting refresh with refresh token");

      final response = await http.post(
        Uri.parse("$_baseUrl/auth/refresh-tokens"),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'env': _environment,
        },
        body: json.encode({"refreshToken": _refreshToken}),
      );

      print("Refresh response: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        _accessToken = data['tokens']?['access']?['token'];
        _refreshToken = data['tokens']?['refresh']?['token'];

        if (data['tokens']?['access']?['expires'] != null) {
          _accessTokenExpiry = DateTime.parse(data['tokens']['access']['expires']);
        }

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_accessTokenKey, _accessToken!);
        await prefs.setString(_refreshTokenKey, _refreshToken!);
        await prefs.setString(_accessTokenExpiryKey, _accessTokenExpiry!.toIso8601String());

        print("Token refreshed successfully");
        return true;
      }

      // ❗ If refresh returns 401 → re-login
      if (response.statusCode == 401) {
        print("Refresh token expired → using stored credentials to re-login");
        return await _reLoginWithStoredCredentials();
      }
    }

    // If refresh token is null → re-login
    print("No refresh token → re-login");
    return await _reLoginWithStoredCredentials();

  } catch (e) {
    print("Refresh error: $e");
    return await _reLoginWithStoredCredentials();
  }
}

  // NEW: Helper method to re-login with stored credentials
  Future<bool> _reLoginWithStoredCredentials() async {
    if (_username == null || _password == null) {
      print(" Cannot re-login: No stored credentials");
      await _handleTokenExpiry();
      return false;
    }

    print(" Attempting re-login with stored credentials");
    
    try {
      final result = await login(_username!, _password!, rememberMe: true);
      
      if (!result.success) {
        print(" Re-login failed");
        await _handleTokenExpiry();
        return false;
      }
      
      print(" Re-login successful");
      return true;
    } catch (e) {
      print(" Re-login error: $e");
      await _handleTokenExpiry();
      return false;
    }
  }

  // NEW: Get valid access token - use this in your API calls
  Future<String?> getValidAccessToken() async {
    if (_accessToken == null) {
      print(" No access token available");
      return null;
    }

    // Check if token is expired or about to expire
    if (_isAccessTokenExpired) {
      print(" Access token expired, refreshing...");
      final refreshed = await refreshAccessToken();
      
      if (!refreshed) {
        print(" Failed to refresh access token");
        return null;
      }
    }

    return _accessToken;
  }

  // NEW: Handle token expiry - clear data and redirect to login
  Future<void> _handleTokenExpiry() async {
    print(" Token expired - redirecting to login");
    await _clearTokens();
    
    // Trigger callback to navigate to login screen
    if (onTokenExpired != null) {
      onTokenExpired!();
    }
  }

  // Parse JWT expiry
  DateTime? _parseTokenExpiry(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;

      var payload = parts[1];
      
      while (payload.length % 4 != 0) {
        payload += '=';
      }
      
      payload = payload.replaceAll('-', '+').replaceAll('_', '/');
      
      final decodedBytes = base64.decode(payload);
      final decodedPayload = utf8.decode(decodedBytes);
      final payloadMap = json.decode(decodedPayload);

      if (payloadMap['exp'] != null) {
        final expiryTimestamp = payloadMap['exp'] as int;
        return DateTime.fromMillisecondsSinceEpoch(expiryTimestamp * 1000);
      }
    } catch (e) {
      print(" Error parsing token expiry: $e");
    }
    return null;
  }

  bool get _isAccessTokenExpired {
    if (_accessTokenExpiry == null || _accessToken == null) {
      return true;
    }

    final now = DateTime.now();
    final isExpired = now.add(Duration(seconds: _tokenExpiryBuffer)).isAfter(_accessTokenExpiry!);

    return isExpired;
  }
  

  
 

  // Clear tokens and credentials
  Future<void> _clearTokens() async {
    print(" Clearing all tokens and credentials...");
    _accessToken = null;
    _refreshToken = null;
    _accessTokenExpiry = null;
    _username = null;
    _password = null;
       _userEmail = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_accessTokenExpiryKey);
    await prefs.remove(_usernameKey);
    await prefs.remove(_passwordKey);
    await prefs.remove(_userEmailKey);
  }

  // Logout - User manually logs out
  Future<void> logout() async {
    print(" Logging out...");
    try {
      if (_accessToken != null) {
        await http.post(
          Uri.parse("$_baseUrl/app/auth/logout"),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $_accessToken',
            'Content-Type': 'application/json',
            'env': _environment,
          },
        );
      }
    } catch (e) {
      print(" Logout error: $e");
    }

    await _clearTokens();
    print(" Logout complete");
  }
}