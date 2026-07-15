import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/report.dart';
import '../services/api_service.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  final ApiService _apiService = ApiService();
  final List<TextEditingController> _controllers = [
    TextEditingController(),
    TextEditingController(),
  ];
  List<Report>? _results;
  bool _isLoading = false;

  void _addCompany() {
    if (_controllers.length < 3) {
      setState(() {
        _controllers.add(TextEditingController());
      });
    }
  }

  void _removeCompany(int index) {
    if (_controllers.length > 2) {
      setState(() {
        _controllers.removeAt(index);
      });
    }
  }

  Future<void> _runComparison() async {
    final companies = _controllers
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    if (companies.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter at least 2 companies')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _results = null;
    });

    try {
      final results = await _apiService.compareCompanies(companies);
      setState(() {
        _results = results;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Comparison failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Company Comparison'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildInputSection(),
            const SizedBox(height: 24),
            if (_isLoading)
              const Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Analyzing companies sequentially...'),
                ],
              )
            else if (_results != null)
              _buildComparisonTable(),
          ],
        ),
      ),
    );
  }

  Widget _buildInputSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ..._controllers.asMap().entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: entry.value,
                        decoration: InputDecoration(
                          labelText: 'Company ${entry.key + 1}',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    if (_controllers.length > 2)
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () => _removeCompany(entry.key),
                      ),
                  ],
                ),
              );
            }),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_controllers.length < 3)
                  TextButton.icon(
                    onPressed: _addCompany,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Company'),
                  )
                else
                  const SizedBox.shrink(),
                ElevatedButton(
                  onPressed: _runComparison,
                  child: const Text('Compare'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: [
          const DataColumn(label: Text('Metric')),
          ..._results!.map((r) => DataColumn(label: Text(r.resolvedName))),
        ],
        rows: [
          DataRow(cells: [
            const DataCell(Text('Verdict', style: TextStyle(fontWeight: FontWeight.bold))),
            ..._results!.map((r) => DataCell(Text(r.verdict))),
          ]),
          DataRow(cells: [
            const DataCell(Text('Score')),
            ..._results!.map((r) => DataCell(Text(r.weightedScore.toStringAsFixed(1)))),
          ]),
          DataRow(cells: [
            const DataCell(Text('Confidence')),
            ..._results!.map((r) => DataCell(Text(r.confidence))),
          ]),
          DataRow(cells: [
            const DataCell(Text('Sector')),
            ..._results!.map((r) => DataCell(Text(r.sector))),
          ]),
          DataRow(cells: [
            const DataCell(Text('Public/Private')),
            ..._results!.map((r) => DataCell(Text(r.isPublic ? 'Public' : 'Private'))),
          ]),
        ],
      ),
    );
  }
}
