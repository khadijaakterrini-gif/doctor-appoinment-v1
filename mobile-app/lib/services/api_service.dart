import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class ApiService {
  static String get baseUrl => dotenv.env['API_URL'] ?? 'http://10.0.2.2:3000/auth';

  static String get _apiBase {
    final url = baseUrl;
    return url.endsWith('/auth') ? url.substring(0, url.length - 5) : url;
  }

  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  static Map<String, String> _headers({bool json = true}) {
    return {
      if (json) 'Content-Type': 'application/json',
    };
  }

  static Future<http.Response> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    final headers = _headers();
    if (auth) {
      final token = await _getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    final uri = Uri.parse('$_apiBase$path');
    final request = http.Request(method, uri);
    request.headers.addAll(headers);
    if (body != null) request.body = jsonEncode(body);

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode >= 400) {
      throw Exception(_errorMessage(response));
    }
    return response;
  }

  static String _errorMessage(http.Response response) {
    try {
      final data = jsonDecode(response.body);
      return data['error'] ?? data['message'] ?? 'Request failed (${response.statusCode})';
    } catch (_) {
      return 'Request failed (${response.statusCode})';
    }
  }

  // ---- Auth ----

  static Future<Map<String, dynamic>> register({
    required String role,
    required String email,
    required String password,
    required String name,
    String? dob,
    String? specialty,
    String? phone,
    String? gender,
    String? symptoms,
    String? licenseNumber,
    int? experienceYears,
    String? location,
    String? hospital,
    String? area,
    double? consultationFee,
  }) async {
    final body = <String, dynamic>{
      'role': role,
      'email': email,
      'password': password,
      'name': name,
    };
    if (dob != null) body['dob'] = dob;
    if (specialty != null) body['specialty'] = specialty;
    if (phone != null) body['phone'] = phone;
    if (gender != null) body['gender'] = gender;
    if (symptoms != null) body['symptoms'] = symptoms;
    if (licenseNumber != null) body['licenseNumber'] = licenseNumber;
    if (experienceYears != null) body['experienceYears'] = experienceYears;
    if (location != null) body['location'] = location;
    if (hospital != null) body['hospital'] = hospital;
    if (area != null) body['area'] = area;
    if (consultationFee != null) body['consultationFee'] = consultationFee;

    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: _headers(),
      body: jsonEncode(body),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_errorMessage(response));
    }
  }

  static Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    final response = await http.post(
      Uri.parse('$baseUrl/verify-otp'),
      headers: _headers(),
      body: jsonEncode({'email': email, 'otp': otp}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', data['token']);
      if (data['user'] != null) {
        await prefs.setString('user_role', data['user']['role']);
        await prefs.setString('user_email', data['user']['email']);
        await prefs.setString('user_id', '${data['user']['id']}');
        if (data['user']['name'] != null) {
          await prefs.setString('user_name', data['user']['name']);
        }
      }
      return data;
    } else {
      throw Exception(_errorMessage(response));
    }
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: _headers(),
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', data['token']);
      if (data['user'] != null) {
        await prefs.setString('user_role', data['user']['role']);
        await prefs.setString('user_email', data['user']['email']);
        await prefs.setString('user_id', '${data['user']['id']}');
        if (data['user']['name'] != null) {
          await prefs.setString('user_name', data['user']['name']);
        }
      }
      return data;
    } else {
      throw Exception(_errorMessage(response));
    }
  }

  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    final response = await http.post(
      Uri.parse('$baseUrl/forgot-password'),
      headers: _headers(),
      body: jsonEncode({'email': email}),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_errorMessage(response));
    }
  }

  static Future<Map<String, dynamic>> resetPassword(String email, String otp, String newPassword) async {
    final response = await http.post(
      Uri.parse('$baseUrl/reset-password'),
      headers: _headers(),
      body: jsonEncode({'email': email, 'otp': otp, 'newPassword': newPassword}),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_errorMessage(response));
    }
  }

  // ---- Patient ----

  static Future<Map<String, dynamic>> getPatientProfile() async {
    final res = await _send('GET', '/api/patient/profile');
    return jsonDecode(res.body)['patient'];
  }

  static Future<Map<String, dynamic>> updatePatientProfile(Map<String, dynamic> data) async {
    final res = await _send('PUT', '/api/patient/profile', body: data);
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> predictSpecialization(List<String> symptoms) async {
    final res = await _send('POST', '/api/ml/predict', body: {'symptoms': symptoms});
    return jsonDecode(res.body);
  }

  static Future<List<Doctor>> searchDoctors({String? query, String? specialty, String? location, String? area}) async {
    final qs = <String, String>{};
    if (query != null && query.isNotEmpty) qs['q'] = query;
    if (specialty != null && specialty.isNotEmpty) qs['specialty'] = specialty;
    if (location != null && location.isNotEmpty) qs['location'] = location;
    if (area != null && area.isNotEmpty) qs['area'] = area;
    final queryString = qs.isEmpty ? '' : '?${Uri(queryParameters: qs).query}';
    final res = await _send('GET', '/api/doctors/search$queryString');
    final data = jsonDecode(res.body);
    return (data['doctors'] as List).map((e) => Doctor.fromJson(e)).toList();
  }

  static Future<Doctor> getDoctorDetails(int id) async {
    final res = await _send('GET', '/api/doctors/$id');
    return Doctor.fromJson(jsonDecode(res.body)['doctor']);
  }

  static Future<Map<String, dynamic>> bookAppointment({
    required int doctorId,
    required DateTime date,
    required String time,
    String? reason,
  }) async {
    final res = await _send('POST', '/api/patient/appointments', body: {
      'doctorId': doctorId,
      'date': date.toIso8601String(),
      'time': time,
      if (reason != null && reason.isNotEmpty) 'reason': reason,
    });
    return jsonDecode(res.body);
  }

  static Future<List<Appointment>> getPatientAppointments() async {
    final res = await _send('GET', '/api/patient/appointments');
    final data = jsonDecode(res.body);
    return (data['appointments'] as List).map((e) => Appointment.fromJson(e)).toList();
  }

  static Future<Map<String, dynamic>> cancelAppointment(int id) async {
    final res = await _send('PUT', '/api/patient/appointments/$id/cancel');
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> rateDoctor({
    required int doctorId,
    required int rating,
    String? comment,
  }) async {
    final res = await _send('POST', '/api/patient/rate-doctor', body: {
      'doctorId': doctorId,
      'rating': rating,
      if (comment != null && comment.isNotEmpty) 'comment': comment,
    });
    return jsonDecode(res.body);
  }

  // ---- Doctor ----

  static Future<Map<String, dynamic>> getDoctorProfile() async {
    final res = await _send('GET', '/api/doctor/profile');
    return jsonDecode(res.body)['doctor'];
  }

  static Future<Map<String, dynamic>> updateDoctorProfile(Map<String, dynamic> data) async {
    final res = await _send('PUT', '/api/doctor/profile', body: data);
    return jsonDecode(res.body);
  }

  static Future<List<TimeSlot>> getTimeSlots() async {
    final res = await _send('GET', '/api/doctor/time-slots');
    final data = jsonDecode(res.body);
    return (data['timeSlots'] as List).map((e) => TimeSlot.fromJson(e)).toList();
  }

  static Future<Map<String, dynamic>> setTimeSlots(List<Map<String, dynamic>> slots) async {
    final res = await _send('PUT', '/api/doctor/time-slots', body: {'slots': slots});
    return jsonDecode(res.body);
  }

  static Future<List<Appointment>> getDoctorAppointments({String? status}) async {
    final qs = status != null && status.isNotEmpty ? '?status=$status' : '';
    final res = await _send('GET', '/api/doctor/appointments$qs');
    final data = jsonDecode(res.body);
    return (data['appointments'] as List).map((e) => Appointment.fromJson(e)).toList();
  }

  static Future<Map<String, dynamic>> updateAppointmentStatus(int id, String status) async {
    final res = await _send('PUT', '/api/doctor/appointments/$id/status', body: {'status': status});
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> getDoctorStats() async {
    final res = await _send('GET', '/api/doctor/stats');
    return jsonDecode(res.body)['stats'];
  }

  // ---- Notifications ----

  static Future<({List<NotificationItem> items, int unread})> getNotifications() async {
    final res = await _send('GET', '/api/notifications');
    final data = jsonDecode(res.body);
    final items = (data['notifications'] as List).map((e) => NotificationItem.fromJson(e)).toList();
    return (items: items, unread: (data['unreadCount'] ?? 0) as int);
  }

  static Future<Map<String, dynamic>> markNotificationRead(int id) async {
    final res = await _send('PUT', '/api/notifications/$id/read');
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> markAllNotificationsRead() async {
    final res = await _send('PUT', '/api/notifications/read-all');
    return jsonDecode(res.body);
  }

  // ---- Admin ----

  static Future<Map<String, dynamic>> getAdminDashboard() async {
    final res = await _send('GET', '/api/admin/dashboard');
    return jsonDecode(res.body)['stats'];
  }

  static Future<List<Doctor>> getAdminDoctors() async {
    final res = await _send('GET', '/api/admin/doctors');
    final data = jsonDecode(res.body);
    return (data['doctors'] as List).map((e) => Doctor.fromJson(e)).toList();
  }

  static Future<List<Map<String, dynamic>>> getAdminPatients() async {
    final res = await _send('GET', '/api/admin/patients');
    final data = jsonDecode(res.body);
    return (data['patients'] as List).cast<Map<String, dynamic>>();
  }

  static Future<List<Appointment>> getAdminAppointments() async {
    final res = await _send('GET', '/api/admin/appointments');
    final data = jsonDecode(res.body);
    return (data['appointments'] as List).map((e) => Appointment.fromJson(e)).toList();
  }

  static Future<Map<String, dynamic>> deleteDoctor(int id) async {
    final res = await _send('DELETE', '/api/admin/doctors/$id');
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> deletePatient(int id) async {
    final res = await _send('DELETE', '/api/admin/patients/$id');
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> updateAppointmentStatusAdmin(int id, String status) async {
    final res = await _send('PUT', '/api/admin/appointments/$id/status', body: {'status': status});
    return jsonDecode(res.body);
  }
}
