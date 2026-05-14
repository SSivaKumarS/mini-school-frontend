import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/school_model.dart';
import '../utils/constants.dart';

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<School>> fetchSchools({
    String? search,
    String? location,
    String? board,
    int? minFees,
    int? maxFees,
  }) async {
    final queryParameters = <String, String>{};

    if (search != null && search.trim().isNotEmpty) {
      queryParameters['q'] = search.trim();
    }
    if (location != null && location != 'All Locations') {
      queryParameters['location'] = location;
    }
    if (board != null && board != 'All Boards') {
      queryParameters['board'] = board;
    }
    if (minFees != null) {
      queryParameters['minFees'] = minFees.toString();
    }
    if (maxFees != null) {
      queryParameters['maxFees'] = maxFees.toString();
    }

    final uri = Uri.parse('${AppConstants.apiBaseUrl}/schools').replace(
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );
    final response = await _client.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Unable to load schools. Please try again.');
    }

    final Map<String, dynamic> json = jsonDecode(response.body);
    final List<dynamic> data = json['data'] as List<dynamic>;
    return data
        .map((item) => School.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<School> fetchSchoolById(int id) async {
    final uri = Uri.parse('${AppConstants.apiBaseUrl}/schools/$id');
    final response = await _client.get(uri);

    if (response.statusCode == 404) {
      throw Exception('School not found.');
    }
    if (response.statusCode != 200) {
      throw Exception('Unable to load school details. Please try again.');
    }

    final Map<String, dynamic> json = jsonDecode(response.body);
    return School.fromJson(json['data'] as Map<String, dynamic>);
  }
}
