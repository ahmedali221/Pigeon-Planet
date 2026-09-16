import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the company's WhatsApp number in the user's own WhatsApp app via a
/// `wa.me` deep link (user-initiated chat) — the same mechanism already used
/// by the Support page. This is not a backend-triggered send; there is no
/// server-side WhatsApp integration in this app.
class WhatsAppContactButton extends StatelessWidget {
  final String phone;
  final String label;
  final String? prefillMessage;

  const WhatsAppContactButton({
    super.key,
    required this.phone,
    required this.label,
    this.prefillMessage,
  });

  static const _whatsappGreen = Color(0xFF25D366);

  Future<void> _open() async {
    final digits = phone.replaceAll(RegExp(r'[^\d]'), '');
    final message = prefillMessage;
    final query = (message == null || message.isEmpty)
        ? ''
        : '?text=${Uri.encodeComponent(message)}';
    final uri = Uri.parse('https://wa.me/$digits$query');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _open,
        icon: const Icon(
          Icons.chat_bubble_outline_rounded,
          size: 18,
          color: _whatsappGreen,
        ),
        label: Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: _whatsappGreen,
          ),
        ),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 13),
          side: const BorderSide(color: _whatsappGreen),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}
