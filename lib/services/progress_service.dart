import 'dart:convert';
import 'package:http/http.dart' as http;

// DeviceId sementara (nanti bisa diganti device_info_plus)
const kDeviceId = 'device-guru-001';

// Model response dari GET /widget/dashboard
class DashboardProgress {
  final int progressPercentage;
  final DateTime? lastAccessedAt;
  final List<int> visitedSectionIds;
  final LastChapter? lastChapter;
  final LastSection? lastSection;

  const DashboardProgress({
    required this.progressPercentage,
    required this.visitedSectionIds,
    this.lastAccessedAt,
    this.lastChapter,
    this.lastSection,
  });

  factory DashboardProgress.fromJson(Map<String, dynamic> json) {
    final recent = json['recentProgress'];
    if (recent == null) {
      return const DashboardProgress(
        progressPercentage: 0,
        visitedSectionIds: [],
      );
    }
    return DashboardProgress(
      progressPercentage: (recent['progressPercentage'] as num?)?.toInt() ?? 0,
      lastAccessedAt: recent['lastAccessedAt'] != null
          ? DateTime.tryParse(recent['lastAccessedAt'])
          : null,
      visitedSectionIds: (recent['visitedSectionIds'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          [],
      lastChapter: recent['lastChapter'] != null
          ? LastChapter.fromJson(recent['lastChapter'])
          : null,
      lastSection: recent['lastSection'] != null
          ? LastSection.fromJson(recent['lastSection'])
          : null,
    );
  }
}

class LastChapter {
  final int id;
  final String title;
  final int orderNumber;

  const LastChapter({
    required this.id,
    required this.title,
    required this.orderNumber,
  });

  factory LastChapter.fromJson(Map<String, dynamic> json) {
    return LastChapter(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String? ?? '',
      orderNumber: (json['orderNumber'] as num).toInt(),
    );
  }
}

class LastSection {
  final int id;
  final String title;
  final int orderNumber;

  const LastSection({
    required this.id,
    required this.title,
    required this.orderNumber,
  });

  factory LastSection.fromJson(Map<String, dynamic> json) {
    return LastSection(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String? ?? '',
      orderNumber: (json['orderNumber'] as num).toInt(),
    );
  }
}

// Model untuk setiap bab dari API
class QuickAccessChapter {
  final int id;
  final String title;
  final String? description;
  final int orderNumber;
  final int totalSections;

  const QuickAccessChapter({
    required this.id,
    required this.title,
    required this.orderNumber,
    required this.totalSections,
    this.description,
  });

  factory QuickAccessChapter.fromJson(Map<String, dynamic> json) {
    return QuickAccessChapter(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      orderNumber: (json['orderNumber'] as num).toInt(),
      totalSections: (json['totalSections'] as num?)?.toInt() ?? 0,
    );
  }
}

class DashboardData {
  final List<QuickAccessChapter> quickAccess;
  final DashboardProgress progress;

  const DashboardData({
    required this.quickAccess,
    required this.progress,
  });
}

class ProgressService {
  static const _baseUrl = 'https://faridpens.my.id/portofolio/guruai/api';

  // Mengambil data dashboard (progress + daftar bab) dari API
  static Future<DashboardData> fetchDashboard() async {
    final uri = Uri.parse(
        '$_baseUrl/widget/dashboard?deviceId=$kDeviceId');
    final response =
        await http.get(uri).timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final data =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

      final chapters = (data['quickAccess'] as List<dynamic>? ?? [])
          .map((e) => QuickAccessChapter.fromJson(e as Map<String, dynamic>))
          .toList();

      final progress = DashboardProgress.fromJson(data);

      return DashboardData(quickAccess: chapters, progress: progress);
    } else {
      throw Exception('Gagal memuat dashboard (${response.statusCode})');
    }
  }

  // Mengirim laporan ketika user membuka sebuah bab/section
  static Future<void> reportProgress({
    required int lastChapterId,
    int? lastSectionId,
  }) async {
    final uri = Uri.parse('$_baseUrl/widget/progress');
    await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'deviceId': kDeviceId,
            'lastChapterId': lastChapterId,
            if (lastSectionId != null) 'lastSectionId': lastSectionId,
          }),
        )
        .timeout(const Duration(seconds: 10));
    // Error diabaikan agar tidak mengganggu UX
  }
}
