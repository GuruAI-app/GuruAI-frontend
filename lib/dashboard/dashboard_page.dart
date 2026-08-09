import 'package:flutter/material.dart';

import '../main.dart';
import '../widgets/app/main_app_bar.dart';
import '../widgets/navigation/main_bottom_nav.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _currentIndex = 0;
  String? _selectedChapter;

  static const _chapters = [
    ('Bab 1', 'Berpikir Komputasional', 'assets/images/ic_home.svg'),
    ('Bab 3', 'Logika Pemrograman', 'assets/images/ic_meeting.svg'),
    ('Bab 2', 'Literasi Digital', 'assets/images/ic_meeting.svg'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<GuruAiColors>()!;

    return Scaffold(
      appBar: const MainAppBar(title: 'GuruAI'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGreeting(theme),
              const SizedBox(height: 28),
              _buildCurrentChapter(theme, colors),
              const SizedBox(height: 28),
              _buildGenerateSection(theme),
              const SizedBox(height: 28),
              _buildChapterOptions(theme),
              const SizedBox(height: 28),
              _buildRecentConversations(theme),
            ],
          ),
        ),
      ),
      bottomNavigationBar: MainBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => _onNavTap(context, index),
      ),
    );
  }

  void _onNavTap(BuildContext context, int index) {
    if (index == _currentIndex) return;
    switch (index) {
      case 1:
        Navigator.pushReplacementNamed(context, '/curriculum');
        break;
      // TODO: Add '/asisten-ai' route when Asisten AI page is created
    }
  }

  // ---------------------------------------------------------------
  // Greeting
  // ---------------------------------------------------------------

  Widget _buildGreeting(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Selamat Pagi 👋 ',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            color: const Color(0xFF191C1E),
            fontSize: 18,
            fontWeight: FontWeight.w600,
            height: 1.33,
          ),
        ),
        const SizedBox(height: 4),
        Opacity(
          opacity: 0.80,
          child: Text(
            'Siap untuk menyiapkan materi hari ini?',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: const Color(0xFF434655),
              fontSize: 16,
              fontWeight: FontWeight.w400,
              height: 1.63,
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------
  // Current chapter card
  // ---------------------------------------------------------------

  Widget _buildCurrentChapter(ThemeData theme, GuruAiColors colors) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          side: const BorderSide(
            width: 1,
            color: Color(0x4CC3C6D7),
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        shadows: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 24,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row: badge + title + icon button
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: ShapeDecoration(
                        color: const Color(0x190E3388),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9999),
                        ),
                      ),
                      child: Text(
                        'Bab 2',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: const Color(0xFF0E3388),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.60,
                        ),
                      ),
                    ),
                    const SizedBox(height: 11),
                    // Title
                    Text(
                      'Literasi Digital',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: const Color(0xFF191C1E),
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Subtitle
                    Text(
                      'Mengembangkan Ide dan Cerita',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF434655),
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        height: 1.43,
                      ),
                    ),
                  ],
                ),
              ),
              // Icon button
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Membuka detail bab...')),
                    );
                  },
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: ShapeDecoration(
                      color: const Color(0x0C0E3388),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Quick actions section
          _buildQuickActions(theme),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------
  // Quick actions (Aksi Cepat)
  // ---------------------------------------------------------------

  Widget _buildQuickActions(ThemeData theme) {
    final actions = [
      ('Apersepsi', Icons.lightbulb_outline),
      ('Aktivitas', Icons.task_alt_outlined),
      ('Rubrik Penilaian', Icons.description_outlined),
      ('Refleksi', Icons.psychology_outlined),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Progress section
        _buildProgress(theme),
        const SizedBox(height: 24),
        // AKSI CEPAT label
        Text(
          'AKSI CEPAT',
          style: theme.textTheme.labelSmall?.copyWith(
            color: const Color(0x99434655),
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.20,
          ),
        ),
        const SizedBox(height: 16),
        // Action cards in 2x2 grid
        for (var row = 0; row < 2; row++)
          Padding(
            padding: EdgeInsets.only(bottom: row < 1 ? 8 : 0),
            child: Row(
              children: [
                for (var col = 0; col < 2; col++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: col < 1 ? 8 : 0),
                      child: _buildActionCard(
                        theme,
                        label: actions[row * 2 + col].$1,
                        icon: actions[row * 2 + col].$2,
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildActionCard(
    ThemeData theme, {
    required String label,
    required IconData icon,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Membuka $label...')),
          );
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: ShapeDecoration(
            color: const Color(0xFFF2F4F6),
            shape: RoundedRectangleBorder(
              side: const BorderSide(
                width: 1,
                color: Color(0x66C3C6D7),
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            shadows: const [
              BoxShadow(
                color: Color(0x0C000000),
                blurRadius: 2,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(icon, size: 24, color: const Color(0xFF434655)),
              const SizedBox(height: 10),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: const Color(0xFF191C1E),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.60,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------
  // Progress bar
  // ---------------------------------------------------------------

  Widget _buildProgress(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                '65% Progres',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: const Color(0xFF0E3388),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.60,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Opacity(
                opacity: 0.70,
                child: Text(
                  'Storyboarding',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: const Color(0xFF434655),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.60,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Progress bar
        Container(
          width: double.infinity,
          height: 10,
          decoration: ShapeDecoration(
            color: const Color(0xFFECEEF0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9999),
            ),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: 0.65,
            child: Container(
              decoration: ShapeDecoration(
                color: const Color(0xFF0E3388),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9999),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------
  // Generate module section
  // ---------------------------------------------------------------

  Widget _buildGenerateSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Apa yang akan Anda ajarkan hari ini?',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            color: const Color(0xFF191C1E),
            fontSize: 18,
            fontWeight: FontWeight.w600,
            height: 1.33,
          ),
        ),
        const SizedBox(height: 16),
        // Dropdown "Pilih Bab"
        _buildDropdown(theme),
        const SizedBox(height: 12),
        // Generate button
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0E3388),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
              shadowColor: const Color(0x0C000000),
            ),
            onPressed: () {
              if (_selectedChapter == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Pilih bab terlebih dahulu.')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Membuat modul ajar untuk $_selectedChapter...')),
                );
              }
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.auto_awesome, size: 20),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Generate Modul Ajar',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      height: 1.50,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(ThemeData theme) {
    return DropdownButtonFormField<String>(
      value: _selectedChapter,
      isExpanded: true,
      icon: Icon(
        Icons.keyboard_arrow_down,
        size: 24,
        color: theme.colorScheme.primary,
      ),
      decoration: InputDecoration(
        hintText: 'Pilih Bab',
        hintStyle: theme.textTheme.bodyLarge?.copyWith(
          color: const Color(0xFF191C1E),
          fontSize: 16,
          fontWeight: FontWeight.w400,
          height: 1.50,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(width: 1, color: Color(0xFFC3C6D7)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(width: 1, color: Color(0xFFC3C6D7)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(width: 1, color: Color(0xFFC3C6D7)),
        ),
      ),
      style: theme.textTheme.bodyLarge?.copyWith(
        color: const Color(0xFF191C1E),
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.50,
      ),
      dropdownColor: Colors.white,
      menuMaxHeight: 300,
      borderRadius: BorderRadius.circular(12),
      items: _chapters.map((c) {
        return DropdownMenuItem<String>(
          value: c.$1,
          child: Text(c.$1, style: theme.textTheme.bodyLarge),
        );
      }).toList(),
      onChanged: (value) {
        setState(() => _selectedChapter = value);
      },
    );
  }

  // ---------------------------------------------------------------
  // Chapter options (horizontal scroll)
  // ---------------------------------------------------------------

  Widget _buildChapterOptions(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Bab Pilihan',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: const Color(0xFF191C1E),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  height: 1.33,
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/curriculum');
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Lihat Semua',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: const Color(0xFF0E3388),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.60,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Horizontal scroll of chapter cards
        SizedBox(
          height: 216,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              children: _chapters.map((c) {
                return Padding(
                  padding: EdgeInsets.only(
                    right: c == _chapters.last ? 0 : 16,
                  ),
                  child: _buildChapterCard(
                    theme,
                    badge: c.$1,
                    title: c.$2,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChapterCard(
    ThemeData theme, {
    required String badge,
    required String title,
  }) {
    return SizedBox(
      width: 170,
      height: 210,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.pushNamed(context, '/curriculum');
          },
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: ShapeDecoration(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                side: const BorderSide(
                  width: 1,
                  color: Color(0x4CC3C6D7),
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              shadows: const [
                BoxShadow(
                  color: Color(0x0C000000),
                  blurRadius: 2,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Placeholder image area
                Container(
                  height: 112,
                  color: const Color(0xFFECEEF0),
                  child: Center(
                    child: Icon(
                      Icons.menu_book_rounded,
                      size: 40,
                      color: theme.colorScheme.primary.withValues(alpha: 0.3),
                    ),
                  ),
                ),
                // Text content
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        badge,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: const Color(0xFF0E3388),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.60,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF191C1E),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          height: 1.50,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------
  // Recent conversations
  // ---------------------------------------------------------------

  Widget _buildRecentConversations(ThemeData theme) {
    final conversations = const [
      ('Jelaskan Berpikir Komputasional', '10 menit yang lalu'),
      ('Analogi dunia nyata untuk server', '2 jam yang lalu'),
      ('Rencana pelajaran Hardware vs Software', 'Kemarin'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Percakapan Terakhir',
          style: theme.textTheme.titleMedium?.copyWith(
            color: const Color(0xFF191C1E),
            fontSize: 18,
            fontWeight: FontWeight.w600,
            height: 1.33,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: ShapeDecoration(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              side: const BorderSide(
                width: 1,
                color: Color(0x33C3C6D7),
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            shadows: const [
              BoxShadow(
                color: Color(0x0C000000),
                blurRadius: 2,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            children: [
              for (var i = 0; i < conversations.length; i++)
                _buildConversationRow(
                  theme,
                  title: conversations[i].$1,
                  time: conversations[i].$2,
                  showDivider: i < conversations.length - 1,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConversationRow(
    ThemeData theme, {
    required String title,
    required String time,
    required bool showDivider,
  }) {
    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Membuka percakapan: $title')),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Icon
                  Container(
                    width: 40,
                    height: 40,
                    decoration: ShapeDecoration(
                      color: const Color(0x0C0E3388),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Icon(
                      Icons.chat_bubble_outline,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Text
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: const Color(0xFF191C1E),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            height: 1.50,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Opacity(
                          opacity: 0.70,
                          child: Text(
                            time,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: const Color(0xFF434655),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.60,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: theme.colorScheme.outline,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (showDivider)
          const Divider(
            height: 1,
            thickness: 1,
            color: Color(0x19C3C6D7),
          ),
      ],
    );
  }
}
