import 'dart:math';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../widgets/app/main_app_bar.dart';
import '../utils/file_download/file_downloader.dart';

// ─── Constants ─────────────────────────────────────────────────────────────────

const _kBaseUrl = 'https://faridpens.my.id/portofolio/guruai/api';

// ─── Data Models ───────────────────────────────────────────────────────────────

/// Tipe pesan dalam chat
enum _MsgType {
  userText,   // pesan teks biasa dari user
  botText,    // pesan teks biasa dari AI
  botOptions, // AI menawarkan pilihan chips (opsi kategori/subbab)
  botChapters,// AI menawarkan pilihan bab
  botCount,   // AI menawarkan pilihan jumlah soal
  botFiles,   // AI menampilkan file hasil generate
  loading,    // typing indicator
}

class ChatMessage {
  final _MsgType type;
  final String text;

  // Untuk botOptions / botChapters / botCount
  final List<String>? optionLabels;
  final void Function(int index)? onOptionTap;

  // Untuk botFiles
  final List<_FileInfo>? files;

  const ChatMessage._({
    required this.type,
    this.text = '',
    this.optionLabels,
    this.onOptionTap,
    this.files,
  });

  factory ChatMessage.user(String text) =>
      ChatMessage._(type: _MsgType.userText, text: text);

  factory ChatMessage.bot(String text) =>
      ChatMessage._(type: _MsgType.botText, text: text);

  factory ChatMessage.options({
    required String text,
    required List<String> options,
    required void Function(int) onTap,
  }) =>
      ChatMessage._(
        type: _MsgType.botOptions,
        text: text,
        optionLabels: options,
        onOptionTap: onTap,
      );

  factory ChatMessage.chapters({
    required String text,
    required List<String> chapters,
    required void Function(int) onTap,
  }) =>
      ChatMessage._(
        type: _MsgType.botChapters,
        text: text,
        optionLabels: chapters,
        onOptionTap: onTap,
      );

  factory ChatMessage.count({
    required String text,
    required List<String> counts,
    required void Function(int) onTap,
  }) =>
      ChatMessage._(
        type: _MsgType.botCount,
        text: text,
        optionLabels: counts,
        onOptionTap: onTap,
      );

  factory ChatMessage.files({
    required String text,
    required List<_FileInfo> files,
  }) =>
      ChatMessage._(type: _MsgType.botFiles, text: text, files: files);

  factory ChatMessage.loading() =>
      const ChatMessage._(type: _MsgType.loading);
}

class _FileInfo {
  final String name;
  final String content; // plain-text content dari server
  final String ext;

  const _FileInfo({required this.name, required this.content, required this.ext});
}

class _ChapterData {
  final int id;
  final String title;
  final List<_SectionData> sections;

  const _ChapterData({required this.id, required this.title, required this.sections});
}

class _SectionData {
  final int id;
  final String title;

  const _SectionData({required this.id, required this.title});
}

// ─── Prompt Catalogue ──────────────────────────────────────────────────────────

class _PromptCategory {
  final String emoji;
  final String title;
  final List<String> options; // sub-pilihan

  const _PromptCategory({
    required this.emoji,
    required this.title,
    required this.options,
  });
}

const _kCategories = [
  _PromptCategory(
    emoji: '💡',
    title: 'Jelaskan Suatu Konsep',
    options: ['Berpikir Komputasional', 'Dekomposisi', 'Pengenalan Pola', 'Abstraksi', 'Algoritma', 'Tulis Sendiri'],
  ),
  _PromptCategory(
    emoji: '📚',
    title: 'Buat Modul Ajar',
    options: ['2 JP (80 Menit)', '4 JP (160 Menit)', '6 JP (240 Menit)', 'Tulis Sendiri'],
  ),
  _PromptCategory(
    emoji: '📝',
    title: 'Buat Asesmen Pembelajaran',
    options: ['Rubrik Penilaian', 'Checklist Observasi', 'Pilihan Ganda', 'Essay / Uraian', 'Tulis Sendiri'],
  ),
  _PromptCategory(
    emoji: '💬',
    title: 'Buat Apersepsi',
    options: ['Ice Breaker / Permainan', 'Pertanyaan Pemantik', 'Analogi Nyata', 'Tulis Sendiri'],
  ),
];

const _kChapters = [
  'Bab 1 – Berpikir Komputasional',
  'Bab 2 – Literasi Digital untuk Kreasi Konten',
  'Bab 3 – Literasi dan Etika Kecerdasan Artifisial',
  'Bab 4 – Mengembangkan Sistem Kecerdasan Artifisial',
];

const _kQuestionCounts = ['5 Soal', '10 Soal', '15 Soal', '20 Soal'];

// ─── Main Page ─────────────────────────────────────────────────────────────────

class AiAssistantPage extends StatefulWidget {
  const AiAssistantPage({super.key});

  @override
  State<AiAssistantPage> createState() => _AiAssistantPageState();
}

class _AiAssistantPageState extends State<AiAssistantPage> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  // Multi-step flow state
  _PromptCategory? _pendingCategory;
  String? _pendingOption; // sub-opsi yang dipilih
  _ChapterData? _pendingChapter;
  final List<_ChapterData> _chapters = [];
  bool _isFetchingChapters = false;

  @override
  void initState() {
    super.initState();
    _fetchChapters();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _addMsg(ChatMessage msg) {
    setState(() => _messages.add(msg));
    _scrollToBottom();
  }

  Future<void> _fetchChapters() async {
    setState(() => _isFetchingChapters = true);
    try {
      final response = await http
          .get(Uri.parse('$_kBaseUrl/chapters'))
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        if (data is List) {
          final chapters = data.map<_ChapterData>((item) {
            final sections = <_SectionData>[];
            if (item['Sections'] is List) {
              for (final section in item['Sections'] as List) {
                final title = section['Title']?.toString() ?? section['title']?.toString() ?? '';
                if (title.isNotEmpty) {
                  sections.add(_SectionData(
                    id: (section['Id'] as num?)?.toInt() ?? -1,
                    title: title,
                  ));
                }
              }
            }
            return _ChapterData(
              id: (item['Id'] as num?)?.toInt() ?? -1,
              title: item['Title']?.toString() ?? item['title']?.toString() ?? 'Bab tidak dikenal',
              sections: sections,
            );
          }).where((chapter) => chapter.title.isNotEmpty).toList();

          if (chapters.isNotEmpty) {
            setState(() {
              _chapters.clear();
              _chapters.addAll(chapters);
            });
          }
        }
      }
    } catch (_) {
      // fallback tetap tersedia melalui _kChapters
    } finally {
      setState(() => _isFetchingChapters = false);
    }
  }

  List<_ChapterData> get _availableChapters {
    if (_chapters.isNotEmpty) return _chapters;
    return _kChapters
        .asMap()
        .entries
        .map((entry) => _ChapterData(
              id: entry.key,
              title: entry.value,
              sections: const [],
            ))
        .toList();
  }

  List<String> _chapterLabels(List<_SectionData> sections) {
    return sections.isNotEmpty
        ? sections.map((section) => section.title).toList()
        : ['Subbab tidak tersedia'];
  }

  // ── Step 1: User memilih kategori ─────────────────────────────────────────
  void _onCategoryTap(_PromptCategory category) {
    _addMsg(ChatMessage.user(category.title));
    _pendingCategory = category;
    _pendingOption = null;
    // AI menawarkan opsi
    _addMsg(ChatMessage.options(
      text: 'Baik, apa yang ingin Anda buat?',
      options: category.options,
      onTap: _onOptionTap,
    ));
  }

  // ── Step 2: User memilih sub-opsi ─────────────────────────────────────────
  void _onOptionTap(int index) {
    if (_pendingCategory == null) return;
    final option = _pendingCategory!.options[index];

    if (option == 'Tulis Sendiri') {
      _addMsg(ChatMessage.user('Tulis Sendiri'));
      _addMsg(ChatMessage.bot('Silakan tulis pertanyaan Anda di kolom chat di bawah.'));
      _pendingCategory = null;
      return;
    }

    _addMsg(ChatMessage.user(option));
    _pendingOption = option;

    // Untuk "Pilihan Ganda" pada asesmen → tanya jumlah soal dulu
    if (_pendingCategory!.title == 'Buat Asesmen Pembelajaran' &&
        option == 'Pilihan Ganda') {
      _addMsg(ChatMessage.count(
        text: 'Berapa jumlah soal yang ingin dibuat?',
        counts: _kQuestionCounts,
        onTap: _onCountTap,
      ));
      return;
    }

    // Lainnya → langsung tanya bab dari database
    _addMsg(ChatMessage.chapters(
      text: _isFetchingChapters
          ? 'Sedang memuat daftar bab dari database...'
          : 'Pilihan bagus! Pilih Bab dari buku yang tersedia:',
      chapters: _availableChapters.map((c) => c.title).toList(),
      onTap: _onChapterTap,
    ));
  }

  // ── Step 3 (opsional): User memilih jumlah soal ───────────────────────────
  void _onCountTap(int index) {
    final count = _kQuestionCounts[index];
    _addMsg(ChatMessage.user(count));
    _pendingOption = '$_pendingOption – $count';

    _addMsg(ChatMessage.chapters(
      text: _isFetchingChapters
          ? 'Sedang memuat daftar bab dari database...'
          : 'Oke! Sekarang pilih Bab pembelajaran:',
      chapters: _availableChapters.map((c) => c.title).toList(),
      onTap: _onChapterTap,
    ));
  }

  // ── Step 4: User memilih bab → pilih subbab jika tersedia ────────────────
  void _onChapterTap(int index) {
    if (_pendingCategory == null || _pendingOption == null) return;
    final chapter = _availableChapters[index];
    _pendingChapter = chapter;
    _addMsg(ChatMessage.user(chapter.title));

    if (chapter.sections.isEmpty) {
      final composed = _composePrompt(
        category: _pendingCategory!.title,
        option: _pendingOption!,
        chapter: chapter.title,
        section: null,
      );

      _pendingCategory = null;
      _pendingOption = null;
      _pendingChapter = null;

      _sendToRag(composed);
      return;
    }

    _addMsg(ChatMessage.chapters(
      text: 'Bab dipilih. Sekarang pilih Subbab dari ${chapter.title}:',
      chapters: chapter.sections.map((s) => s.title).toList(),
      onTap: _onSectionTap,
    ));
  }

  void _onSectionTap(int index) {
    if (_pendingCategory == null || _pendingOption == null || _pendingChapter == null) return;
    final section = _pendingChapter!.sections[index];
    _addMsg(ChatMessage.user(section.title));

    final composed = _composePrompt(
      category: _pendingCategory!.title,
      option: _pendingOption!,
      chapter: _pendingChapter!.title,
      section: section.title,
    );

    _pendingCategory = null;
    _pendingOption = null;
    _pendingChapter = null;

    _sendToRag(composed);
  }

  String _composePrompt({
    required String category,
    required String option,
    required String chapter,
    String? section,
  }) {
    final sectionHint = section != null ? ' pada subbab "$section"' : '';
    switch (category) {
      case 'Jelaskan Suatu Konsep':
        return 'Jelaskan konsep "$option" dari $chapter$sectionHint untuk siswa kelas 7. '
            'Sertakan definisi, contoh nyata, dan pertanyaan refleksi singkat.';
      case 'Buat Modul Ajar':
        return '''
Tolong buatkan Modul Ajar lengkap untuk materi "$option" di $chapter${section != null ? ' - $section' : ''}.
Penting: Format WAJIB dan PERSIS mengikuti struktur Kurikulum Nasional Koding dan Kecerdasan Artifisial Kelas VII di bawah ini. Jangan tambahkan bab di luar format berikut.

MODUL AJAR KURIKULUM NASIONAL
KODING DAN KECERDASAN ARTIFICIAL
FASE D KELAS VII

INFORMASI UMUM
A. IDENTITAS MODUL
Penyusun: [Nama Guru]
Instansi: [Nama Sekolah]
Tahun Penyusunan: 2024
Jenjang Sekolah: SMP
Mata Pelajaran: KKA
Fase / Kelas: D / VII
Bab: $chapter
${section != null ? 'Subbab: $section\n' : ''}Elemen: $option
Alokasi Waktu: $option

B. KOMPETENSI AWAL
(Isi dengan prasyarat yang harus dikuasai)

C. PROFIL PELAJAR PANCASILA
(Isi dengan nilai-nilai yang relevan seperti Mandiri, Bernalar Kritis, dll)

D. SARANA DAN PRASARANA
(Isi dengan fasilitas fisik/digital yang dibutuhkan)

E. TARGET PESERTA DIDIK
(Isi penjelasan bahwa ini untuk peserta didik reguler dan pencapaian tinggi)

F. JUMLAH SISWA
Maksimal 34 siswa

KOMPONEN INTI
A. TUJUAN KEGIATAN PEMBELAJARAN
(Jelaskan tujuan spesifik pembelajaran pada bab ini)

B. PEMAHAMAN BERMAKNA
(Jelaskan manfaat mempelajari materi ini di dunia nyata)

C. PERTANYAAN PEMANTIK
(Berikan pertanyaan yang merangsang siswa untuk berpikir sebelum kelas dimulai)
''';
      case 'Buat Asesmen Pembelajaran':
        return 'Buat $option untuk materi $chapter$sectionHint. '
            'Sertakan instrumen penilaian yang siap digunakan guru.';
      case 'Buat Apersepsi':
        return 'Buat ${option.toLowerCase()} untuk membuka pelajaran $chapter$sectionHint. '
            'Sertakan pertanyaan pemantik dan kaitan ke tujuan pembelajaran.';
      default:
        return '$category: $option – $chapter$sectionHint';
    }
  }

  // ── Send plain text question ──────────────────────────────────────────────
  Future<void> _sendManualMessage(String text) async {
    if (text.trim().isEmpty || _isLoading) return;
    _inputController.clear();
    _addMsg(ChatMessage.user(text.trim()));
    _sendToRag(text.trim());
  }

  // ── Kirim ke backend RAG ──────────────────────────────────────────────────
  Future<void> _sendToRag(String prompt) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    _addMsg(ChatMessage.loading());
    _scrollToBottom();

    try {
      final response = await http
          .post(
            Uri.parse('$_kBaseUrl/rag/ask'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'question': prompt}),
          )
          .timeout(const Duration(seconds: 60));

      // Hapus loading bubble
      setState(() {
        _isLoading = false;
        _messages.removeWhere((m) => m.type == _MsgType.loading);
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final answer =
            (data['answer'] as String?) ?? (data['Answer'] as String?) ?? 'Tidak ada jawaban.';

        _addMsg(ChatMessage.bot(answer));

        // Cek apakah ada file dari backend
        if (data['files'] != null && data['files'] is List) {
          final files = <_FileInfo>[];
          for (final f in data['files'] as List) {
            files.add(_FileInfo(
              name: f['name']?.toString() ?? 'dokumen',
              content: f['content']?.toString() ?? '',
              ext: f['ext']?.toString() ?? 'txt',
            ));
          }
          if (files.isNotEmpty) {
            _addMsg(ChatMessage.files(
              text: 'Dokumen berhasil disusun. Silakan tinjau dan unduh berkas di bawah ini:',
              files: files,
            ));
          }
        } else if (prompt.toLowerCase().contains('modul ajar') ||
            prompt.toLowerCase().contains('asesmen') ||
            prompt.toLowerCase().contains('rubrik')) {
          // Jika backend belum kembalikan file, buat file teks dari jawaban
          _addMsg(ChatMessage.files(
            text: 'Dokumen berhasil disusun. Silakan tinjau dan unduh berkas di bawah ini:',
            files: [
              _FileInfo(
                name: 'GuruAI_Dokumen',
                content: answer,
                ext: 'txt',
              ),
            ],
          ));
        }
      } else {
        _addMsg(ChatMessage.bot(
          'Maaf, terjadi kesalahan (${response.statusCode}). Silakan coba lagi.',
        ));
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _messages.removeWhere((m) => m.type == _MsgType.loading);
      });
      _addMsg(ChatMessage.bot(
        'Gagal terhubung ke server. Pastikan koneksi internet Anda aktif.',
      ));
    }

    _scrollToBottom();
  }

  bool get _showWelcome => _messages.isEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      appBar: const MainAppBar(title: 'Asisten AI'),
      body: Column(
        children: [
          Expanded(
            child: _showWelcome
                ? _WelcomeView(onCategoryTap: _onCategoryTap, theme: theme)
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      return _buildMessage(msg, theme);
                    },
                  ),
          ),

          // Quick suggestion bar saat sudah ada chat
          if (!_showWelcome)
            _QuickSuggestionBar(
              categories: _kCategories,
              onCategoryTap: _onCategoryTap,
            ),

          _ChatInputBar(
            controller: _inputController,
            onSend: () => _sendManualMessage(_inputController.text),
            isLoading: _isLoading,
            theme: theme,
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(ChatMessage msg, ThemeData theme) {
    switch (msg.type) {
      case _MsgType.userText:
        return _UserBubble(text: msg.text, theme: theme);
      case _MsgType.botText:
        return _BotTextBubble(text: msg.text, theme: theme);
      case _MsgType.botOptions:
      case _MsgType.botChapters:
      case _MsgType.botCount:
        return _BotOptionsBubble(msg: msg, theme: theme);
      case _MsgType.botFiles:
        return _BotFilesBubble(msg: msg, theme: theme);
      case _MsgType.loading:
        return const _TypingIndicator();
    }
  }
}

// ─── Welcome View ──────────────────────────────────────────────────────────────

class _WelcomeView extends StatelessWidget {
  final void Function(_PromptCategory) onCategoryTap;
  final ThemeData theme;
  const _WelcomeView({required this.onCategoryTap, required this.theme});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE8EAF2)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0E3388).withOpacity(0.06),
                  blurRadius: 24,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0E3388), Color(0xFF3A5CC5)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0E3388).withOpacity(0.28),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.smart_toy_outlined,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Halo, Bapak/Ibu Guru! 👋',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: const Color(0xFF0E3388),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Saya akan membantu menyiapkan materi mengajar Anda.\nPilih salah satu topik di bawah untuk memulai:',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF434655),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              const Text('✨ ', style: TextStyle(fontSize: 15)),
              Text(
                'Mulai dengan Topik',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: const Color(0xFF191C1E),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ..._kCategories.map(
            (cat) => _CategoryButton(
              emoji: cat.emoji,
              title: cat.title,
              onTap: () => onCategoryTap(cat),
              theme: theme,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Category Button (Welcome) ─────────────────────────────────────────────────

class _CategoryButton extends StatelessWidget {
  final String emoji;
  final String title;
  final VoidCallback onTap;
  final ThemeData theme;

  const _CategoryButton({
    required this.emoji,
    required this.title,
    required this.onTap,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE8EAF2)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0E3388).withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF191C1E),
                ),
              ),
            ),
            Icon(Icons.chevron_right, size: 18, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}

// ─── User Bubble ───────────────────────────────────────────────────────────────

class _UserBubble extends StatelessWidget {
  final String text;
  final ThemeData theme;
  const _UserBubble({required this.text, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12, left: 60),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0E3388), Color(0xFF3A5CC5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
            bottomLeft: Radius.circular(18),
            bottomRight: Radius.circular(4),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0E3388).withOpacity(0.22),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.5),
        ),
      ),
    );
  }
}

// ─── Bot Text Bubble ───────────────────────────────────────────────────────────

class _BotTextBubble extends StatelessWidget {
  final String text;
  final ThemeData theme;
  const _BotTextBubble({required this.text, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _BotAvatar(),
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 12, right: 48),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
              border: Border.all(color: const Color(0xFFE8EAF2)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF191C1E),
                fontSize: 14,
                height: 1.65,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Bot Options Bubble (chips yang bisa diklik) ──────────────────────────────

class _BotOptionsBubble extends StatefulWidget {
  final ChatMessage msg;
  final ThemeData theme;
  const _BotOptionsBubble({required this.msg, required this.theme});

  @override
  State<_BotOptionsBubble> createState() => _BotOptionsBubbleState();
}

class _BotOptionsBubbleState extends State<_BotOptionsBubble> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final msg = widget.msg;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _BotAvatar(),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Teks pertanyaan dari AI
              Container(
                margin: const EdgeInsets.only(bottom: 10, right: 48),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(18),
                    bottomLeft: Radius.circular(18),
                    bottomRight: Radius.circular(18),
                  ),
                  border: Border.all(color: const Color(0xFFE8EAF2)),
                ),
                child: Text(
                  msg.text,
                  style: widget.theme.textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF191C1E),
                    fontSize: 14,
                    height: 1.55,
                  ),
                ),
              ),
              // Pilihan
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(msg.optionLabels!.length, (i) {
                  final isSelected = _selectedIndex == i;
                  return GestureDetector(
                    onTap: _selectedIndex != null
                        ? null // sudah dipilih, tidak bisa diklik lagi
                        : () {
                            setState(() => _selectedIndex = i);
                            msg.onOptionTap?.call(i);
                          },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF0E3388)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF0E3388)
                              : const Color(0xFFD0D5EA),
                          width: isSelected ? 1.5 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: const Color(0xFF0E3388).withOpacity(0.18),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                )
                              ]
                            : [],
                      ),
                      child: Text(
                        msg.optionLabels![i],
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : const Color(0xFF0E3388),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Bot Files Bubble ──────────────────────────────────────────────────────────

class _BotFilesBubble extends StatelessWidget {
  final ChatMessage msg;
  final ThemeData theme;
  const _BotFilesBubble({required this.msg, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _BotAvatar(),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 10, right: 24),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(18),
                    bottomLeft: Radius.circular(18),
                    bottomRight: Radius.circular(18),
                  ),
                  border: Border.all(color: const Color(0xFFE8EAF2)),
                ),
                child: Text(
                  msg.text,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF191C1E),
                    fontSize: 14,
                    height: 1.55,
                  ),
                ),
              ),
              ...msg.files!.map((f) => _FileCard(file: f)),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── File Card ─────────────────────────────────────────────────────────────────

class _FileCard extends StatefulWidget {
  final _FileInfo file;
  const _FileCard({required this.file});

  @override
  State<_FileCard> createState() => _FileCardState();
}

class _FileCardState extends State<_FileCard> {
  bool _isDownloading = false;
  bool _isDownloaded = false;

  Future<void> _saveBytesAs(String fileName, List<int> bytes, String mimeType) async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);

    try {
      await downloadFile(fileName, bytes, mimeType: mimeType);
      setState(() {
        _isDownloading = false;
        _isDownloaded = true;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('File tersimpan: $fileName'),
            backgroundColor: const Color(0xFF0E3388),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      setState(() => _isDownloading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan file: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _downloadPdf() async {
    if (widget.file.content.isEmpty) return;
    final bytes = await _buildPdfBytes(widget.file.name, widget.file.content);
    final safeName = widget.file.name.replaceAll(' ', '_');
    await _saveBytesAs('$safeName.pdf', bytes, 'application/pdf');
  }

  Future<void> _downloadDoc() async {
    if (widget.file.content.isEmpty) return;
    final htmlContent = _buildDocHtml(widget.file.name, widget.file.content);
    final bytes = utf8.encode(htmlContent);
    final safeName = widget.file.name.replaceAll(' ', '_');
    await _saveBytesAs('$safeName.doc', bytes, 'application/msword');
  }

  Future<List<int>> _buildPdfBytes(String title, String content) async {
    final doc = pw.Document();
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: pw.EdgeInsets.all(28),
      build: (context) => [
        pw.Text(title, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 14),
        pw.Text(content, style: pw.TextStyle(fontSize: 12, height: 1.4)),
      ],
    ));
    return doc.save();
  }

  String _buildDocHtml(String title, String content) {
    final escaped = const HtmlEscape().convert(content);
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8" />
  <title>$title</title>
  <style>
    body { font-family: Calibri, Arial, sans-serif; line-height: 1.6; color: #1c1c1c; margin: 24px; }
    h1 { font-size: 22px; color: #0e3388; }
    pre { white-space: pre-wrap; word-wrap: break-word; font-size: 13px; }
  </style>
</head>
<body>
  <h1>$title</h1>
  <pre>$escaped</pre>
</body>
</html>
''';
  }

  void _previewFile() {
    if (widget.file.content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Konten dokumen tidak tersedia untuk di-preview.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DocumentPreviewSheet(
        title: widget.file.name,
        content: widget.file.content,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDocx = widget.file.ext == 'docx';
    final iconColor = isDocx ? const Color(0xFF1976D2) : const Color(0xFF388E3C);
    final iconData = isDocx ? Icons.description_outlined : Icons.text_snippet_outlined;

    return Container(
      margin: const EdgeInsets.only(bottom: 10, right: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8EAF2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: iconColor, width: 4)),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: iconColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(iconData, color: iconColor, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.file.name}.${widget.file.ext}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: iconColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _isDownloaded ? '✅ Dokumen siap diunduh ulang' : 'Dokumen siap diunduh',
                          style: TextStyle(
                            fontSize: 11,
                            color: _isDownloaded ? Colors.green.shade600 : Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _previewFile,
                      icon: const Icon(Icons.remove_red_eye_outlined, size: 14),
                      label: const Text('Preview', style: TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF0E3388),
                        side: const BorderSide(color: Color(0xFFD0D5EA)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      children: [
                        ElevatedButton.icon(
                          onPressed: _isDownloading ? null : _downloadPdf,
                          icon: _isDownloading
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.picture_as_pdf_outlined, size: 14),
                          label: const Text('Download PDF', style: TextStyle(fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0E3388),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: _isDownloading ? null : _downloadDoc,
                          icon: _isDownloading
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.description_outlined, size: 14),
                          label: const Text('Download Word', style: TextStyle(fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1976D2),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Document Preview Sheet ────────────────────────────────────────────────────

class _DocumentPreviewSheet extends StatelessWidget {
  final String title;
  final String content;
  const _DocumentPreviewSheet({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollController) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0E3388),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 20),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Content
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(20),
                child: SelectableText(
                  content,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.7,
                    color: Color(0xFF191C1E),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Bot Avatar ────────────────────────────────────────────────────────────────

class _BotAvatar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      margin: const EdgeInsets.only(right: 10, bottom: 12),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0E3388), Color(0xFF3A5CC5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.smart_toy_outlined, color: Colors.white, size: 18),
    );
  }
}

// ─── Quick Suggestion Bar ──────────────────────────────────────────────────────

class _QuickSuggestionBar extends StatelessWidget {
  final List<_PromptCategory> categories;
  final void Function(_PromptCategory) onCategoryTap;
  const _QuickSuggestionBar({required this.categories, required this.onCategoryTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Row(
              children: [
                const Text('✨ ', style: TextStyle(fontSize: 12)),
                Text(
                  'Topik Baru',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade500,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              children: categories.map((cat) {
                return GestureDetector(
                  onTap: () => onCategoryTap(cat),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F4FF),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFD0D5EA)),
                    ),
                    child: Text(
                      '${cat.emoji}  ${cat.title}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0E3388),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Typing Indicator ──────────────────────────────────────────────────────────

class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _BotAvatar(),
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE8EAF2)),
          ),
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(3, (i) {
                  final delay = i / 3;
                  final value = sin(
                    (_ctrl.value - delay).clamp(0.0, 1.0) * 2 * pi,
                  ).abs();
                  return Container(
                    margin: EdgeInsets.only(right: i < 2 ? 5 : 0),
                    width: 8,
                    height: 8 + value * 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E3388).withOpacity(0.4 + value * 0.6),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─── Chat Input Bar ────────────────────────────────────────────────────────────

class _ChatInputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final bool isLoading;
  final ThemeData theme;

  const _ChatInputBar({
    required this.controller,
    required this.onSend,
    required this.isLoading,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 120),
                child: TextField(
                  controller: controller,
                  maxLines: null,
                  textInputAction: TextInputAction.newline,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    color: const Color(0xFF191C1E),
                  ),
                  decoration: InputDecoration(
                    hintText: 'Tanya sesuatu...',
                    hintStyle: TextStyle(fontSize: 14, color: Colors.grey.shade400),
                    filled: true,
                    fillColor: const Color(0xFFF9F9F9),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFE0E3F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFE0E3F0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFF0E3388), width: 1.5),
                    ),
                  ),
                  onSubmitted: (_) => onSend(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: isLoading ? null : onSend,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: isLoading ? Colors.grey.shade300 : const Color(0xFF0E3388),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: isLoading
                      ? []
                      : [
                          BoxShadow(
                            color: const Color(0xFF0E3388).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          )
                        ],
                ),
                child: Icon(
                  isLoading ? Icons.hourglass_top_rounded : Icons.send_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
