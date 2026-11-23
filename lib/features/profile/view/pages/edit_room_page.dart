import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_countries.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../model/profile_model.dart';
import '../../viewmodel/profile_bloc.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class EditRoomPage extends StatefulWidget {
  final ProfileModel room;

  const EditRoomPage({super.key, required this.room});

  @override
  State<EditRoomPage> createState() => _EditRoomPageState();
}

class _EditRoomPageState extends State<EditRoomPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nicknameCtrl;
  late TextEditingController _descriptionCtrl;
  late String _selectedCountry;
  late String _selectedCurrency;

  @override
  void initState() {
    super.initState();
    _nicknameCtrl = TextEditingController(text: widget.room.nickname ?? '');
    _descriptionCtrl =
        TextEditingController(text: widget.room.description ?? '');
    _selectedCountry = widget.room.country.isNotEmpty
        ? widget.room.country
        : AppCountries.all.first.code;
    _selectedCurrency = widget.room.currency.isNotEmpty
        ? widget.room.currency
        : ProfileModel.countryCurrency[_selectedCountry] ?? '';
  }

  @override
  void dispose() {
    _nicknameCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final updated = widget.room.copyWith(
      nickname: _nicknameCtrl.text.trim(),
      description: _descriptionCtrl.text.trim(),
      country: _selectedCountry,
      currency: _selectedCurrency,
    );
    context.read<ProfileBloc>().add(ProfileUpdateRequested(updated));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listenWhen: (prev, curr) =>
          curr.status == ProfileStatus.updated ||
          (curr.status == ProfileStatus.error &&
              prev.status == ProfileStatus.updating),
      listener: (context, state) {
        if (state.status == ProfileStatus.updated) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).migratedText192),
              backgroundColor: AppColors.primary,
            ),
          );
        } else if (state.status == ProfileStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? AppLocalizations.of(context).errorOccurred4),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      buildWhen: (prev, curr) => curr.status != prev.status,
      builder: (context, state) {
        final isLoading = state.status == ProfileStatus.updating;
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(title: AppLocalizations.of(context).edit2),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label(AppLocalizations.of(context).rooms3),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nicknameCtrl,
                    textInputAction: TextInputAction.next,
                    decoration: _inputDecor(AppLocalizations.of(context).mthalHmamAlzajlAlthhby2),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return AppLocalizations.of(context).rooms4;
                      if (v.trim().length < 3) return AppLocalizations.of(context).no18;
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  _label(localizedText(ar: 'نبذة عن الغرفة', en: 'Room bio')),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _descriptionCtrl,
                    minLines: 3,
                    maxLines: 5,
                    decoration: _inputDecor(
                      localizedText(
                        ar: 'اكتب نبذة يراها العملاء عن هذه الغرفة...',
                        en: 'Write a bio customers will see for this room...',
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _label(AppLocalizations.of(context).aldwla),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCountry,
                    decoration: _inputDecor(''),
                    items: AppCountries.all
                        .map((c) => DropdownMenuItem(
                              value: c.code,
                              child: Text(
                                '${c.flag} ${c.displayName} (${c.code})',
                                style: const TextStyle(fontSize: 14),
                              ),
                            ))
                        .toList(),
                    // Country is account-wide and locked after signup —
                    // only an admin can change it.
                    onChanged: null,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    localizedText(
                      ar: 'لا يمكن تغيير الدولة أو العملة بعد التسجيل. للتغيير تواصل مع الإدارة.',
                      en: 'Country and currency cannot be changed after signup. Contact support to change them.',
                    ),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              AppLocalizations.of(context).pedigreeSaveChangesButton,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _label(String text) => Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      );

  InputDecoration _inputDecor(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 13),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      );
}
