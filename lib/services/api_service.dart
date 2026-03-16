import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  static const String _baseUrl = 'https://fitness-tracker-back-ddb8727b84cd.herokuapp.com/api';
  static const _storage = FlutterSecureStorage();

  // ============================================
  // TOKEN
  // ============================================

  static Future<void> saveToken(String token) async {
    await _storage.write(key: 'jwt_token', value: token);
  }

  static Future<String?> getToken() async {
    return await _storage.read(key: 'jwt_token');
  }

  static Future<void> deleteToken() async {
    await _storage.delete(key: 'jwt_token');
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  // ============================================
  // HEADERS
  // ============================================

  static Future<Map<String, String>> _headers({bool auth = false}) async {
    final headers = {'Content-Type': 'application/json'};
    if (auth) {
      final token = await getToken();
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // ============================================
  // HELPER
  // ============================================

  static dynamic _parse(http.Response res) {
    final body = jsonDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return body['data'];
    } else {
      throw Exception(body['message'] ?? 'Napaka');
    }
  }

  // ============================================
  // AUTH
  // ============================================

  static Future<Map> register(String ime, String priimek, String email, String geslo) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/register'),
      headers: await _headers(),
      body: jsonEncode({'ime': ime, 'priimek': priimek, 'email': email, 'geslo': geslo}),
    );
    return _parse(res);
  }

  static Future<Map> login(String email, String geslo) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/login'),
      headers: await _headers(),
      body: jsonEncode({'email': email, 'geslo': geslo}),
    );
    final data = _parse(res);
    await saveToken(data['token']);
    return data['user'];
  }

  static Future<void> logout() async {
    await deleteToken();
  }

  // ============================================
  // USERS
  // ============================================

  static Future<Map> getUser() async {
    final res = await http.get(
      Uri.parse('$_baseUrl/user'),
      headers: await _headers(auth: true),
    );
    return _parse(res);
  }

  static Future<void> updateUser(String ime, String priimek, String email) async {
    final res = await http.put(
      Uri.parse('$_baseUrl/user'),
      headers: await _headers(auth: true),
      body: jsonEncode({'ime': ime, 'priimek': priimek, 'email': email}),
    );
    _parse(res);
  }

  static Future<void> updatePassword(String geslo) async {
    final res = await http.put(
      Uri.parse('$_baseUrl/user/password'),
      headers: await _headers(auth: true),
      body: jsonEncode({'geslo': geslo}),
    );
    _parse(res);
  }

  static Future<void> deleteUser() async {
    final res = await http.delete(
      Uri.parse('$_baseUrl/user'),
      headers: await _headers(auth: true),
    );
    _parse(res);
  }

  // ============================================
  // WORKOUTS
  // ============================================

  static Future<List> getWorkouts() async {
    final res = await http.get(
      Uri.parse('$_baseUrl/workouts'),
      headers: await _headers(auth: true),
    );
    return _parse(res);
  }

  static Future<Map> createWorkout(String datum, {String? opomba}) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/workouts'),
      headers: await _headers(auth: true),
      body: jsonEncode({'datum': datum, 'opomba': opomba}),
    );
    return _parse(res);
  }

  static Future<List> getWorkoutDetail(int workoutId) async {
    final res = await http.get(
      Uri.parse('$_baseUrl/workouts/$workoutId'),
      headers: await _headers(auth: true),
    );
    return _parse(res);
  }

  static Future<void> updateWorkout(int workoutId, String datum, {String? opomba}) async {
    final res = await http.put(
      Uri.parse('$_baseUrl/workouts/$workoutId'),
      headers: await _headers(auth: true),
      body: jsonEncode({'datum': datum, 'opomba': opomba}),
    );
    _parse(res);
  }

  static Future<void> deleteWorkout(int workoutId) async {
    final res = await http.delete(
      Uri.parse('$_baseUrl/workouts/$workoutId'),
      headers: await _headers(auth: true),
    );
    _parse(res);
  }

  // ============================================
  // EXERCISES
  // ============================================

  static Future<List> getExercises() async {
    final res = await http.get(
      Uri.parse('$_baseUrl/exercises'),
      headers: await _headers(auth: true),
    );
    return _parse(res);
  }

  static Future<Map> createExercise(String naziv) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/exercises'),
      headers: await _headers(auth: true),
      body: jsonEncode({'naziv': naziv}),
    );
    return _parse(res);
  }

  static Future<void> updateExercise(int exerciseId, String naziv) async {
    final res = await http.put(
      Uri.parse('$_baseUrl/exercises/$exerciseId'),
      headers: await _headers(auth: true),
      body: jsonEncode({'naziv': naziv}),
    );
    _parse(res);
  }

  static Future<void> deleteExercise(int exerciseId) async {
    final res = await http.delete(
      Uri.parse('$_baseUrl/exercises/$exerciseId'),
      headers: await _headers(auth: true),
    );
    _parse(res);
  }

  // ============================================
  // WORKOUT SETS
  // ============================================

  static Future<Map> addSet(int workoutId, int exerciseId, int serija,
      int ponovitve, double tezaKg, {int? pocutje, String? opomba}) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/workouts/$workoutId/sets'),
      headers: await _headers(auth: true),
      body: jsonEncode({
        'exercise_id': exerciseId,
        'serija': serija,
        'ponovitve': ponovitve,
        'teza_kg': tezaKg,
        'pocutje': pocutje,
        'opomba': opomba,
      }),
    );
    return _parse(res);
  }

  static Future<void> updateSet(int setId, int serija, int ponovitve,
      double tezaKg, {int? pocutje, String? opomba}) async {
    final res = await http.put(
      Uri.parse('$_baseUrl/sets/$setId'),
      headers: await _headers(auth: true),
      body: jsonEncode({
        'serija': serija,
        'ponovitve': ponovitve,
        'teza_kg': tezaKg,
        'pocutje': pocutje,
        'opomba': opomba,
      }),
    );
    _parse(res);
  }

  static Future<void> deleteSet(int setId) async {
    final res = await http.delete(
      Uri.parse('$_baseUrl/sets/$setId'),
      headers: await _headers(auth: true),
    );
    _parse(res);
  }

  // ============================================
  // ANALITIKA
  // ============================================

  static Future<List> analyticsWeightByDay(int exerciseId) async {
    final res = await http.get(
      Uri.parse('$_baseUrl/analytics/weight/day/$exerciseId'),
      headers: await _headers(auth: true),
    );
    return _parse(res);
  }

  static Future<List> analyticsWeightByMonth(int exerciseId) async {
    final res = await http.get(
      Uri.parse('$_baseUrl/analytics/weight/month/$exerciseId'),
      headers: await _headers(auth: true),
    );
    return _parse(res);
  }

  static Future<List> analyticsMaxWeight(int exerciseId) async {
    final res = await http.get(
      Uri.parse('$_baseUrl/analytics/max/$exerciseId'),
      headers: await _headers(auth: true),
    );
    return _parse(res);
  }

  static Future<List> analyticsFeelingByDay() async {
    final res = await http.get(
      Uri.parse('$_baseUrl/analytics/feeling'),
      headers: await _headers(auth: true),
    );
    return _parse(res);
  }

  static Future<List> analyticsWorkoutsPerMonth() async {
    final res = await http.get(
      Uri.parse('$_baseUrl/analytics/workouts/month'),
      headers: await _headers(auth: true),
    );
    return _parse(res);
  }
}
