import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

class Account {
  final String id, name, email, role;
  Account.fromJson(Map<String, dynamic> json)
      : id = json['id'] as String,
        name = json['name'] as String,
        email = json['email'] as String,
        role = json['role'] as String;
}

class AuthFailure implements Exception {
  final String message;
  final int status;
  const AuthFailure(this.message, [this.status = 0]);
}

class AuthService {
  static const base = String.fromEnvironment('KDT_API_URL',
      defaultValue: 'http://127.0.0.1:8000');
  static const role = 'passenger';
  static const storage = FlutterSecureStorage();
  static const key = 'kdt_passenger_token';
  static String? token;
  static final google = GoogleSignIn.instance;

  static Future<void>? _googleInitialization;

  static Future<void> initializeGoogle() {
    return _googleInitialization ??= google.initialize();
  }

  static Future<Map<String, dynamic>> request(String path,
      {Map<String, dynamic>? body, String? bearer}) async {
    final uri = Uri.parse('$base/api/v1/auth/$path');
    final headers = {
      'Content-Type': 'application/json',
      if (bearer != null) 'Authorization': 'Bearer $bearer'
    };
    final response = await (body == null
            ? http.get(uri, headers: headers)
            : http.post(uri, headers: headers, body: jsonEncode(body)))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = switch (response.statusCode) {
        401 => 'Invalid credentials or expired session',
        403 => 'Access denied',
        409 => 'Account already exists',
        422 => 'Check your account details',
        _ => 'Server request failed'
      };
      throw AuthFailure(message, response.statusCode);
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Account> profile(String value) async {
    final account = Account.fromJson(await request('me', bearer: value));
    if (account.role != role) {
      throw const AuthFailure('Wrong account type', 403);
    }
    return account;
  }

  static Future<Account?> restore() async {
    final value = await storage.read(key: key);
    if (value == null) return null;
    try {
      final account = await profile(value);
      token = value;
      return account;
    } on AuthFailure catch (e) {
      if (e.status == 401 || e.status == 403) {
        await logout();
        return null;
      }
      rethrow;
    }
  }

  static Future<Account> signIn(String email, String password,
      {String? name}) async {
    if (name != null) {
      await request('register', body: {
        'email': email,
        'password': password,
        'name': name,
        'role': role
      });
    }
    final result =
        await request('login', body: {'email': email, 'password': password});
    final value = result['access_token'] as String;
    final account = await profile(value);
    await storage.write(key: key, value: value);
    token = value;
    return account;
  }

  static Future<Account> signInWithGoogle(String idToken) async {
    final result = await request(
      'google',
      body: {
        'id_token': idToken,
        'role': role,
      },
    );

    final value = result['access_token'] as String;

    final account = await profile(value);

    await storage.write(
      key: key,
      value: value,
    );

    token = value;

    return account;
  }

  static Future<void> logout() async {
    await storage.delete(key: key);
    token = null;

    if (_googleInitialization != null) {
      try {
        await initializeGoogle();
        await google.signOut();
      } catch (_) {
        // KDT session has already been cleared.
      }
    }
  }
}
