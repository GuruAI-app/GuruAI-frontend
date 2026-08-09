import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../widgets/app_header.dart';
import '../widgets/bottom_navbar.dart';

// --- Data Models ---
class ChatMessage {
  final String text;
  final bool isUser;
  final bool isLoading;
  final List<WizardOption>? options;
  final bool isDocumentResult;

  const ChatMessage({
    required this.text,
    required this.isUser,
    this.isLoading = false,
    this.options,
    this.isDocumentResult = false,
  });
}

class WizardOption {
  final String label;
  final String? prefix;
  final IconData? suffixIcon;
  final VoidCallback onTap;

  const WizardOption({
    required this.label,
    this.prefix,
    this.suffixIcon,
    required this.onTap,
  });
}

// --- Constants ---
const _kBaseUrl = 'http://faridpens.my.id'; // Localhost for Web/Desktop

const List<Map<String, String>> _kSuggestedQuestions = [
  {'emoji': '💡', 'text': 'Jelaskan Suatu Konsep'},
  {'emoji': '📚', 'text': 'Buat Modul Ajar'},
  {'emoji': '📝', 'text': 'Buat Asesmen Pembelajaran'},
  {'emoji': '💬', 'text': 'Buat Apersepsi'},
];

// --- Main Screen ---
class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String? _activePromptTag;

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
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _addUserMessage(String text) {
    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
    });
    _scrollToBottom();
  }

  // Wizard flow removed as requested; everything is now AI-based.

  // ---- STANDARD CHAT FLOW ----

  Future<void> _sendStandardMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userText = text.trim();
    _inputController.clear();

    _addUserMessage(userText);
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('$_kBaseUrl/rag/ask'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'question': userText}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final answer = data['answer'] as String? ?? 'Tidak ada jawaban.';

        setState(() {
          _isLoading = false;
          _messages.add(ChatMessage(text: answer, isUser: false));

          if (userText.toLowerCase().contains('modul ajar')) {
            _messages.add(
              const ChatMessage(
                text:
                    'Dokumen berhasil disusun. Berikut adalah file Modul Ajar yang siap diunduh:',
                isUser: false,
                isDocumentResult: true,
              ),
            );
          }
        });
      } else {
        setState(() {
          _isLoading = false;
          _messages.add(
            const ChatMessage(
              text: 'Maaf, terjadi kesalahan saat menghubungi server.',
              isUser: false,
            ),
          );
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _messages.add(
          ChatMessage(
            text:
                'Gagal terhubung ke server. Pastikan backend sudah berjalan.\n\nDetail: $e',
            isUser: false,
          ),
        );
      });
    }

    _scrollToBottom();
  }

  void _onSuggestedQuestionTap(String questionText) {
    setState(() {
      _activePromptTag = questionText;
    });
    _sendStandardMessage(questionText);
  }

  bool get _showWelcome => _messages.isEmpty && !_isLoading;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(title: 'GuruAI'),
      bottomNavigationBar: const BottomNavbar(selectedIndex: 2),
      body: Column(
        children: [
          // Active Prompt Tag (appears after user taps a suggestion, except Wizard)
          if (_activePromptTag != null && _messages.isNotEmpty)
            _PromptTagChip(label: _activePromptTag!),

          // Chat / Welcome Area
          Expanded(
            child: _showWelcome
                ? _WelcomeView(onSuggestionTap: _onSuggestedQuestionTap)
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    itemCount: _messages.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (_isLoading && index == _messages.length) {
                        return const _TypingIndicator();
                      }
                      final message = _messages[index];

                      if (message.isDocumentResult) {
                        return _DocumentResultBubble(message: message);
                      }
                      return _ChatBubble(message: message);
                    },
                  ),
          ),

          // Quick Suggestion Chips (only visible when chat is active)
          if (_messages.isNotEmpty && !_isLoading)
            _QuickSuggestionBar(onSuggestionTap: _onSuggestedQuestionTap),

          // Input Area
          _ChatInputBar(
            controller: _inputController,
            onSend: () => _sendStandardMessage(_inputController.text),
            isLoading: _isLoading,
          ),
        ],
      ),
    );
  }
}

// --- Quick Suggestion Bar ---

class _QuickSuggestionBar extends StatelessWidget {
  final ValueChanged<String> onSuggestionTap;
  const _QuickSuggestionBar({required this.onSuggestionTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF0F2FA),
        border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1)),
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
                  'Pertanyaan Cepat',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade600,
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
              children: _kSuggestedQuestions.map((q) {
                return GestureDetector(
                  onTap: () => onSuggestionTap(q['text']!),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFD0D5EA)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1A3A8F).withOpacity(0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      '${q['emoji']}  ${q['text']}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1A3A8F),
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

// --- Sub-Widgets ---

class _DocumentResultBubble extends StatelessWidget {
  final ChatMessage message;
  const _DocumentResultBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Robot Icon
          Container(
            width: 36,
            height: 36,
            margin: const EdgeInsets.only(right: 10, bottom: 16),
            decoration: const BoxDecoration(
              color: Color(0xFF1A3A8F),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.smart_toy_outlined,
              color: Colors.white,
              size: 20,
            ),
          ),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Sender name
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 4),
                  child: Text(
                    'GuruPintar AI',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // Text bubble
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12, right: 20),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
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
                    message.text,
                    style: const TextStyle(
                      color: Color(0xFF2D2D2D),
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ),

                // Document Card 1 (Word)
                _FileCard(
                  filename: 'Modul_Ajar_Berpikir_Komputasional',
                  ext: 'Word Document',
                  size: '1.2 MB',
                  iconColor: const Color(0xFF1976D2),
                  iconData: Icons.description_outlined,
                  borderColor: const Color(0xFF1976D2),
                ),

                // Document Card 2 (PDF)
                _FileCard(
                  filename: 'Modul_Ajar_Berpikir_Komputasional',
                  ext: 'PDF Document',
                  size: '845 KB',
                  iconColor: const Color(0xFFD32F2F),
                  iconData: Icons.picture_as_pdf_outlined,
                  borderColor: const Color(0xFFD32F2F),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FileCard extends StatelessWidget {
  final String filename;
  final String ext;
  final String size;
  final Color iconColor;
  final IconData iconData;
  final Color borderColor;

  const _FileCard({
    required this.filename,
    required this.ext,
    required this.size,
    required this.iconColor,
    required this.iconData,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12, right: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8EAF2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: borderColor, width: 4)),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                          filename,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1A3A8F),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$ext • $size',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.remove_red_eye_outlined, size: 14),
                      label: const Text(
                        'Preview',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF1A3A8F),
                        side: const BorderSide(color: Color(0xFFE8EAF2)),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.download_outlined, size: 14),
                      label: const Text(
                        'Download',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A3A8F),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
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

class _PromptTagChip extends StatelessWidget {
  final String label;
  const _PromptTagChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF1A3A8F),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeView extends StatelessWidget {
  final ValueChanged<String> onSuggestionTap;
  const _WelcomeView({required this.onSuggestionTap});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1A3A8F).withOpacity(0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  'Halo, Bapak/Ibu Guru!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF1A3A8F),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Apa yang ingin Anda lakukan hari ini?',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Suggested Questions Label
          Row(
            children: [
              const Text('✨ ', style: TextStyle(fontSize: 16)),
              Text(
                'Rekomendasi Pertanyaan',
                style: TextStyle(
                  color: Colors.grey.shade800,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Suggestion Buttons
          ..._kSuggestedQuestions.map(
            (q) => _SuggestionButton(
              emoji: q['emoji']!,
              text: q['text']!,
              onTap: () => onSuggestionTap(q['text']!),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestionButton extends StatelessWidget {
  final String emoji;
  final String text;
  final VoidCallback onTap;

  const _SuggestionButton({
    required this.emoji,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(50),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1A3A8F).withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          '$emoji  $text',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Color(0xFF2D2D2D),
          ),
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const _ChatBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    if (message.isUser) {
      // User bubble - right aligned, blue
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 16, left: 60),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF1A3A8F),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(4),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1A3A8F).withOpacity(0.25),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            message.text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ),
      );
    }

    // AI bubble - left aligned, white with robot icon
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            margin: const EdgeInsets.only(right: 10, bottom: 16),
            decoration: const BoxDecoration(
              color: Color(0xFF1A3A8F),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.smart_toy_outlined,
              color: Colors.white,
              size: 20,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Text Message Box
                Container(
                  margin: const EdgeInsets.only(bottom: 8, right: 20),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(4),
                      topRight: Radius.circular(18),
                      bottomLeft: Radius.circular(18),
                      bottomRight: Radius.circular(18),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (message.options != null)
                        const Padding(
                          padding: EdgeInsets.only(right: 8.0, top: 2),
                          child: Text('📚', style: TextStyle(fontSize: 16)),
                        ),
                      Expanded(
                        child: Text(
                          message.text,
                          style: const TextStyle(
                            color: Color(0xFF2D2D2D),
                            fontSize: 13,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Options List (if any)
                if (message.options != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 20, bottom: 16),
                    child: Column(
                      children: message.options!
                          .map((opt) => _OptionItem(option: opt))
                          .toList(),
                    ),
                  ),
                if (message.options == null) const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionItem extends StatelessWidget {
  final WizardOption option;
  const _OptionItem({required this.option});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: option.onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE8EAF2)),
        ),
        child: Row(
          children: [
            if (option.prefix != null) ...[
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F2FA),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  option.prefix!,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A3A8F),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Text(
                option.label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF2D2D2D),
                ),
              ),
            ),
            if (option.suffixIcon != null)
              Icon(option.suffixIcon, size: 16, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}

class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(3, (i) {
      return AnimationController(
        duration: const Duration(milliseconds: 400),
        vsync: this,
      );
    });
    _animations = _controllers.map((c) {
      return Tween<double>(
        begin: 0,
        end: -6,
      ).animate(CurvedAnimation(parent: c, curve: Curves.easeInOut));
    }).toList();

    _startAnimation();
  }

  void _startAnimation() async {
    while (mounted) {
      for (int i = 0; i < _controllers.length; i++) {
        await Future.delayed(Duration(milliseconds: 120 * i));
        if (mounted) {
          _controllers[i].forward().then((_) {
            if (mounted) _controllers[i].reverse();
          });
        }
      }
      await Future.delayed(const Duration(milliseconds: 600));
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            margin: const EdgeInsets.only(right: 10, bottom: 16),
            decoration: const BoxDecoration(
              color: Color(0xFF1A3A8F),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.smart_toy_outlined,
              color: Colors.white,
              size: 20,
            ),
          ),
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (i) {
                return AnimatedBuilder(
                  animation: _animations[i],
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _animations[i].value),
                      child: Container(
                        width: 8,
                        height: 8,
                        margin: EdgeInsets.only(right: i < 2 ? 5 : 0),
                        decoration: const BoxDecoration(
                          color: Color(0xFF1A3A8F),
                          shape: BoxShape.circle,
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatInputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final bool isLoading;

  const _ChatInputBar({
    required this.controller,
    required this.onSend,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      padding: EdgeInsets.only(
        left: 16,
        right: 12,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom > 0 ? 12 : 16,
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F6FA),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0xFFE0E3EF)),
              ),
              child: TextField(
                controller: controller,
                maxLines: 4,
                minLines: 1,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: const InputDecoration(
                  hintText: 'Ajukan pertanyaan Anda sendiri...',
                  hintStyle: TextStyle(color: Color(0xFFADB5BD), fontSize: 14),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: isLoading ? null : onSend,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isLoading
                    ? const Color(0xFF8FA3CF)
                    : const Color(0xFF1A3A8F),
                borderRadius: BorderRadius.circular(14),
                boxShadow: isLoading
                    ? []
                    : [
                        BoxShadow(
                          color: const Color(0xFF1A3A8F).withOpacity(0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
              ),
              child: isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
