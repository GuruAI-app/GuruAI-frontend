import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../main.dart';
import '../widgets/app/main_app_bar.dart';
import '../widgets/navigation/main_bottom_nav.dart';

/// Detail screen for a single [curriculum] chapter ("Bab"), landing page for
/// teachers after tapping a chapter card in [CurriculumListPage].
class ChapterDashboardPage extends StatefulWidget {
  const ChapterDashboardPage({
    super.key,
    required this.chapterNumber,
    required this.chapterTitle,
  });

  final int chapterNumber;
  final String chapterTitle;

  @override
  State<ChapterDashboardPage> createState() => _ChapterDashboardPageState();
}

class _ChapterDashboardPageState extends State<ChapterDashboardPage> {
  int _currentIndex = 1;

  // TODO: Replace with API data.
  late final _ChapterDashboardData _data = _ChapterDashboardData(
    title: widget.chapterTitle,
    description:
        'Belajari cara mengelola data, memecahkan masalah, serta menyusun instruksi secara sistematis sebagai dasar berpikir komputasional.',
    badges: const [
      _BadgeChipData(
        iconPath: 'assets/images/ic_semester.svg',
        iconWidth: 13.5,
        iconHeight: 15,
        label: 'Semester 1',
      ),
      _BadgeChipData(
        iconPath: 'assets/images/ic_clock_jp.svg',
        iconWidth: 15,
        iconHeight: 15,
        label: '16 JP',
      ),
      _BadgeChipData(
        iconPath: 'assets/images/ic_meeting_dashboard.svg',
        iconWidth: 18,
        iconHeight: 9,
        label: '7 Pertemuan',
      ),
    ],
    aiSummary:
        'Bab ini dirancang dengan pendekatan bertahap. Setiap subbab mempersiapkan '
        'guru untuk tahap berikutnya, sehingga memahami urutan pembelajaran akan '
        'menghasilkan modul ajar yang lebih selaras dengan tujuan pembelajaran.',
    subbabItems: const [
      _SubbabItem(
        iconPath: 'assets/images/ic_data_management.svg',
        iconWidth: 20,
        iconHeight: 19.95,
        title: 'Pengelolaan Data',
        activityCount: 3,
      ),
      _SubbabItem(
        iconPath: 'assets/images/ic_problem_solving.svg',
        iconWidth: 19,
        iconHeight: 20,
        title: 'Pemecahan Masalah',
        activityCount: 2,
      ),
      _SubbabItem(
        iconPath: 'assets/images/ic_dev_testing.svg',
        iconWidth: 20,
        iconHeight: 12,
        title: 'Pengembangan & Pengujian',
        activityCount: 2,
      ),
    ],
    persiapanItems: const [
      _NavListItem(
        iconPath: 'assets/images/ic_pendahuluan.svg',
        iconWidth: 20,
        iconHeight: 21,
        title: 'Pendahuluan',
      ),
      _NavListItem(
        iconPath: 'assets/images/ic_keterkaitan_materi.svg',
        iconWidth: 20,
        iconHeight: 18,
        title: 'Keterkaitan Materi',
      ),
      _NavListItem(
        iconPath: 'assets/images/ic_konsep_keterampilan.svg',
        iconWidth: 19,
        iconHeight: 20,
        title: 'Konsep & Keterampilan Prasyarat',
      ),
      _NavListItem(
        iconPath: 'assets/images/ic_kerangka_pembelajaran.svg',
        iconWidth: 18,
        iconHeight: 18,
        title: 'Kerangka Pembelajaran',
      ),
      _NavListItem(
        iconPath: 'assets/images/ic_apersepsi.svg',
        iconWidth: 15,
        iconHeight: 20,
        title: 'Apersepsi',
      ),
      _NavListItem(
        iconPath: 'assets/images/ic_formatif_awal.svg',
        iconWidth: 20,
        iconHeight: 20,
        title: 'Formatif Awal',
      ),
    ],
    evaluasiItems: const [
      _NavListItem(
        iconPath: 'assets/images/ic_penilaian_sumatif.svg',
        iconWidth: 18,
        iconHeight: 20,
        title: 'Penilaian Sumatif',
      ),
      _NavListItem(
        iconPath: 'assets/images/ic_sumber_belajar.svg',
        iconWidth: 20,
        iconHeight: 20,
        title: 'Sumber Belajar',
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: MainAppBar(
        title: 'Bab ${widget.chapterNumber}',
        titleTextStyle: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        leading: IconButton(
          tooltip: 'Kembali',
          onPressed: () => Navigator.pop(context),
          icon: SvgPicture.asset(
            'assets/images/ic_arrow_back.svg',
            width: 16,
            height: 16,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1280),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderSection(context),
                  const SizedBox(height: 16),
                  _buildAiSummaryCard(context),
                  const SizedBox(height: 8),
                  _buildSubbabSection(context),
                  const SizedBox(height: 16),
                  _buildNavListSection(
                    context,
                    'Persiapan Mengajar',
                    _data.persiapanItems,
                  ),
                  const SizedBox(height: 16),
                  _buildNavListSection(
                    context,
                    'Evaluasi',
                    _data.evaluasiItems,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildStickyCta(context),
          MainBottomNav(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _data.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontSize: 28,
            fontWeight: FontWeight.w600,
            height: 36 / 28,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _data.description,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: 16,
            fontWeight: FontWeight.w400,
            height: 26 / 16,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final badge in _data.badges) _buildBadgeChip(context, badge),
          ],
        ),
      ],
    );
  }

  Widget _buildBadgeChip(BuildContext context, _BadgeChipData badge) {
    final theme = Theme.of(context);
    final colors = theme.extension<GuruAiColors>()!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: colors.chipBackground,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            badge.iconPath,
            width: badge.iconWidth,
            height: badge.iconHeight,
          ),
          const SizedBox(width: 4),
          Text(
            badge.label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiSummaryCard(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.1),
        border: Border.all(color: primary.withValues(alpha: 0.2)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SvgPicture.asset(
                'assets/images/ic_sparkle_ai.svg',
                width: 22,
                height: 22,
              ),
              const SizedBox(width: 8),
              Text(
                'Wawasan AI',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: primary,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _data.aiSummary,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.w400,
              height: 24 / 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubbabSection(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Subbab',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                fontSize: 22,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Text(
              'Geser',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 4),
            SvgPicture.asset(
              'assets/images/ic_chevron_small.svg',
              width: 4.933,
              height: 8,
            ),
          ],
        ),
        SizedBox(
          height: 220,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final item in _data.subbabItems)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, right: 8, bottom: 8),
                    child: SizedBox(
                      width: 280,
                      height: 197,
                      child: _buildSubbabCard(context, item),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubbabCard(BuildContext context, _SubbabItem item) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outline),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFEEEEEE),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SvgPicture.asset(
              item.iconPath,
              width: item.iconWidth,
              height: item.iconHeight,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            item.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontSize: 22,
              fontWeight: FontWeight.w500,
              height: 27.5 / 22,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  'assets/images/ic_activity_badge.svg',
                  width: 13.5,
                  height: 15,
                ),
                const SizedBox(width: 4),
                Text(
                  '${item.activityCount} Aktivitas',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavListSection(
    BuildContext context,
    String title,
    List<_NavListItem> items,
  ) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
            fontSize: 22,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        for (final item in items) ...[
          _NavigationListTile(item: item),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildStickyCta(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: theme.scaffoldBackgroundColor,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: Column(
        children: [
          Text(
            'Susun perangkat ajar secara otomatis berdasarkan Bab '
            '${widget.chapterNumber}.',
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                elevation: 4,
                shadowColor: Colors.black.withValues(alpha: 0.2),
                shape: const StadiumBorder(),
              ),
              child: Text(
                'Generate Modul Ajar',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavigationListTile extends StatelessWidget {
  const _NavigationListTile({required this.item});

  final _NavListItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: theme.colorScheme.outline),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 24,
                child: Center(
                  child: SvgPicture.asset(
                    item.iconPath,
                    width: item.iconWidth,
                    height: item.iconHeight,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SvgPicture.asset(
                'assets/images/ic_chevron_right.svg',
                width: 7.4,
                height: 12,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChapterDashboardData {
  const _ChapterDashboardData({
    required this.title,
    required this.description,
    required this.badges,
    required this.aiSummary,
    required this.subbabItems,
    required this.persiapanItems,
    required this.evaluasiItems,
  });

  final String title;
  final String description;
  final List<_BadgeChipData> badges;
  final String aiSummary;
  final List<_SubbabItem> subbabItems;
  final List<_NavListItem> persiapanItems;
  final List<_NavListItem> evaluasiItems;
}

class _BadgeChipData {
  const _BadgeChipData({
    required this.iconPath,
    required this.iconWidth,
    required this.iconHeight,
    required this.label,
  });

  final String iconPath;
  final double iconWidth;
  final double iconHeight;
  final String label;
}

class _SubbabItem {
  const _SubbabItem({
    required this.iconPath,
    required this.iconWidth,
    required this.iconHeight,
    required this.title,
    required this.activityCount,
  });

  final String iconPath;
  final double iconWidth;
  final double iconHeight;
  final String title;
  final int activityCount;
}

class _NavListItem {
  const _NavListItem({
    required this.iconPath,
    required this.iconWidth,
    required this.iconHeight,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  final String iconPath;
  final double iconWidth;
  final double iconHeight;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
}