import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../config/theme.dart';
import '../../../core/models/message_model.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final VoidCallback? onSpeak;

  const MessageBubble({
    super.key,
    required this.message,
    this.onSpeak,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == MessageRole.user;
    final isEmergency = message.isEmergency;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8,
        ),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: isUser
              ? HealixTheme.primaryGradient
              : isEmergency
                  ? HealixTheme.emergencyGradient
                  : null,
          color: isUser
              ? null
              : isEmergency
                  ? null
                  : HealixTheme.cardDark,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
          border: isEmergency && !isUser
              ? Border.all(color: HealixTheme.emergencyRed.withValues(alpha: 0.5))
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isEmergency && !isUser)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.warning_rounded,
                        color: HealixTheme.emergencyRed, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      'Emergency Response',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: HealixTheme.emergencyRed,
                      ),
                    ),
                  ],
                ),
              ),
            if (!isUser)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: HealixTheme.primaryColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.health_and_safety_rounded,
                        color: HealixTheme.primaryColor,
                        size: 14,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Healix',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: HealixTheme.primaryColor,
                      ),
                    ),
                    if (onSpeak != null) ...[
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: onSpeak,
                        child: Icon(
                          Icons.volume_up_rounded,
                          color: HealixTheme.textMuted,
                          size: 16,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            SelectableText(
              message.content,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: isUser ? Colors.white : HealixTheme.textPrimary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(message.createdAt),
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: isUser
                    ? Colors.white.withValues(alpha: 0.7)
                    : HealixTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0);
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
