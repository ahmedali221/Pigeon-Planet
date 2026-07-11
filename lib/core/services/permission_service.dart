import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  /// Requests photo/gallery access. Returns true if granted or limited.
  /// permission_handler 11.x maps Permission.photos to READ_MEDIA_IMAGES on
  /// Android 13+ (API 33+) and READ_EXTERNAL_STORAGE on older versions.
  static Future<bool> requestGalleryPermission() async {
    final status = await Permission.photos.request();
    return status.isGranted || status.isLimited;
  }

  /// True only once the user has permanently denied gallery access (e.g.
  /// ticked "don't ask again"), meaning the OS will no longer show its own
  /// permission dialog and the app must send them to Settings manually.
  static Future<bool> isGalleryPermissionPermanentlyDenied() async {
    final status = await Permission.photos.status;
    return status.isPermanentlyDenied;
  }

  static Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  static Future<bool> isCameraPermissionPermanentlyDenied() async {
    final status = await Permission.camera.status;
    return status.isPermanentlyDenied;
  }

  static Future<bool> requestMicrophonePermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  static Future<bool> isMicrophonePermissionPermanentlyDenied() async {
    final status = await Permission.microphone.status;
    return status.isPermanentlyDenied;
  }

  static Future<void> openSettings() => openAppSettings();

  /// Requests all permissions the app needs upfront so the user approves
  /// them on first launch rather than being prompted mid-task.
  static Future<void> requestStartupPermissions() async {
    await [
      Permission.camera,
      Permission.microphone,
      Permission.photos,
      Permission.storage,
      Permission.notification,
    ].request();
  }

  // ── Ask-then-explain-then-offer-Settings flow ───────────────────────────────
  //
  // Every upload/camera entry point in the app should call one of the
  // `ensure*` helpers below right before invoking the picker/camera. They:
  //  1. Skip straight through if already granted.
  //  2. Trigger the OS permission dialog if not yet asked.
  //  3. If permanently denied/restricted, show an in-app dialog offering to
  //     jump to Settings (the OS won't show its own dialog again at that
  //     point).
  //  4. Otherwise show a snackbar explaining why the action can't proceed.

  static Future<bool> ensure(
    BuildContext context,
    Permission permission, {
    required String rationale,
  }) async {
    var status = await permission.status;
    if (status.isGranted || status.isLimited) return true;

    status = await permission.request();
    if (status.isGranted || status.isLimited) return true;

    if (!context.mounted) return false;

    if (status.isPermanentlyDenied || status.isRestricted) {
      final openSettingsConfirmed = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: const Text('الإذن مطلوب'),
              content: Text(rationale),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('فتح الإعدادات'),
                ),
              ],
            ),
          ) ??
          false;
      if (openSettingsConfirmed) await openAppSettings();
      return false;
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(rationale)),
      );
    }
    return false;
  }

  static Future<bool> ensureGalleryPermission(BuildContext context) => ensure(
        context,
        Permission.photos,
        rationale: 'يحتاج التطبيق إذن الوصول إلى الصور لاختيار صورة من المعرض.',
      );

  static Future<bool> ensureCameraPermission(BuildContext context) => ensure(
        context,
        Permission.camera,
        rationale: 'يحتاج التطبيق إذن الوصول إلى الكاميرا لالتقاط صورة.',
      );

  static Future<bool> ensureMicrophonePermission(BuildContext context) =>
      ensure(
        context,
        Permission.microphone,
        rationale: 'يحتاج التطبيق إذن الوصول إلى الميكروفون لتسجيل الفيديو.',
      );

  /// Video recording needs both camera and microphone — used by the Zajel
  /// anti-fraud scanner.
  static Future<bool> ensureCameraAndMicrophonePermission(
    BuildContext context,
  ) async {
    final camera = await ensureCameraPermission(context);
    if (!camera || !context.mounted) return false;
    return ensureMicrophonePermission(context);
  }
}
