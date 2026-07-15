import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_client_sse/constants/sse_subscribe_model.dart';
import 'package:flutter_client_sse/flutter_client_sse.dart';
import '../models/report.dart';

class ApiService {
  static const String baseUrl = 'https://ai-product-analysis-olca.onrender.com/api';

  Future<List<Report>> getHistory({int page = 1, int limit = 20}) async {
    final response = await http.get(Uri.parse('$baseUrl/history?page=$page&limit=$limit'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> items = data['items'];
      return items.map((json) => Report.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load history');
    }
  }

  Future<Report> getReportById(String id) async {
    final response = await http.get(Uri.parse('$baseUrl/history/$id'));

    if (response.statusCode == 200) {
      return Report.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load report');
    }
  }

  Stream<SSEModel> startResearch(String companyInput, {bool forceRerun = false}) {
    // Note: flutter_client_sse might not support POST with body directly in some versions
    // If it doesn't, we might need a different approach or the backend might need to support GET with query params for SSE.
    // However, the backend doc says POST /api/research.
    
    return SSEClient.subscribeToSSE(
      method: SSERequestType.POST,
      url: '$baseUrl/research',
      header: {
        "Accept": "text/event-stream",
        "Cache-Control": "no-cache",
        "Content-Type": "application/json",
      },
      body: {
        "companyInput": companyInput,
        "forceRerun": forceRerun,
      },
    );
  }

  Future<List<Report>> compareCompanies(List<String> companies, {bool forceRerun = false}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/compare'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'companies': companies,
        'forceRerun': forceRerun,
      }),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Report.fromJson(json)).toList();
    } else {
      throw Exception('Failed to compare companies');
    }
  }

  Future<bool> checkHealth() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/health'));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
