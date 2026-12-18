import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/utils/auction_labels.dart';
import '../../../../core/widgets/pp_time_picker.dart';
import '../../../../shared/widgets/payment_methods_editor.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../subscription/model/datasources/subscription_packages_remote_datasource.dart';
import '../../../subscription/model/subscription_package_model.dart';
import '../../../subscription/view/pages/packages_page.dart';
import '../../model/auction_bird_draft.dart';
import '../../model/datasources/auctions_remote_datasource.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

// ── Step indicator ─────────────────────────────────────────────────────────────

class AcStepIndicator extends StatelessWidget {
  const AcStepIndicator({
    super.key,
    required this.current,
    required this.labels,
  });

  final int current;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final total = labels.length;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: List.generate(total, (i) {
          final step = i + 1;
          final isActive = step == current;
          final isDone = step < current;
          return Expanded(
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone || isActive
                        ? AppColors.primary
                        : AppColors.pageBackground,
                    border: Border.all(
                      color: isDone || isActive
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                  ),
                  child: Center(
                    child: isDone
                        ? const Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: Colors.white,
                          )
                        : Text(
                            '$step',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isActive
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isActive
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: isActive
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (step < total)
                  Expanded(
                    child: Container(
                      height: 1,
                      color: step < current
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

// ── Section card ───────────────────────────────────────────────────────────────

class AcSectionCard extends StatelessWidget {
  const AcSectionCard({
    super.key,
    required this.title,
    required this.children,
    this.trailing,
  });

  final String title;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              if (trailing != null) ...[const Spacer(), trailing!],
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

// ── Field label ────────────────────────────────────────────────────────────────

class AcFieldLabel extends StatelessWidget {
  const AcFieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
      ),
    );
  }
}

// ── Text input ─────────────────────────────────────────────────────────────────

class AcTextInput extends StatelessWidget {
  const AcTextInput({
    super.key,
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      textAlign: TextAlign.start,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 14),
        filled: true,
        fillColor: AppColors.pageBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),
    );
  }
}

// ── Date button ────────────────────────────────────────────────────────────────

class AcDateButton extends StatelessWidget {
  const AcDateButton({
    super.key,
    required this.hint,
    required this.onTap,
    this.value,
  });

  final String? value;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: AppColors.pageBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_rounded,
              size: 16,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 10),
            Text(
              value ?? hint,
              style: TextStyle(
                fontSize: 14,
                color: value != null
                    ? AppColors.textPrimary
                    : AppColors.textHint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Thumbnail picker (picks + uploads to Cloudinary) ──────────────────────────

class AcThumbnailPicker extends StatefulWidget {
  const AcThumbnailPicker({
    super.key,
    required this.onUploaded,
    this.uploadedUrl,
  });

  /// Called with the Cloudinary URL once upload succeeds.
  final ValueChanged<String> onUploaded;

  /// Current uploaded URL (to show preview).
  final String? uploadedUrl;

  @override
  State<AcThumbnailPicker> createState() => _AcThumbnailPickerState();
}

class _AcThumbnailPickerState extends State<AcThumbnailPicker> {
  String? _localPath;
  bool _uploading = false;

  Future<void> _pick() async {
    final granted = await PermissionService.ensureGalleryPermission(context);
    if (!granted || !mounted) return;
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1280,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _localPath = picked.path;
      _uploading = true;
    });
    final url = await CloudinaryService.uploadAuctionThumbnail(
      picked.path,
      DateTime.now().millisecondsSinceEpoch.toString(),
    );
    if (!mounted) return;
    setState(() => _uploading = false);
    if (url != null) widget.onUploaded(url);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final displayPath = _localPath;
    final displayUrl = widget.uploadedUrl;

    if (displayPath == null && displayUrl == null) {
      return GestureDetector(
        onTap: _pick,
        child: Container(
          width: double.infinity,
          height: 120,
          decoration: BoxDecoration(
            color: AppColors.pageBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_uploading)
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                )
              else ...[
                const Icon(
                  Icons.add_photo_alternate_outlined,
                  size: 32,
                  color: AppColors.textHint,
                ),
                const SizedBox(height: 6),
                Text(
                  l.migratedText056,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          displayPath != null
              ? Image.file(
                  File(displayPath),
                  width: double.infinity,
                  height: 160,
                  fit: BoxFit.cover,
                )
              : Image.network(
                  displayUrl!,
                  width: double.infinity,
                  height: 160,
                  fit: BoxFit.cover,
                ),
          if (_uploading)
            Container(
              width: double.infinity,
              height: 160,
              color: Colors.black38,
              child: const Center(
                child: CircularProgressIndicator.adaptive(
                  valueColor: AlwaysStoppedAnimation(Colors.white),
                ),
              ),
            ),
          Positioned(
            top: 8,
            left: 8,
            child: GestureDetector(
              onTap: _pick,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.edit_rounded, color: Colors.white, size: 14),
                    SizedBox(width: 4),
                    Text(
                      l.change,
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Toggle row ─────────────────────────────────────────────────────────────────

class AcToggleRow extends StatelessWidget {
  const AcToggleRow({
    super.key,
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String subtitle;
  final bool value;
  // Nullable so callers can disable the switch (e.g. auto-extend while a
  // silent auction is toggled on) by passing null instead of a handler.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.primary,
        ),
      ],
    );
  }
}

// ── Auction mode selector (عادي / مشروط / صامت) ───────────────────────────────
// Single entry point for the three mutually-exclusive auction modes, shown
// first in the settings step so the seller picks the type before touching
// any other option. Maps to the existing isConditional/isSilentAuction bools.

class AcAuctionModeSelector extends StatelessWidget {
  const AcAuctionModeSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  /// One of 'normal', 'conditional', 'silent' — null means the seller hasn't
  /// picked one yet, so no radio is shown selected.
  final String? value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AcAuctionModeOption(
          title: l.auctionModeNormalTitle,
          subtitle: l.auctionModeNormalDesc,
          selected: value == 'normal',
          onTap: () => onChanged('normal'),
        ),
        const SizedBox(height: 8),
        _AcAuctionModeOption(
          title: l.auctionModeConditionalTitle,
          subtitle: l.auctionModeConditionalDesc,
          selected: value == 'conditional',
          onTap: () => onChanged('conditional'),
        ),
        const SizedBox(height: 8),
        _AcAuctionModeOption(
          title: l.auctionModeSilentTitle,
          subtitle: l.auctionModeSilentDesc,
          selected: value == 'silent',
          onTap: () => onChanged('silent'),
        ),
      ],
    );
  }
}

class _AcAuctionModeOption extends StatelessWidget {
  const _AcAuctionModeOption({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 20,
              color: selected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Raffle prize selector (السحب الإلكتروني بعد المزاد, spec §3.5) ────────────

class AcRafflePrizeSelector extends StatelessWidget {
  const AcRafflePrizeSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final String? selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // Cashback ('cashback_last_win') deliberately removed — it paid out
    // through the internal balance ledger, which has no real payout
    // mechanism (no in-app payment gateway).
    final options = [
      ('discount_next_auction', l.rafflePrizeDiscountNextAuction, Icons.sell_outlined),
    ];
    return Column(
      children: options.map((o) {
        final isSelected = selected == o.$1;
        return GestureDetector(
          onTap: () => onChanged(o.$1),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primaryLight : AppColors.pageBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.border,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  o.$3,
                  size: 18,
                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        o.$2,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected ? AppColors.primary : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l.rafflePrizeDiscountGiftNote,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.gold,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  const Icon(Icons.check_circle_rounded, size: 18, color: AppColors.primary),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Auction bird chip ──────────────────────────────────────────────────────────

class AcBirdChip extends StatelessWidget {
  const AcBirdChip({super.key, required this.bird});

  final AuctionBirdDraft bird;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final genderLabel = bird.gender == 'male'
        ? l.male
        : bird.gender == 'female'
        ? l.female
        : l.notSpecified;
    final thumbnail = bird.localImageFiles.isNotEmpty
        ? bird.localImageFiles.first
        : null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.primaryLight,
            backgroundImage: thumbnail != null ? FileImage(thumbnail) : null,
            child: thumbnail == null
                ? Text(
                    bird.name.isNotEmpty ? bird.name[0].toUpperCase() : '?',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bird.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  bird.ringNumber,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
          Text(
            genderLabel,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Payment methods section ────────────────────────────────────────────────────

class AcPaymentMethodsSection extends StatefulWidget {
  const AcPaymentMethodsSection({
    super.key,
    required this.onChanged,
    this.depositDeadline,
    this.onDeadlineChanged,
  });

  final ValueChanged<Map<String, String>> onChanged;
  // DEPRECATED — the post-win deposit window is fixed (60 minutes); kept only
  // for backwards compatibility. Omit to hide the deadline picker.
  final DateTime? depositDeadline;
  final ValueChanged<DateTime?>? onDeadlineChanged;

  @override
  State<AcPaymentMethodsSection> createState() =>
      _AcPaymentMethodsSectionState();
}

class _AcPaymentMethodsSectionState extends State<AcPaymentMethodsSection> {
  bool _bankEnabled = false;
  bool _instapayEnabled = false;
  bool _cashWalletEnabled = false;
  String _cashWalletOperator = 'vodafone';

  final _bankCtrl = TextEditingController();
  final _instapayCtrl = TextEditingController();
  final _walletCtrl = TextEditingController();

  // Methods for sellers outside Egypt (InstaPay / cash wallet are Egypt-only).
  static const _internationalKeys = ['paypal', 'western_union', 'usdt'];
  final Map<String, bool> _intlEnabled = {
    for (final k in _internationalKeys) k: false,
  };
  final Map<String, TextEditingController> _intlCtrl = {
    for (final k in _internationalKeys) k: TextEditingController(),
  };

  @override
  void dispose() {
    _bankCtrl.dispose();
    _instapayCtrl.dispose();
    _walletCtrl.dispose();
    for (final c in _intlCtrl.values) {
      c.dispose();
    }
    super.dispose();
  }

  Map<String, String> _buildMap() {
    final map = <String, String>{};
    if (_bankEnabled && _bankCtrl.text.trim().isNotEmpty) {
      map['bank_transfer'] = _bankCtrl.text.trim();
    }
    if (_instapayEnabled && _instapayCtrl.text.trim().isNotEmpty) {
      map['instapay'] = _instapayCtrl.text.trim();
    }
    if (_cashWalletEnabled && _walletCtrl.text.trim().isNotEmpty) {
      map['cash_wallet'] = '${_walletCtrl.text.trim()} ($_cashWalletOperator)';
    }
    for (final key in _internationalKeys) {
      final text = _intlCtrl[key]!.text.trim();
      if (_intlEnabled[key]! && text.isNotEmpty) map[key] = text;
    }
    return map;
  }

  void _notify() => widget.onChanged(_buildMap());

  Future<void> _pickDeadline() async {
    final date = await showDatePicker(
      context: context,
      initialDate:
          widget.depositDeadline ?? DateTime.now().add(const Duration(days: 3)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        widget.depositDeadline ?? DateTime.now(),
      ),
      // Open into keyboard entry by default, forced 12-hour + AM/PM. See
      // acPickDateTime for why.
      initialEntryMode: TimePickerEntryMode.input,
      // Clamp text scale AND ignore keyboard insets: TimePickerEntryMode.input
      // lays out its fields in a frame with a hard-coded 216px minimum height
      // (see Flutter's TimePickerDialog), while the height actually available
      // to it shrinks by the on-screen keyboard (which .input opens
      // automatically). On shorter screens that gap goes negative and Flutter
      // throws a non-normalized BoxConstraints assertion. Zeroing viewInsets
      // stops the keyboard from eating into the dialog's available height;
      // the text scale clamp guards the same frame against oversized fonts.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          alwaysUse24HourFormat: false,
          textScaler: MediaQuery.textScalerOf(
            context,
          ).clamp(maxScaleFactor: 1.2),
          viewInsets: EdgeInsets.zero,
        ),
        child: child!,
      ),
    );
    if (time == null || !mounted) return;
    widget.onDeadlineChanged?.call(
      DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }

  String _fmtDt(DateTime dt) =>
      '${dt.day}/${dt.month}/${dt.year}  ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final isEgypt = usesEgyptPaymentRails(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Bank transfer
        _MethodToggle(
          label: l.paymentMethodBankTransfer,
          icon: Icons.account_balance_rounded,
          enabled: _bankEnabled,
          onToggle: (v) => setState(() {
            _bankEnabled = v;
            _notify();
          }),
        ),
        if (_bankEnabled) ...[
          const SizedBox(height: 8),
          _MethodInput(
            controller: _bankCtrl,
            hint: AppLocalizations.of(context).rqmAlaybanAwAlhsab,
            onChanged: (_) => _notify(),
          ),
          const SizedBox(height: 12),
        ] else
          const SizedBox(height: 12),

        if (isEgypt) ...[
        // InstaPay
          _MethodToggle(
            label: AppLocalizations.of(context).instaBay,
            icon: Icons.flash_on_rounded,
            enabled: _instapayEnabled,
            onToggle: (v) => setState(() {
              _instapayEnabled = v;
              _notify();
            }),
          ),
          if (_instapayEnabled) ...[
            const SizedBox(height: 8),
            _MethodInput(
              controller: _instapayCtrl,
              hint: l.phoneNumber,
              onChanged: (_) => _notify(),
            ),
            const SizedBox(height: 12),
          ] else
            const SizedBox(height: 12),

          // Cash wallet
          _MethodToggle(
            label: AppLocalizations.of(context).save6,
            icon: Icons.wallet_rounded,
            enabled: _cashWalletEnabled,
            onToggle: (v) => setState(() {
              _cashWalletEnabled = v;
              _notify();
            }),
          ),
          if (_cashWalletEnabled) ...[
            const SizedBox(height: 8),
            _MethodInput(
              controller: _walletCtrl,
              hint: AppLocalizations.of(context).save7,
              onChanged: (_) => _notify(),
            ),
            const SizedBox(height: 8),
            _OperatorPicker(
              value: _cashWalletOperator,
              onChanged: (v) => setState(() {
                _cashWalletOperator = v;
                _notify();
              }),
            ),
            const SizedBox(height: 12),
          ] else
            const SizedBox(height: 12),
        ] else ...[
          for (final key in _internationalKeys) ...[
            _MethodToggle(
              label: paymentMethodLabel(key, l),
              icon: key == 'usdt'
                  ? Icons.currency_bitcoin_rounded
                  : Icons.public_rounded,
              enabled: _intlEnabled[key]!,
              onToggle: (v) => setState(() {
                _intlEnabled[key] = v;
                _notify();
              }),
            ),
            if (_intlEnabled[key]!) ...[
              const SizedBox(height: 8),
              _MethodInput(
                controller: _intlCtrl[key]!,
                hint: l.paymentMethodAccountDetails,
                onChanged: (_) => _notify(),
              ),
              const SizedBox(height: 12),
            ] else
              const SizedBox(height: 12),
          ],
        ],

        // Deposit deadline (deprecated — hidden unless a handler is passed)
        if (widget.onDeadlineChanged != null) ...[
          AcFieldLabel(AppLocalizations.of(context).mwadSdadAlwdyaa),
          AcDateButton(
            value: widget.depositDeadline != null
                ? _fmtDt(widget.depositDeadline!)
                : null,
            hint: AppLocalizations.of(context).no71,
            onTap: _pickDeadline,
          ),
        ],
      ],
    );
  }
}

// ── Conditional auction: deposit tiers (عربون) ───────────────────────────────

/// Fixed tier mapping per the client spec: payment period → deposit percent.
const Map<int, int> acDepositTierPercent = {7: 30, 14: 40, 30: 50};

/// Single-select for the one deposit tier the seller commits to for this
/// auction. The buyer never chooses a tier — they only choose regular vs.
/// conditional bidding — so exactly one tier must be picked here.
class AcDepositTiersSelector extends StatelessWidget {
  const AcDepositTiersSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AcFieldLabel(AppLocalizations.of(context).mdaSdadAlarbwn),
        Text(
          AppLocalizations.of(context).migratedText057,
          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: acDepositTierPercent.entries.map((entry) {
            final isSelected = selected.contains(entry.key);
            return GestureDetector(
              onTap: () => onChanged({entry.key}),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      localizedText(
                        ar: '${entry.key} يوم',
                        en: '${entry.key} day',
                      ),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      localizedText(
                        ar: 'عربون ${entry.value}%',
                        en: 'A deposit ${entry.value}%',
                      ),
                      style: TextStyle(
                        fontSize: 11,
                        color: isSelected
                            ? Colors.white70
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

/// Seller pre-sets what happens if the winner doesn't pay the deposit
/// within 60 minutes: reopen the auction (6h) or award the second bidder.
class AcFailurePolicySelector extends StatelessWidget {
  const AcFailurePolicySelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String? value; // 'reopen' | 'second_bidder'
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AcFieldLabel(AppLocalizations.of(context).no72),
        const SizedBox(height: 8),
        _PolicyOption(
          label: AppLocalizations.of(context).auction36,
          selected: value == 'reopen',
          onTap: () => onChanged('reopen'),
        ),
        const SizedBox(height: 8),
        _PolicyOption(
          label: AppLocalizations.of(context).previous3,
          selected: value == 'second_bidder',
          onTap: () => onChanged('second_bidder'),
        ),
      ],
    );
  }
}

class _PolicyOption extends StatelessWidget {
  const _PolicyOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 20,
              color: selected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MethodToggle extends StatelessWidget {
  const _MethodToggle({
    required this.label,
    required this.icon,
    required this.enabled,
    required this.onToggle,
  });

  final String label;
  final IconData icon;
  final bool enabled;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Switch(
          value: enabled,
          onChanged: onToggle,
          activeThumbColor: AppColors.primary,
        ),
      ],
    );
  }
}

class _MethodInput extends StatelessWidget {
  const _MethodInput({
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 13),
        filled: true,
        fillColor: AppColors.pageBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _OperatorPicker extends StatelessWidget {
  const _OperatorPicker({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final operators = [
      ('vodafone', l.fwdafwn),
      ('etisalat', l.no73),
      ('orange', l.awrnj),
      ('we', 'WE'),
    ];
    return Wrap(
      spacing: 8,
      children: operators.map((op) {
        final selected = value == op.$1;
        return GestureDetector(
          onTap: () => onChanged(op.$1),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.primaryLight
                  : AppColors.pageBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Text(
              op.$2,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Package selector ───────────────────────────────────────────────────────────

class AcPackageSelector extends StatefulWidget {
  const AcPackageSelector({
    super.key,
    required this.selectedId,
    required this.onSelected,
    this.useFreeCredit = false,
    this.onFreeCreditChanged,
  });

  final int? selectedId;
  final ValueChanged<int?> onSelected;

  /// Whether the seller has chosen to redeem a Lucky-Wheel-granted free
  /// auction credit instead of a package. When true, the caller must send
  /// a null `seller_package_id` — the backend auto-detects and consumes an
  /// available credit whenever it's omitted.
  final bool useFreeCredit;
  final ValueChanged<bool>? onFreeCreditChanged;

  @override
  State<AcPackageSelector> createState() => _AcPackageSelectorState();
}

class _AcPackageSelectorState extends State<AcPackageSelector> {
  late final Future<(List<ActiveSellerPackageModel>, int)> _future;

  @override
  void initState() {
    super.initState();
    _future = Future.wait([
      sl<SubscriptionPackagesRemoteDataSource>().fetchActivePackages(),
      sl<AuctionsRemoteDataSource>().getFreeAuctionCreditCount(),
    ]).then((results) {
      final packages = results[0] as List<ActiveSellerPackageModel>;
      final creditCount = results[1] as int;
      // Auto-select only when there's exactly one option overall — a
      // single package and no credit to choose between.
      if (packages.length == 1 && creditCount == 0 && mounted) {
        widget.onSelected(packages.first.id);
      } else if (packages.isEmpty && creditCount > 0 && mounted) {
        widget.onFreeCreditChanged?.call(true);
      }
      return (packages, creditCount);
    });
  }

  Widget _freeCreditTile(AppLocalizations l, {required bool selectable}) {
    final selected = widget.useFreeCredit;
    final tile = Container(
      margin: selectable ? const EdgeInsets.only(bottom: 8) : null,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: selected ? AppColors.primaryLight : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Icon(
            selectable
                ? (selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded)
                : Icons.card_giftcard_rounded,
            color: selected ? AppColors.primary : AppColors.textHint,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.freeAuctionCreditOptionLabel,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  l.freeAuctionCreditOptionDesc,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (!selectable) return tile;
    return GestureDetector(
      onTap: () => widget.onFreeCreditChanged?.call(true),
      child: tile,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return FutureBuilder<(List<ActiveSellerPackageModel>, int)>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 40,
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator.adaptive(strokeWidth: 2),
              ),
            ),
          );
        }
        final packages = snap.data?.$1 ?? [];
        final creditCount = snap.data?.$2 ?? 0;
        final hasCredit = creditCount > 0;

        if (packages.isEmpty && !hasCredit) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.orangeLight,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.orange.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.orange,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l.noActivePackageWarning,
                    style: const TextStyle(
                      color: AppColors.orange,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => PackagesPage()),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.orange,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Text(
                    l.subscribe,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          );
        }
        if (packages.isEmpty && hasCredit) {
          // Single option overall — already auto-selected in initState.
          return _freeCreditTile(l, selectable: false);
        }
        if (packages.length == 1 && !hasCredit) {
          final p = packages.first;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_rounded,
                  color: AppColors.primary,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.package.localizedName,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        l.packagePointsInfo(p.remainingPoints, p.auctionCost),
                        style: TextStyle(
                          color: AppColors.primary.withValues(alpha: 0.8),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        // 2+ total options (packages and/or the free-credit tile) — a real
        // choice, rendered as a radio list.
        return Column(
          children: [
            if (hasCredit) _freeCreditTile(l, selectable: true),
            for (final p in packages)
              GestureDetector(
                onTap: () => widget.onSelected(p.id),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: widget.selectedId == p.id && !widget.useFreeCredit
                        ? AppColors.primaryLight
                        : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: widget.selectedId == p.id && !widget.useFreeCredit
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        widget.selectedId == p.id && !widget.useFreeCredit
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: widget.selectedId == p.id && !widget.useFreeCredit
                            ? AppColors.primary
                            : AppColors.textHint,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.package.localizedName,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              l.packagePointsInfo(
                                p.remainingPoints,
                                p.auctionCost,
                              ),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ── Bottom bar ─────────────────────────────────────────────────────────────────

class AcBottomBar extends StatelessWidget {
  const AcBottomBar({
    super.key,
    required this.isLoading,
    required this.onNext,
    this.isLastStep = false,
  });

  final bool isLoading;
  final VoidCallback? onNext;
  final bool isLastStep;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: isLoading ? null : onNext,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 0,
          ),
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : Text(
                  isLastStep ? l.createAuction : l.nextArrow,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    );
  }
}

// ── Helpers ────────────────────────────────────────────────────────────────────

String acFmtDt(DateTime dt) =>
    '${dt.day}/${dt.month}/${dt.year}  ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

Future<DateTime?> acPickDateTime(
  BuildContext context,
  DateTime? initial, {
  bool isStartTime = false,
}) async {
  final now = DateTime.now();
  // Start times must land at or after the top of the NEXT hour — this
  // blocks both past times and the remainder of the current hour (e.g.
  // at 14:23, the earliest pickable start is 15:00), since an auction
  // starting "in 4 minutes" isn't a usable lead time. End times only
  // need to be strictly after now.
  final minAllowed = isStartTime
      ? DateTime(now.year, now.month, now.day, now.hour + 1)
      : now;

  // Shared by both pickers so the time picker never pre-fills a moment
  // that's already earlier than what's actually selectable (e.g. seeding
  // it with "now" when the earliest allowed start is the top of next
  // hour) — that mismatch let a seller submit the date/time pickers'
  // own suggested values and still get rejected as "in the past".
  final clampedInitial = (initial != null && initial.isAfter(minAllowed))
      ? initial
      : minAllowed;

  final date = await showDatePicker(
    context: context,
    initialDate: clampedInitial,
    firstDate: DateTime(minAllowed.year, minAllowed.month, minAllowed.day),
    lastDate: DateTime.now().add(const Duration(days: 365)),
  );
  if (date == null || !context.mounted) return null;
  // A swipe-to-scroll wheel (PpTimePicker) instead of Flutter's Material
  // showTimePicker — see PpTimePicker's doc comment for why: its keyboard
  // entry mode can freeze the dialog on some devices via a real Flutter
  // framework bug, and a wheel is a more familiar interaction for our
  // users than tapping a clock face anyway.
  final time = await PpTimePicker.show(context, initialTime: clampedInitial);
  if (time == null || !context.mounted) return null;
  final combined =
      DateTime(date.year, date.month, date.day, time.hour, time.minute);
  // showDatePicker only blocks past DATES — picking today plus an
  // earlier (or, for start times, current-hour) time-of-day still
  // yields a disallowed instant, which the picker itself never flags.
  // Reject it here instead of letting it surface later as a confusing
  // submit-time validation error.
  final rejected =
      isStartTime ? combined.isBefore(minAllowed) : !combined.isAfter(now);
  if (rejected) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isStartTime
              ? AppLocalizations.of(context).auctionStartHourInPastError
              : AppLocalizations.of(context).migratedText021,
        ),
      ),
    );
    return null;
  }
  return combined;
}

// ── Auction created success modal ──────────────────────────────────────────────

void showAuctionCreatedModal(BuildContext context) {
  showDialog<void>(
    context: context,
    useRootNavigator: false,
    barrierDismissible: false,
    builder: (_) => const _AuctionCreatedDialog(),
  );
}

class _AuctionCreatedDialog extends StatelessWidget {
  const _AuctionCreatedDialog();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: AppColors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 46,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l.migratedText058,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l.migratedText059,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  context.go(AppRoutes.home);
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  l.migratedText060,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
