import 'dart:convert';

class Report {
  final String? id;
  final String companyInput;
  final String resolvedName;
  final String sector;
  final bool isPublic;
  final List<String> researchQueries;
  final Evidence evidence;
  final List<RevenueHistory> revenueHistory;
  final List<Score> scores;
  final double weightedScore;
  final String verdict;
  final String confidence;
  final String thesis;
  final List<String> risks;
  final int revisionCount;
  final List<String> criticNotes;
  final List<Trace> trace;
  final DateTime? createdAt;

  Report({
    this.id,
    required this.companyInput,
    required this.resolvedName,
    required this.sector,
    required this.isPublic,
    required this.researchQueries,
    required this.evidence,
    required this.revenueHistory,
    required this.scores,
    required this.weightedScore,
    required this.verdict,
    required this.confidence,
    required this.thesis,
    required this.risks,
    required this.revisionCount,
    required this.criticNotes,
    required this.trace,
    this.createdAt,
  });

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      id: json['_id'] ?? json['id'],
      companyInput: json['companyInput'] ?? '',
      resolvedName: json['resolvedName'] ?? '',
      sector: json['sector'] ?? '',
      isPublic: json['isPublic'] ?? false,
      researchQueries: List<String>.from(json['researchQueries'] ?? []),
      evidence: Evidence.fromJson(json['evidence'] ?? {}),
      revenueHistory: (json['revenueHistory'] as List?)
              ?.map((e) => RevenueHistory.fromJson(e))
              .toList() ??
          [],
      scores: (json['scores'] as List?)
              ?.map((e) => Score.fromJson(e))
              .toList() ??
          [],
      weightedScore: (json['weightedScore'] as num?)?.toDouble() ?? 0.0,
      verdict: json['verdict'] ?? '',
      confidence: json['confidence'] ?? '',
      thesis: json['thesis'] ?? '',
      risks: List<String>.from(json['risks'] ?? []),
      revisionCount: json['revisionCount'] ?? 0,
      criticNotes: List<String>.from(json['criticNotes'] ?? []),
      trace: (json['trace'] as List?)
              ?.map((e) => Trace.fromJson(e))
              .toList() ??
          [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
    );
  }
}

class Evidence {
  final String financials;
  final String news;
  final String competitive;
  final String leadership;

  Evidence({
    required this.financials,
    required this.news,
    required this.competitive,
    required this.leadership,
  });

  factory Evidence.fromJson(Map<String, dynamic> json) {
    return Evidence(
      financials: json['financials'] ?? '',
      news: json['news'] ?? '',
      competitive: json['competitive'] ?? '',
      leadership: json['leadership'] ?? '',
    );
  }
}

class RevenueHistory {
  final int year;
  final double? revenueUsd;
  final String source;

  RevenueHistory({
    required this.year,
    this.revenueUsd,
    required this.source,
  });

  factory RevenueHistory.fromJson(Map<String, dynamic> json) {
    return RevenueHistory(
      year: json['year'] ?? 0,
      revenueUsd: (json['revenueUsd'] as num?)?.toDouble(),
      source: json['source'] ?? '',
    );
  }
}

class Score {
  final String factor;
  final double weight;
  final double score;
  final String evidence;

  Score({
    required this.factor,
    required this.weight,
    required this.score,
    required this.evidence,
  });

  factory Score.fromJson(Map<String, dynamic> json) {
    return Score(
      factor: json['factor'] ?? '',
      weight: (json['weight'] as num?)?.toDouble() ?? 0.0,
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
      evidence: json['evidence'] ?? '',
    );
  }
}

class Trace {
  final String agent;
  final String step;
  final String detail;
  final DateTime? ts;

  Trace({
    required this.agent,
    required this.step,
    required this.detail,
    this.ts,
  });

  factory Trace.fromJson(Map<String, dynamic> json) {
    return Trace(
      agent: json['agent'] ?? '',
      step: json['step'] ?? '',
      detail: json['detail'] ?? '',
      ts: json['ts'] != null ? DateTime.parse(json['ts']) : null,
    );
  }
}
