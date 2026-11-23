import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_countries.dart';
import '../../../../../core/currency/currency_catalog.dart';
import '../../../../../core/currency/currency_cubit.dart';
import '../../../../../core/services/permission_service.dart';
import '../../../../../core/timezone/timezone_cubit.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../../auth/viewmodel/auth_bloc.dart';
import '../../model/profile_model.dart';
import '../../viewmodel/profile_bloc.dart';

import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nicknameCtrl;
  late TextEditingController _loftNameCtrl;
  late TextEditingController _descriptionCtrl;
  late TextEditingController _nationalIdCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _cityCtrl;
  late String _selectedCountry;
  late String _selectedCurrency;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileBloc>().state.profile!;
    _nicknameCtrl = TextEditingController(text: profile.nickname ?? '');
    _loftNameCtrl = TextEditingController(text: profile.loftName ?? '');
    _descriptionCtrl = TextEditingController(text: profile.description ?? '');
    _nationalIdCtrl = TextEditingController(text: profile.nationalId ?? '');
    _addressCtrl = TextEditingController(text: profile.address ?? '');
    _cityCtrl = TextEditingController(text: profile.city ?? '');
    _selectedCountry = profile.country.isNotEmpty
        ? profile.country
        : AppCountries.all.first.code;
    _selectedCurrency = profile.currency.isNotEmpty
        ? profile.currency
        : ProfileModel.countryCurrency[_selectedCountry] ?? '';
  }

  @override
  void dispose() {
    _nicknameCtrl.dispose();
    _loftNameCtrl.dispose();
    _descriptionCtrl.dispose();
    _nationalIdCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final profile = context.read<ProfileBloc>().state.profile!;
    final updated = profile.copyWith(
      nickname: profile.isSeller ? _nicknameCtrl.text.trim() : null,
      loftName: profile.loftNameEditable ? _loftNameCtrl.text.trim() : null,
      description: profile.isSeller ? _descriptionCtrl.text.trim() : null,
      country: _selectedCountry,
      currency: _selectedCurrency,
      nationalId: _nationalIdCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
    );
    context.read<ProfileBloc>().add(ProfileUpdateRequested(updated));
  }

  Future<void> _editPhoto(BuildContext context, ProfileModel profile) async {
    final granted = await PermissionService.ensureGalleryPermission(context);
    if (!granted || !context.mounted) return;
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked == null || !context.mounted) return;
    context.read<ProfileBloc>().add(
      ProfilePhotoUpdateRequested(
        profileId: profile.id,
        profileType: profile.type,
        filePath: picked.path,
      ),
    );
  }

  Future<void> _editPhone(BuildContext context, String currentPhone) async {
    final ctrl = TextEditingController(text: currentPhone);
    final newPhone = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context).migratedText184),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            hintText: '+201000000000',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: Text(AppLocalizations.of(context).save),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (newPhone == null || newPhone.isEmpty || newPhone == currentPhone) {
      return;
    }
    if (!context.mounted) return;
    context.read<ProfileBloc>().add(ProfilePhoneUpdateRequested(newPhone));
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context).migratedText185),
        content: Text(AppLocalizations.of(context).migratedText186),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              AppLocalizations.of(context).delete,
              style: TextStyle(color: Colors.red.shade600),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      final profile = context.read<ProfileBloc>().state.profile!;
      context.read<ProfileBloc>().add(ProfileDeleteRequested(profile));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listenWhen: (prev, curr) =>
          curr.status == ProfileStatus.updated ||
          curr.status == ProfileStatus.deleted ||
          curr.status == ProfileStatus.photoUpdated ||
          curr.status == ProfileStatus.phoneUpdated ||
          (curr.status == ProfileStatus.error &&
              (prev.status == ProfileStatus.updating ||
                  prev.status == ProfileStatus.deleting ||
                  prev.status == ProfileStatus.photoUploading ||
                  prev.status == ProfileStatus.phoneUpdating)),
      listener: (context, state) {
        if (state.status == ProfileStatus.updated) {
          context.read<CurrencyCubit>().setCurrency(_selectedCurrency);
          context.read<TimezoneCubit>().setCountry(_selectedCountry);
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).migratedText187),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }
        if (state.status == ProfileStatus.deleted) {
          Navigator.of(context)
            ..pop()
            ..pop();
          return;
        }
        if (state.status == ProfileStatus.photoUpdated) {
          final newUrl = state.profile?.avatarUrl;
          if (newUrl != null && newUrl.isNotEmpty) {
            NetworkImage(newUrl).evict();
            context.read<AuthBloc>().add(AuthAvatarUpdated(newUrl));
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).migratedText188),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }
        if (state.status == ProfileStatus.phoneUpdated) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).migratedText189),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }
        if (state.status == ProfileStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.errorMessage ??
                    AppLocalizations.of(context).errorOccurred,
              ),
              backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        final profile = state.profile;
        if (profile == null) {
          return Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final isBusy =
            state.status == ProfileStatus.updating ||
            state.status == ProfileStatus.deleting ||
            state.status == ProfileStatus.phoneUpdating;
        final isPhotoUploading = state.status == ProfileStatus.photoUploading;

        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(
            title: AppLocalizations.of(context).editProfile,
            actions: [
              if (isBusy)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: AppColors.primary.withValues(
                            alpha: 0.1,
                          ),
                          backgroundImage:
                              (profile.avatarUrl != null &&
                                  profile.avatarUrl!.isNotEmpty)
                              ? NetworkImage(profile.avatarUrl!)
                              : null,
                          onBackgroundImageError:
                              (profile.avatarUrl != null &&
                                  profile.avatarUrl!.isNotEmpty)
                              ? (_, _) {}
                              : null,
                          child:
                              (profile.avatarUrl == null ||
                                  profile.avatarUrl!.isEmpty)
                              ? Icon(
                                  Icons.person,
                                  size: 50,
                                  color: AppColors.primary,
                                )
                              : null,
                        ),
                        if (isPhotoUploading)
                          Positioned.fill(
                            child: CircleAvatar(
                              radius: 50,
                              backgroundColor: Colors.black38,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: isPhotoUploading
                                ? null
                                : () => _editPhoto(context, profile),
                            child: Container(
                              padding: EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                Icons.camera_alt,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 28),
                  if (profile.isSeller) ...[
                    _sectionLabel(AppLocalizations.of(context).no16),
                    SizedBox(height: 8),
                    TextFormField(
                      controller: _nicknameCtrl,
                      enabled: !isBusy,
                      decoration: _inputDecoration(
                        hint: AppLocalizations.of(context).asmkFyAlmnsa,
                        icon: Icons.badge_outlined,
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return AppLocalizations.of(context).no17;
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 20),
                  ],
                  _sectionLabel(AppLocalizations.of(context).sellerLoftNameLabel),
                  SizedBox(height: 8),
                  TextFormField(
                    controller: _loftNameCtrl,
                    enabled: !isBusy && profile.loftNameEditable,
                    decoration: _inputDecoration(
                      hint: AppLocalizations.of(context).sellerLoftNameHint,
                      icon: Icons.home_work_outlined,
                    ),
                  ),
                  SizedBox(height: 6),
                  _LoftNameEditHint(profile: profile),
                  SizedBox(height: 20),
                  if (profile.isSeller) ...[
                    _sectionLabel(
                      localizedText(ar: 'نبذة عن الغرفة', en: 'Room bio'),
                    ),
                    SizedBox(height: 8),
                    TextFormField(
                      controller: _descriptionCtrl,
                      enabled: !isBusy,
                      minLines: 3,
                      maxLines: 5,
                      decoration: _inputDecoration(
                        hint: localizedText(
                          ar: 'اكتب نبذة يراها العملاء عن هذه الغرفة...',
                          en: 'Write a bio customers will see for this room...',
                        ),
                        icon: Icons.description_outlined,
                      ),
                    ),
                    SizedBox(height: 20),
                  ],
                  _sectionLabel(AppLocalizations.of(context).country),
                  SizedBox(height: 8),
                  // Search sheet — list is 250+ countries long
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    // Country, city and currency are locked after signup —
                    // only an admin can change them from the dashboard.
                    onTap: null,
                    child: InputDecorator(
                      isEmpty: AppCountries.byCode(_selectedCountry) == null,
                      decoration: _inputDecoration(
                        hint: AppLocalizations.of(context).akhtrDwltk,
                        icon: Icons.flag_outlined,
                      ).copyWith(
                        suffixIcon: const Icon(Icons.arrow_drop_down),
                        enabled: false,
                      ),
                      child: Builder(
                        builder: (context) {
                          final c = AppCountries.byCode(_selectedCountry);
                          if (c == null) return const SizedBox.shrink();
                          return Text(
                            '${c.flag} ${c.displayName} (${c.code})',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Theme.of(context).disabledColor),
                          );
                        },
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  _sectionLabel(AppLocalizations.of(context).city),
                  SizedBox(height: 8),
                  TextFormField(
                    controller: _cityCtrl,
                    enabled: false,
                    decoration: _inputDecoration(
                      hint: AppLocalizations.of(context).adkhlMdyntk,
                      icon: Icons.location_city_outlined,
                    ),
                  ),
                  SizedBox(height: 20),
                  _sectionLabel(AppLocalizations.of(context).alamla),
                  SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    // initialValue is read once — re-key so a country
                    // change re-suggesting the currency shows up here.
                    key: ValueKey(_selectedCurrency),
                    initialValue: _selectedCurrency.isNotEmpty
                        ? _selectedCurrency
                        : null,
                    isExpanded: true,
                    decoration: _inputDecoration(
                      hint: AppLocalizations.of(context).akhtrAlamla,
                      icon: Icons.currency_exchange_outlined,
                    ),
                    items: CurrencyCatalog.all.values.map((info) {
                      final isArabic =
                          Localizations.localeOf(context).languageCode ==
                          'ar';
                      final name = isArabic ? info.nameAr : info.nameEn;
                      return DropdownMenuItem(
                        value: info.code,
                        child: Text('${info.flag} $name (${info.code})'),
                      );
                    }).toList(),
                    onChanged: null,
                  ),
                  SizedBox(height: 6),
                  Text(
                    localizedText(
                      ar: 'لا يمكن تغيير الدولة أو المدينة أو العملة بعد التسجيل. للتغيير تواصل مع الإدارة.',
                      en: 'Country, city and currency cannot be changed after signup. Contact support to change them.',
                    ),
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  SizedBox(height: 20),
                  _sectionLabel(AppLocalizations.of(context).phoneNumber),
                  SizedBox(height: 8),
                  TextFormField(
                    enabled: false,
                    initialValue: profile.phoneNumber ?? '',
                    decoration:
                        _inputDecoration(
                          hint: AppLocalizations.of(context).phoneNumber,
                          icon: Icons.phone_outlined,
                        ).copyWith(
                          suffixIcon: IconButton(
                            icon: Icon(
                              Icons.edit,
                              color: AppColors.primary,
                              size: 20,
                            ),
                            onPressed: isBusy
                                ? null
                                : () => _editPhone(
                                    context,
                                    profile.phoneNumber ?? '',
                                  ),
                          ),
                        ),
                  ),
                  SizedBox(height: 20),
                  _sectionLabel(AppLocalizations.of(context).alrqmAlqwmy),
                  SizedBox(height: 8),
                  TextFormField(
                    controller: _nationalIdCtrl,
                    enabled: !isBusy,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration(
                      hint: AppLocalizations.of(context).adkhlAlrqmAlqwmy,
                      icon: Icons.badge_outlined,
                    ),
                  ),
                  SizedBox(height: 20),
                  _sectionLabel(AppLocalizations.of(context).alanwan2),
                  SizedBox(height: 8),
                  TextFormField(
                    controller: _addressCtrl,
                    enabled: !isBusy,
                    maxLines: 2,
                    decoration: _inputDecoration(
                      hint: AppLocalizations.of(context).adkhlAnwank,
                      icon: Icons.location_on_outlined,
                    ),
                  ),
                  SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isBusy ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isBusy && state.status == ProfileStatus.updating
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              AppLocalizations.of(context).migratedText190,
                              style: TextStyle(fontSize: 16),
                            ),
                    ),
                  ),
                  SizedBox(height: 32),
                  Divider(),
                  SizedBox(height: 16),
                  _sectionLabel(
                    AppLocalizations.of(context).mntqaAlkhtr,
                    color: Colors.red.shade700,
                  ),
                  SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.red.shade200,
                        width: 1.5,
                      ),
                      color: Colors.red.shade50,
                    ),
                    child: ListTile(
                      leading: Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.red.shade600,
                      ),
                      title: Text(
                        AppLocalizations.of(context).migratedText185,
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        AppLocalizations.of(context).migratedText191,
                        style: TextStyle(fontSize: 12),
                      ),
                      trailing: Icon(
                        Icons.chevron_left_rounded,
                        color: Colors.red.shade400,
                      ),
                      onTap: isBusy ? null : () => _confirmDelete(context),
                    ),
                  ),
                  SizedBox(height: 40),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _sectionLabel(String text, {Color? color}) => Text(
    text,
    style: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: color ?? AppColors.textSecondary,
    ),
  );

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) => InputDecoration(
    hintText: hint,
    prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey.shade300),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey.shade300),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: AppColors.primary),
    ),
    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
  );
}

/// Shows the loft-name self-edit countdown ("N days left") or the locked
/// message once `loftNameEditable` flips to false — computed server-side
/// from this specific profile's own creation date (customer profile or
/// seller room each have their own independent window), decrementing daily
/// as the user comes back to this page.
class _LoftNameEditHint extends StatelessWidget {
  const _LoftNameEditHint({required this.profile});

  final ProfileModel profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final String text;
    final Color color;
    final IconData icon;
    if (!profile.loftNameEditable) {
      text = l10n.loftNameEditLocked;
      color = Colors.red.shade600;
      icon = Icons.lock_outline_rounded;
    } else if (profile.loftNameEditDaysRemaining <= 1) {
      text = l10n.loftNameEditLastDay;
      color = Colors.orange.shade700;
      icon = Icons.timer_outlined;
    } else {
      text = l10n.loftNameEditDaysRemaining(profile.loftNameEditDaysRemaining);
      color = AppColors.textSecondary;
      icon = Icons.timer_outlined;
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Expanded(
          child: Text(text, style: TextStyle(fontSize: 12, color: color)),
        ),
      ],
    );
  }
}

