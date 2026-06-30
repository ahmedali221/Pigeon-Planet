import '../constants/app_strings.dart';

class AppValidators {
  AppValidators._();

  static String? requiredField(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.fieldRequired;
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.fieldRequired;
    final regex = RegExp(r'^[\w\-.]+@([\w\-]+\.)+[\w\-]{2,4}$');
    if (!regex.hasMatch(value.trim())) return AppStrings.invalidEmail;
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.fieldRequired;
    if (value.length < 12) return AppStrings.passwordTooShort;
    if (RegExp(r'^\d+$').hasMatch(value)) return AppStrings.passwordAllNumeric;
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.trim().isEmpty) return AppStrings.fieldRequired;
    if (value != original) return AppStrings.passwordsDoNotMatch;
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.fieldRequired;
    final trimmed = value.trim();
    // Backend requires E.164 format: + followed by 7–14 digits
    if (!RegExp(r'^\+\d{7,14}$').hasMatch(trimmed)) return AppStrings.invalidPhone;
    return null;
  }

  static String? username(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.fieldRequired;
    final v = value.trim();
    if (v.length < 3) return AppStrings.usernameTooShort;
    if (v.length > 150) return AppStrings.usernameTooLong;
    if (!RegExp(r'^[\w.@+\-]+$').hasMatch(v)) return AppStrings.usernameInvalidChars;
    return null;
  }
}
