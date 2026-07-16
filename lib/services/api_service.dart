import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/booking_model.dart';

class ApiService {
  static const String baseUrl = 'https://photographer-backend-hfvm.onrender.com/api';

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password, 'role': 'photographer'}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) throw data['error'] ?? 'Login failed';
    return data;
  }

  static Future<List<BookingModel>> fetchBookings(String photographerId) async {
    final res = await http.get(
      Uri.parse('$baseUrl/bookings/photographer?photographerId=$photographerId'),
    );
    if (res.statusCode != 200) throw 'Failed to load bookings';
    final List list = jsonDecode(res.body);
    return list.map((j) => BookingModel.fromJson(j)).toList();
  }

  static Future<BookingModel> acceptBooking(String bookingId, String photographerId, String photographerName) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/bookings/$bookingId/accept'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'photographerId': photographerId, 'photographerName': photographerName}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) throw data['error'] ?? 'Failed to accept';
    return BookingModel.fromJson(data);
  }

  static Future<BookingModel> rejectBooking(String bookingId) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/bookings/$bookingId/reject'),
      headers: {'Content-Type': 'application/json'},
      body: '{}',
    );
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) throw data['error'] ?? 'Failed to reject';
    return BookingModel.fromJson(data);
  }

  static Future<BookingModel> completeBooking(String bookingId) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/bookings/$bookingId/complete'),
      headers: {'Content-Type': 'application/json'},
      body: '{}',
    );
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) throw data['error'] ?? 'Failed to complete';
    return BookingModel.fromJson(data);
  }

  static Future<Map<String, dynamic>> fetchStats() async {
    final res = await http.get(Uri.parse('$baseUrl/stats'));
    if (res.statusCode != 200) throw 'Failed to load stats';
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> checkEmail(String email) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/check-email'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'role': 'photographer'}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) throw data['error'] ?? 'Check failed';
    return data;
  }

  static Future<void> setPassword(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/set-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password, 'role': 'photographer'}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) throw data['error'] ?? 'Failed to set password';
  }

  static Future<Map<String, dynamic>> fetchPhotographerProfile(String id) async {
    final res = await http.get(Uri.parse('$baseUrl/photographers/$id'));
    if (res.statusCode != 200) throw 'Failed to load profile';
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> sendOtp(String email) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/send-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) throw data['error'] ?? 'Failed to send OTP';
    return data;
  }

  static Future<void> verifyOtp(String email, String otp) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/verify-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'otp': otp}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) throw data['error'] ?? 'Invalid OTP';
  }

  static Future<String> sendStartOtp(String bookingId) async {
    final res = await http.post(Uri.parse('$baseUrl/bookings/$bookingId/start-otp'),
        headers: {'Content-Type': 'application/json'}, body: '{}');
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) throw data['error'] ?? 'Failed';
    return data['otp'] as String;
  }

  static Future<BookingModel> verifyStartOtp(String bookingId, String otp) async {
    final res = await http.post(Uri.parse('$baseUrl/bookings/$bookingId/verify-start'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'otp': otp}));
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) throw data['error'] ?? 'Invalid OTP';
    return BookingModel.fromJson(data);
  }

  static Future<String> sendEndOtp(String bookingId) async {
    final res = await http.post(Uri.parse('$baseUrl/bookings/$bookingId/end-otp'),
        headers: {'Content-Type': 'application/json'}, body: '{}');
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) throw data['error'] ?? 'Failed';
    return data['otp'] as String;
  }

  static Future<BookingModel> verifyEndOtp(String bookingId, String otp) async {
    final res = await http.post(Uri.parse('$baseUrl/bookings/$bookingId/verify-end'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'otp': otp}));
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) throw data['error'] ?? 'Invalid OTP';
    return BookingModel.fromJson(data);
  }

  static Future<void> resetPassword(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/reset-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password, 'role': 'photographer'}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) throw data['error'] ?? 'Failed to reset password';
  }

  static Future<Map<String, dynamic>> updatePhotographerProfile(
    String id,
    Map<String, dynamic> updates, {
    String source = 'studio',
    String changedBy = '',
  }) async {
    final body = {...updates, '_source': source, '_changedBy': changedBy};
    final res = await http.patch(
      Uri.parse('$baseUrl/photographers/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) throw data['error'] ?? 'Failed to update profile';
    return data;
  }

  static Future<String> uploadMedia(String base64Data) async {
    final res = await http.post(
      Uri.parse('$baseUrl/upload'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'data': base64Data}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) throw data['error'] ?? 'Upload failed';
    return data['url'] as String;
  }

  static Future<List<Map<String, dynamic>>> fetchGlobalServices() async {
    final res = await http.get(Uri.parse('$baseUrl/services'));
    if (res.statusCode != 200) throw 'Failed to load services';
    return List<Map<String, dynamic>>.from(jsonDecode(res.body));
  }

  static Future<List<Map<String, dynamic>>> fetchGlobalAddons() async {
    final res = await http.get(Uri.parse('$baseUrl/addons'));
    if (res.statusCode != 200) throw 'Failed to load addons';
    return List<Map<String, dynamic>>.from(jsonDecode(res.body));
  }
}
