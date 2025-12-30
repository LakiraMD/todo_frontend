// import 'dart:convert';
// import 'package:http/http.dart' as http;

// class ApiService {
//   static const String baseUrl = "http://localhost:3000";

//   static Future<Map<String, dynamic>> post(
//     String path,
//     Map<String, dynamic> body, {
//     String? token,
//   }) async {
//     final response = await http.post(
//       Uri.parse('$baseUrl$path'),
//       headers: {
//         'Content-Type': 'application/json',
//         if (token != null) 'Authorization': 'Bearer $token',
//       },
//       body: jsonEncode(body),
//     );

//     return _handleResponse(response);
//   }

//   static Future<List<dynamic>> get(
//     String path, {
//     String? token,
//   }) async {
//     final response = await http.get(
//       Uri.parse('$baseUrl$path'),
//       headers: {
//         if (token != null) 'Authorization': 'Bearer $token',
//       },
//     );

//     return jsonDecode(response.body);
//   }

//   static Map<String, dynamic> _handleResponse(http.Response response) {
//     if (response.statusCode >= 400) {
//       throw Exception(jsonDecode(response.body)['error']);
//     }
//     return jsonDecode(response.body);
//   }
// }
