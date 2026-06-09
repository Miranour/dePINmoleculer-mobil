import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../core/network/dio_client.dart';

class AuthRepository {
  final Dio _dio = DioClient().dio;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    serverClientId: '160600486367-328r5ldhja7pfftje94lucn6dq642cp3.apps.googleusercontent.com',
  );

  Future<bool> registerWithEmail(String email, String password) async {
    try {
      final response = await _dio.post('/auth/register', data: {
        'email': email,
        'password': password,
      });
      return response.statusCode == 201;
    } catch (e) {
      if (e is DioException) {
        final serverError = e.response?.data?['error'] ?? e.message;
        throw Exception('Kayıt hatası: $serverError');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> loginWithEmail(String email, String password) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200) {
        final token = response.data['token'];
        await _secureStorage.write(key: 'jwt_token', value: token);
        return response.data; // Return the whole data which might include verification status
      } else {
        throw Exception('Giriş başarısız: ${response.data['message'] ?? 'Bilinmeyen hata'}');
      }
    } catch (e) {
      if (e is DioException) {
        final serverError = e.response?.data?['error'] ?? e.message;
        throw Exception('Ağ hatası: $serverError');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> loginWithOAuth(String provider) async {
    try {
      if (provider == 'google') {
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
        if (googleUser == null) throw Exception('Google girişi iptal edildi.');

        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
        final String? idToken = googleAuth.idToken;

        if (idToken != null) {
          final response = await _dio.post('/auth/google', data: {
            'id_token': idToken,
          });

          if (response.statusCode == 200) {
            final token = response.data['token'];
            await _secureStorage.write(key: 'jwt_token', value: token);
            return response.data;
          } else {
            throw Exception('Google ile giriş yapılamadı.');
          }
        }
        throw Exception('ID Token alınamadı.');
      } else if (provider == 'orcid') {
        throw UnimplementedError('ORCID girişi henüz aktif değil.');
      }
      throw Exception('Desteklenmeyen sağlayıcı.');
    } catch (e) {
      if (e is DioException) {
        final serverError = e.response?.data?['error'] ?? e.message;
        throw Exception('Giriş hatası: $serverError');
      }
      throw Exception('Giriş hatası: $e');
    }
  }

  Future<Map<String, dynamic>> getUserProfile() async {
    try {
      final response = await _dio.get('/auth/profile');
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Profil bilgileri alınamadı.');
      }
    } catch (e) {
      throw Exception('Profil sorgulama hatası: $e');
    }
  }

  Future<void> verifyAccount() async {
    try {
      final response = await _dio.post('/auth/verify');
      if (response.statusCode != 200) {
        throw Exception('Doğrulama başarısız.');
      }
    } catch (e) {
      throw Exception('Doğrulama sırasında bir hata oluştu: $e');
    }
  }

  Future<void> logout() async {
    await _googleSignIn.signOut();
    await _secureStorage.delete(key: 'jwt_token');
  }

  Future<bool> hasToken() async {
    final token = await _secureStorage.read(key: 'jwt_token');
    return token != null;
  }
}
