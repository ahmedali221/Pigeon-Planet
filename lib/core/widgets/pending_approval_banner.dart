import 'package:flutter/material.dart';

/// Generic yellow warning banner with an optional action button.
///
/// Styled after the existing "activation required" box in
/// `HomeProviderFeaturesSection` (`Color(0xFFFFFDE7)` fill,
/// `Color(0xFFFDD835)` border) — this is the first reusable banner in
/// `core/widgets/`, so any feature can reuse it instead of duplicating the
/// yellow-box pattern inline.
class PendingApprovalBanner extends StatelessWidget {
  final String message;
  final String? actionLabel;
  final VoidCallback? onActionPressed;

  const PendingApprovalBanner({
    super.key,
    required this.message,
    this.actionLabel,
    this.onActionPressed,
  });

  @override
  Widget build(BuildContext context) {
    final hasAction = actionLabel != null && onActionPressed != null;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDE7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFDD835)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  message,
                  textAlign: TextAlign.start,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF795548)),
                ),
              ),
              const SizedBox(width: 8),
              const Text('⏳', style: TextStyle(fontSize: 16)),
            ],
          ),
          if (hasAction) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onActionPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFDD835),
                  foregroundColor: const Color(0xFF4E342E),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  actionLabel!,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
