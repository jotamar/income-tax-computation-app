import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../models/client_data_model.dart';

class ApiService {
  static const String baseUrl = 'https://abc123.ngrok-free.app'; // <-- apna ngrok URL

  static Future<ClientData?> parsePdf({
    required Uint8List bytes,
    required String fileName,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/parse-pdf');

      final request = http.MultipartRequest('POST', uri);

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: fileName,
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('========== API DEBUG ==========');
      print('URL: $uri');
      print('STATUS CODE: ${response.statusCode}');
      print('BODY: ${response.body}');
      print('===============================');

      if (response.statusCode != 200) {
        return null;
      }

      final jsonData = jsonDecode(response.body);

      if (jsonData['success'] != true) {
        return null;
      }

      final parsed = jsonData['parsedData'];

      return ClientData(
        name: parsed['name'] ?? '',
        fatherName: parsed['fatherName'] ?? '',
        pan: parsed['pan'] ?? '',
        dob: parsed['dob'] ?? '',
        ay: parsed['ay'] ?? '',
        businessNature: parsed['businessNature'] ?? '',
        businessIncome: ((parsed['businessIncome'] ?? 0) as num).toDouble(),
        otherIncome: ((parsed['otherIncome'] ?? 0) as num).toDouble(),
        deduction80c: ((parsed['deduction80c'] ?? 0) as num).toDouble(),
        tds: ((parsed['tds'] ?? 0) as num).toDouble(),
      );
    } catch (e) {
      print('PARSE API ERROR: $e');
      return null;
    }
  }
}