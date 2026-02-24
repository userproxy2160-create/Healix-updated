import 'package:flutter/material.dart';
import '../../config/theme.dart';

class DisclaimerBanner extends StatelessWidget {
  final String? text;

  const DisclaimerBanner({super.key, this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: HealixTheme.warning.withValues(alpha: 0.15),
        border: Border(
          bottom: BorderSide(
            color: HealixTheme.warning.withValues(alpha: 0.3),
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: HealixTheme.warning,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text ??
                  'For educational purposes only. Not a medical diagnosis. Always consult a professional.',
              style: TextStyle(
                color: HealixTheme.warning,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
