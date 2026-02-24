import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../config/theme.dart';

import '../../../core/providers/providers.dart';
import '../../../core/widgets/disclaimer_banner.dart';
import '../../emergency/screens/emergency_screen.dart';
import '../widgets/message_bubble.dart';

import '../../../core/services/voice_service.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();
  bool _isLoading = false;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(chatProvider.notifier).startNewConversation(
            isStudentMode: ref.read(studentModeProvider),
          );
    });
  }

  void _toggleListening() async {
    final voiceService = ref.read(voiceServiceProvider);
    
    if (_isListening) {
      await voiceService.stopListening();
      setState(() => _isListening = false);
    } else {
      setState(() => _isListening = true);
      await voiceService.listen(onResult: (text) {
        _controller.text = text;
        // Optional: Auto-send? Let's just fill text for now.
        setState(() => _isListening = false);
      });
    }
  }

  void _speak(String text) {
     ref.read(voiceServiceProvider).speak(text);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isLoading) return;

    _controller.clear();
    setState(() => _isLoading = true);
    _scrollToBottom();

    final medicalHistory = ref.read(medicalHistoryProvider);
    final isStudentMode = ref.read(studentModeProvider);

    final result = await ref.read(chatProvider.notifier).sendMessage(
          text,
          medicalContext: medicalHistory?.toContextString(),
          isStudentMode: isStudentMode,
        );

    setState(() => _isLoading = false);
    _scrollToBottom();

    // Show emergency screen if needed
    if (result.isEmergency && mounted) {
      _showEmergencyDialog();
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (image == null) return;

    setState(() => _isLoading = true);
    _scrollToBottom();

    final bytes = await File(image.path).readAsBytes();
    final base64 = base64Encode(bytes);
    final mimeType = image.mimeType ?? 'image/jpeg';

    await ref.read(chatProvider.notifier).sendImageMessage(
          base64,
          mimeType,
          userPrompt: 'Please analyze this image and provide any relevant health information.',
        );

    setState(() => _isLoading = false);
    _scrollToBottom();
  }

  Future<void> _takePhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (image == null) return;

    setState(() => _isLoading = true);
    _scrollToBottom();

    final bytes = await File(image.path).readAsBytes();
    final base64 = base64Encode(bytes);
    final mimeType = image.mimeType ?? 'image/jpeg';

    await ref.read(chatProvider.notifier).sendImageMessage(
          base64,
          mimeType,
        );

    setState(() => _isLoading = false);
    _scrollToBottom();
  }

  void _showEmergencyDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: HealixTheme.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.warning_rounded, color: HealixTheme.emergencyRed, size: 28),
            const SizedBox(width: 8),
            Text(
              'Emergency Detected',
              style: GoogleFonts.poppins(
                color: HealixTheme.emergencyRed,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Text(
          'Your message contains emergency keywords. If this is a real emergency, please call emergency services immediately!',
          style: GoogleFonts.poppins(color: HealixTheme.textPrimary, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Dismiss', style: GoogleFonts.poppins(color: HealixTheme.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EmergencyScreen()),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: HealixTheme.emergencyRed),
            child: Text('Emergency Info', style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatProvider);
    final isStudentMode = ref.watch(studentModeProvider);

    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: HealixTheme.surfaceDark,
        title: Column(
          children: [
            Text(
              isStudentMode ? 'Student Mode' : 'AI Chat',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: HealixTheme.textPrimary,
              ),
            ),
            Text(
              'Powered by Gemini',
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: HealixTheme.textMuted,
              ),
            ),
          ],
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.school_rounded,
              color: isStudentMode ? HealixTheme.info : HealixTheme.textMuted,
            ),
            onPressed: () {
              ref.read(studentModeProvider.notifier).state = !isStudentMode;
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const DisclaimerBanner(),
          // Messages
          Expanded(
            child: messages.isEmpty
                ? _buildEmptyState(isStudentMode)
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == messages.length && _isLoading) {
                        return const _TypingIndicator();
                      }
                      return MessageBubble(
                        message: messages[index],
                        onSpeak: () => _speak(messages[index].content),
                      );
                    },
                  ),
          ),
          // Input
          _buildInput(),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isStudentMode) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: HealixTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(
              isStudentMode ? Icons.school_rounded : Icons.health_and_safety_rounded,
              size: 48,
              color: HealixTheme.primaryColor,
            ),
          ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
          const SizedBox(height: 20),
          Text(
            isStudentMode ? 'Student Mode' : 'Ask Healix',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: HealixTheme.textPrimary,
            ),
          ).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              isStudentMode
                  ? 'Ask about any medical topic. I\'ll explain simply with memory tricks!'
                  : 'Ask me about health topics, upload an image, or get first-aid guidance.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: HealixTheme.textSecondary,
              ),
            ),
          ).animate().fadeIn(delay: 400.ms),
          const SizedBox(height: 24),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: isStudentMode
                ? [
                    _buildSuggestionChip('Explain nephron function'),
                    _buildSuggestionChip('What is mitosis?'),
                    _buildSuggestionChip('Heart anatomy'),
                  ]
                : [
                    _buildSuggestionChip('First aid for burns'),
                    _buildSuggestionChip('What is a fever?'),
                    _buildSuggestionChip('Healthy diet tips'),
                  ],
          ).animate().fadeIn(delay: 600.ms),
        ],
      ),
    );
  }

  Widget _buildSuggestionChip(String text) {
    return ActionChip(
      label: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 12,
          color: HealixTheme.primaryColor,
        ),
      ),
      backgroundColor: HealixTheme.primaryColor.withValues(alpha: 0.1),
      side: BorderSide(color: HealixTheme.primaryColor.withValues(alpha: 0.3)),
      onPressed: () {
        _controller.text = text;
        _sendMessage();
      },
    );
  }

  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: HealixTheme.surfaceDark,
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Image buttons
            Container(
              decoration: BoxDecoration(
                color: HealixTheme.cardDark,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.photo_library_outlined,
                        color: HealixTheme.primaryColor, size: 22),
                    onPressed: _isLoading ? null : _pickImage,
                    tooltip: 'Upload Image',
                  ),
                  IconButton(
                    icon: const Icon(Icons.camera_alt_outlined,
                        color: HealixTheme.primaryColor, size: 22),
                    onPressed: _isLoading ? null : _takePhoto,
                    tooltip: 'Take Photo',
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Text input
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: HealixTheme.cardDark,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  style: GoogleFonts.poppins(
                    color: HealixTheme.textPrimary,
                    fontSize: 14,
                  ),
                  maxLines: 4,
                  minLines: 1,
                  decoration: InputDecoration(
                    hintText: 'Ask Healix...',
                    hintStyle: GoogleFonts.poppins(
                      color: HealixTheme.textMuted,
                      fontSize: 14,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Send button
            Container(
              decoration: BoxDecoration(
                gradient: _isListening 
                    ? const LinearGradient(colors: [Colors.redAccent, Colors.deepOrange]) 
                    : HealixTheme.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(
                      _isListening ? Icons.mic_off_rounded : Icons.mic_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                    onPressed: _toggleListening,
                  ),
                  Container(width: 1, height: 24, color: Colors.white24),
                  IconButton(
                    icon: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send_rounded,
                            color: Colors.white, size: 22),
                    onPressed: _isLoading ? null : _sendMessage,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: HealixTheme.cardDark,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomRight: Radius.circular(16),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDot(0),
            _buildDot(1),
            _buildDot(2),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms);
  }

  Widget _buildDot(int index) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: HealixTheme.primaryColor.withValues(alpha: 0.6),
          shape: BoxShape.circle,
        ),
      )
          .animate(
            onPlay: (controller) => controller.repeat(reverse: true),
          )
          .fadeIn(delay: Duration(milliseconds: index * 200))
          .then()
          .scale(
            begin: const Offset(1, 1),
            end: const Offset(1.3, 1.3),
            duration: 600.ms,
          ),
    );
  }
}
