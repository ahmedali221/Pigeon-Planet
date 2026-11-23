import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/locale/localized_text.dart';
import '../../../chat/view/pages/chat_room_page.dart';
import '../../../chat/viewmodel/chat_bloc.dart';
import '../../model/loft_addition_request_model.dart';

/// Contact actions for the other party of a loft-addition request: their
/// phone (tap to call, long-press to copy) and an in-app chat button.
class LoftRequestContactBar extends StatelessWidget {
  final LoftRequestProfileModel counterpart;

  /// The viewer's own profile type (`Customer` / `Seller`) for [ChatBloc].
  final String myProfileType;
  final bool canChat;

  const LoftRequestContactBar({
    super.key,
    required this.counterpart,
    required this.myProfileType,
    required this.canChat,
  });

  Future<void> _call() async {
    final uri = Uri(scheme: 'tel', path: counterpart.phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _copy(BuildContext context) {
    Clipboard.setData(ClipboardData(text: counterpart.phone!));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(localizedText(ar: 'تم نسخ الرقم', en: 'Number copied')),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openChat(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) =>
              sl<ChatBloc>()..add(ChatStarted(profileType: myProfileType)),
          child: ChatRoomPage(
            receiverProfileId: counterpart.id,
            partnerNickname: counterpart.displayName,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!counterpart.hasPhone && !canChat) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 10),
      child: Row(
        children: [
          if (counterpart.hasPhone)
            Expanded(
              child: InkWell(
                onTap: _call,
                onLongPress: () => _copy(context),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 4,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.phone_outlined,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          counterpart.phone!,
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.start,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            const Spacer(),
          if (canChat)
            OutlinedButton.icon(
              onPressed: () => _openChat(context),
              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
              label: Text(localizedText(ar: 'محادثة', en: 'Chat')),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                visualDensity: VisualDensity.compact,
              ),
            ),
        ],
      ),
    );
  }
}
