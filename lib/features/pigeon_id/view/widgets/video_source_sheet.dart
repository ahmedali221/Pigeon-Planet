import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

/// The two ways a seller can attach a bird's verification video — mutually
/// exclusive, never combined into one merged clip.
enum VideoSourceChoice { record, upload }

/// Bottom sheet letting the user pick between recording through the guided
/// Zajel scanner or uploading an existing video from their device.
Future<VideoSourceChoice?> showVideoSourceSheet(BuildContext context) {
  return showModalBottomSheet<VideoSourceChoice>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.videocam_rounded, color: AppColors.primary),
            title: Text(
              localizedText(ar: 'تسجيل بكاميرا زاجل', en: 'Record with Zajel camera'),
            ),
            subtitle: Text(
              localizedText(
                ar: 'تصوير موجّه بأربع خطوات مع علامة توثيق',
                en: 'Guided 4-step recording with a verification watermark',
              ),
            ),
            onTap: () => Navigator.pop(context, VideoSourceChoice.record),
          ),
          ListTile(
            leading: const Icon(Icons.video_library_rounded, color: AppColors.primary),
            title: Text(
              localizedText(ar: 'رفع فيديو من الجهاز', en: 'Upload a video from your device'),
            ),
            onTap: () => Navigator.pop(context, VideoSourceChoice.upload),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}
