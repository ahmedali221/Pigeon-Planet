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

  static String? Function(String?) password(BuildContext context) {
    final l = AppLocalizations.of(context);
    return (value) {
      if (value == null || value.trim().isEmpty) return l.fieldRequiredError;
      if (value.length < 8) return l.passwordTooShortError;
      if (RegExp(r'^\d+$').hasMatch(value)) return l.passwordAllNumericError;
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
      if (value != getOriginal()) return l.passwordsDoNotMatchError;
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

  static String? Function(String?) username(BuildContext context) {
    final l = AppLocalizations.of(context);
    return (value) {
      if (value == null || value.trim().isEmpty) return l.fieldRequiredError;
      final v = value.trim();
      if (v.length < 3) return l.usernameTooShortError;
      if (v.length > 150) return l.usernameTooLongError;
      if (!RegExp(r'^[\w.@+\-]+$').hasMatch(v)) return l.usernameInvalidCharsError;
      return null;
    };
  }
}
