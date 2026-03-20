import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/patient.dart';

class PatientService {
  static const String apiUrl =
      'https://script.google.com/macros/s/AKfycbz39ZVfYknZz3ttSw-EYXIviXd9LMPcrK1up60kBwiecsaC-YAiEfVzHeaRQ2HkvI6S9A/exec';

  static const Map<String, String> _doctorMap = {
    'TESTE 01': 'DR. TESTE 01',
    'teste 02': 'DR. teste 02',
  };

  Future<List<Patient>> getPatientsForUser(String user) async {
    final normalizedUser = user.trim().toLowerCase();
    final doctorName = _doctorMap[normalizedUser] ?? user.trim();

    final uri = Uri.parse(
      apiUrl,
    ).replace(queryParameters: {'medico': doctorName});

    late final http.Response response;

    try {
      response = await http.get(uri);
    } catch (_) {
      throw Exception('network_error');
    }

    if (response.statusCode != 200) {
      throw Exception('http_error_${response.statusCode}');
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception('invalid_json');
    }

    if (decoded is! Map || decoded['ok'] != true || decoded['dados'] is! List) {
      throw Exception('invalid_api_response');
    }

    final List<dynamic> data = decoded['dados'];

    return data.map((item) {
      final map = Map<String, String>.from(
        (item as Map).map(
          (key, value) => MapEntry(key.toString(), value?.toString() ?? ''),
        ),
      );

      return Patient.fromMap(map);
    }).toList();
  }
}
