import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api_client.dart';
import '../../models/user_model.dart';
import '../../services/api_service.dart';

class AuthState {
  final UserModel? user;
  final String? token;
  final bool isLoading;
  final String? error;

  const AuthState({
    required this.user,
    required this.token,
    required this.isLoading,
    required this.error,
  });

  const AuthState.initial()
      : user = null,
        token = null,
        isLoading = false,
        error = null;

  bool get isAuthed => user != null && token != null;

  AuthState copyWith({
    UserModel? user,
    String? token,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      user: user ?? this.user,
      token: token ?? this.token,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());
final apiServiceProvider =
    Provider<ApiService>((ref) => ApiService(ref.read(apiClientProvider)));

class AuthNotifier extends Notifier<AuthState> {
  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user';

  @override
  AuthState build() {
    _loadPersistedState();
    return const AuthState.initial();
  }

  Future<void> _loadPersistedState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      final userJson = prefs.getString(_userKey);

      if (token != null && userJson != null) {
        final user = UserModel.fromJson(json.decode(userJson) as Map<String, dynamic>);
        ref.read(apiClientProvider).setToken(token);
        state = AuthState(user: user, token: token, isLoading: false, error: null);
      }
    } catch (e) {
      print('Error loading persisted auth: $e');
    }
  }

  Future<void> login({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final api = ref.read(apiServiceProvider);
      final result = await api.login(email: email, password: password);
      
      await _persistAuth(result.token, result.user);
      
      state = state.copyWith(
        isLoading: false,
        token: result.token,
        user: result.user,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final api = ref.read(apiServiceProvider);
      final result = await api.register(name: name, email: email, password: password);
      
      await _persistAuth(result.token, result.user);
      
      state = state.copyWith(
        isLoading: false,
        token: result.token,
        user: result.user,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> _persistAuth(String token, UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, json.encode(user.toJson()));
    ref.read(apiClientProvider).setToken(token);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    ref.read(apiClientProvider).setToken(null);
    state = const AuthState.initial();
  }
}

final authProvider =
    NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

