import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

class AppValidators {
  AppValidators._();

  static String? Function(String?) requiredField(BuildContext context) {
    final l = AppLocalizations.of(context);
    return (value) {
      if (value == null || value.trim().isEmpty) return l.fieldRequiredError;
      return null;
    };
  }

  static String? Function(String?) email(BuildContext context) {
    final l = AppLocalizations.of(context);
    return (value) {
      if (value == null || value.trim().isEmpty) return l.fieldRequiredError;
      final regex = RegExp(r'^[\w\-.]+@([\w\-]+\.)+[\w\-]{2,4}$');
      if (!regex.hasMatch(value.trim())) return l.invalidEmailError;
      return null;
    };
  }

  static String? Function(String?) password(
    BuildContext context, {
    String Function()? getUsername,
  }) {
    final l = AppLocalizations.of(context);
    return (value) {
      if (value == null || value.trim().isEmpty) return l.fieldRequiredError;
      final v = value.trim();
      if (v.length < 8) return l.passwordTooShortError;
      if (RegExp(r'^\d+$').hasMatch(v)) return l.passwordAllNumericError;
      final username = getUsername?.call().trim() ?? '';
      if (username.isNotEmpty) {
        final a = v.toLowerCase();
        final b = username.toLowerCase();
        if (a == b || a.contains(b) || b.contains(a)) {
          return l.passwordSameAsUsernameError;
        }
      }
      return null;
    };
  }

  static String? Function(String?) confirmPassword(
    BuildContext context,
    String Function() getOriginal,
  ) {
    final l = AppLocalizations.of(context);
    return (value) {
      if (value == null || value.trim().isEmpty) return l.fieldRequiredError;
      if (value.trim() != getOriginal().trim()) return l.passwordsDoNotMatchError;
      return null;
    };
  }

  static String? Function(String?) phone(BuildContext context) {
    final l = AppLocalizations.of(context);
    return (value) {
      if (value == null || value.trim().isEmpty) return l.fieldRequiredError;
      final trimmed = value.trim();
      // Backend requires E.164 format: + followed by 7–14 digits
      if (!RegExp(r'^\+\d{7,14}$').hasMatch(trimmed)) return l.invalidPhoneError;
      return null;
    };
  }

  /// Local phone digits only (no "+", no dial code) — the signup phone
  /// field holds just this part; the dial code comes from the country prefix.
  static String? Function(String?) localPhoneDigits(BuildContext context) {
    final l = AppLocalizations.of(context);
    return (value) {
      if (value == null || value.trim().isEmpty) return l.fieldRequiredError;
      final trimmed = value.trim();
      if (!RegExp(r'^\d{4,13}$').hasMatch(trimmed)) return l.invalidPhoneError;
      return null;
    };
  }

  static String? Function(String?) username(BuildContext context) {
    final l = AppLocalizations.of(context);
    return (value) {
      if (value == null || value.isEmpty) return l.fieldRequiredError;
      if (RegExp(r'\s').hasMatch(value)) return l.usernameNoSpacesError;
      final v = value.trim();
      if (v.length < 3) return l.usernameTooShortError;
      if (v.length > 150) return l.usernameTooLongError;
      if (!RegExp(r'^[\p{L}\p{N}_.@+\-]+$', unicode: true).hasMatch(v)) {
        return l.usernameInvalidCharsError;
      }
      return null;
    };
  }
}
