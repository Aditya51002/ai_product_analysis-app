import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_client_sse/constants/sse_subscribe_model.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/report.dart';
import '../services/api_service.dart';
import 'report_details_screen.dart';

class ResearchScreen extends StatefulWidget {
  final String companyInput;
  const ResearchScreen({super.key, required this.companyInput});

  @override
  State<ResearchScreen> createState() => _ResearchScreenState();
}

class _ResearchScreenState extends State<ResearchScreen> {
  final ApiService _apiService = ApiService();
  final List<Trace> _traces = [];
  Report? _finalReport;
  bool _isDone = false;
  String? _error;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _startResearch();
  }

  void _startResearch() {
    try {
      _apiService.startResearch(widget.companyInput).listen(
        (SSEModel event) {
          if (event.event == 'trace') {
            if (event.data != null) {
              final Map<String, dynamic> data = json.decode(event.data!);
              setState(() {
                _traces.add(Trace.fromJson(data));
              });
              _scrollToBottom();
            }
          } else if (event.event == 'final') {
            if (event.data != null) {
              setState(() {
                _finalReport = Report.fromJson(json.decode(event.data!));
              });
            }
          } else if (event.event == 'done') {
            setState(() {
              _isDone = true;
            });
            if (_finalReport != null) {
               // Optional: Auto-navigate to details or just show a button
            }
          } else if (event.event == 'error') {
            setState(() {
              _error = event.data;
              _isDone = true;
            });
          }
        },
        onError: (e) {
          setState(() {
            _error = e.toString();
            _isDone = true;
          });
        },
      );
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isDone = true;
      });
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Researching: ${widget.companyInput}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (!_isDone)
              const LinearProgressIndicator()
            else if (_error != null)
              _buildError()
            else
              _buildSuccessHeader(),
            const SizedBox(height: 20),
            Expanded(
              child: _buildTraceList(),
            ),
            if (_isDone && _finalReport != null)
              _buildViewReportButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildError() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Row(
        children: [
          const Icon(Icons.error, color: Colors.red),
          const SizedBox(width: 12),
          Expanded(child: Text('Error: $_error')),
        ],
      ),
    );
  }

  Widget _buildSuccessHeader() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.green),
          const SizedBox(width: 12),
          const Expanded(child: Text('Research Complete!')),
        ],
      ),
    );
  }

  Widget _buildTraceList() {
    return ListView.builder(
      controller: _scrollController,
      itemCount: _traces.length,
      itemBuilder: (context, index) {
        final trace = _traces[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAgentBadge(trace.agent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trace.step,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      trace.detail,
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAgentBadge(String agent) {
    Color color;
    switch (agent.toLowerCase()) {
      case 'planner': color = Colors.blue; break;
      case 'research': color = Colors.purple; break;
      case 'writer': color = Colors.orange; break;
      case 'critic': color = Colors.red; break;
      default: color = Colors.grey;
    }
    return Container(
      width: 70,
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        agent.toUpperCase(),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildViewReportButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => ReportDetailsScreen(report: _finalReport),
            ),
          );
        },
        child: const Text('View Full Report'),
      ),
    );
  }
}
