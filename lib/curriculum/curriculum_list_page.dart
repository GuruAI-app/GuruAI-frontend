import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../main.dart';
import '../widgets/app/main_app_bar.dart';
import '../widgets/navigation/main_bottom_nav.dart';
import 'chapter_dashboard_page.dart';

class CurriculumListPage extends StatefulWidget {
  const CurriculumListPage({super.key});

  @override
  State<CurriculumListPage> createState() => _CurriculumListPageState();
}

class _CurriculumListPageState extends State<CurriculumListPage> {
  int _currentIndex = 1;

  // TODO: Replace with API data
  final List<_Chapter> _chapters = const [
    _Chapter(
      badge: 'Bab 1',
      title: 'Berpikir Komputasional',
      description:
          'Belajar mengelola data, memecahkan masalah, dan menyusun instruksi...',
      meetingCount: 7,
    ),
    _Chapter(
      badge: 'Bab 2',
      title: 'Literasi Digital untuk Kreasi Konten',
      description:
          'Mempelajari pembuatan konten digital, pengembangan ide, penggunaan...',
      meetingCount: 10,
    ),
    _Chapter(
      badge: 'Bab 3',
      title: 'Literasi dan Etika Kecerdasan Artifisial',
      description:
          'Memahami konsep AI generatif, cara kerjanya, manfaat, risiko, etika...',
      meetingCount: 8,
    ),
    _Chapter(
      badge: 'Bab 4',
      title: 'Mengembangkan Sistem Kecerdasan Artifisial',
      description:
          'Mengenal pengembangan sistem AI sederhana menggunakan Teachable...',
      meetingCount: 8,
      badgeVariant: _BadgeVariant.accent,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(title: 'GuruAI'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 22),
              for (final chapter in _chapters) ...[
                _buildChapterCard(
                  context,
                  chapter,
                  _chapters.indexOf(chapter),
                ),
                const SizedBox(height: 14),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: MainBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      'Pilih bab pembelajaran yang ingin dipelajari atau digunakan untuk menyusun modul ajar.',
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.45,
      ),
    );
  }

  Widget _buildChapterCard(
    BuildContext context,
    _Chapter chapter,
    int index,
  ) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outline),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            offset: const Offset(0, 1),
            blurRadius: 1,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChapterDashboardPage(
                  // TODO: Pass actual chapter data from API.
                  chapterNumber: index + 1,
                  chapterTitle: chapter.title,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 14, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBadge(context, chapter.badge, chapter.badgeVariant),
                      const SizedBox(height: 11),
                      Text(
                        chapter.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        chapter.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          SvgPicture.asset(
                            'assets/images/ic_meeting.svg',
                            width: 16,
                            height: 13.3,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${chapter.meetingCount} Pertemuan',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                SvgPicture.asset(
                  'assets/images/ic_chevron_right.svg',
                  width: 7.4,
                  height: 12,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(
    BuildContext context,
    String label, [
    _BadgeVariant variant = _BadgeVariant.primary,
  ]) {
    final theme = Theme.of(context);
    final colors = theme.extension<GuruAiColors>()!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors.badgeBackground,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: variant == _BadgeVariant.accent
              ? colors.badgeAccentText
              : theme.colorScheme.primary,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _Chapter {
  const _Chapter({
    required this.badge,
    required this.title,
    required this.description,
    required this.meetingCount,
    this.badgeVariant = _BadgeVariant.primary,
  });

  final String badge;
  final String title;
  final String description;
  final int meetingCount;
  final _BadgeVariant badgeVariant;
}

enum _BadgeVariant { primary, accent }
