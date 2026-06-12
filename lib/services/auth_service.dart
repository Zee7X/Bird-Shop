import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class AuthService {
  final _client = Supabase.instance.client;

  User? get currentUser => _client.auth.currentUser;
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<UserModel?> getUserData(String uid) async {
    try {
      final res = await _client.from('users').select().eq('id', uid).single();
      return UserModel.fromMap(res);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> register(String name, String email, String password) async {
    try {
      final res = await _client.auth.signUp(email: email, password: password);
      // Simpan ke public.users setelah register
      if (res.user != null) {
        await _client.from('users').insert({
          'id': res.user!.id,
          'name': name,
          'email': email,
          'role': 'user',
        });
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> login(String email, String password) async {
    try {
      await _client.auth.signInWithPassword(email: email, password: password);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  Future<String> getRole() async {
    try {
      final uid = _client.auth.currentUser!.id;
      final res = await _client.from('users').select('role').eq('id', uid).single();
      return res['role'] as String;
    } catch (e) {
      return 'user';
    }
  }
}
