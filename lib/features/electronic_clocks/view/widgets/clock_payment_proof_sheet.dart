import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/widgets/in_app_camera_page.dart';
import '../../model/electronic_clock_model.dart';
import '../../viewmodel/clocks_bloc.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

// ── Payment proof bottom sheet ────────────────────────────────────────────────

/// Order details collected before payment. The order is created only when
/// the buyer submits this sheet with a payment method + proof.
class ClockOrderDraft {
  final int clockId;
  final int quantity;
  final String note;
  final int? promotionGrantId;

  const ClockOrderDraft({
    required this.clockId,
    required this.quantity,
    this.note = '',
    this.promotionGrantId,
  });
}

class ClockPaymentProofSheet extends StatefulWidget {
  /// Existing order (resubmitting proof). Null when [draft] is set.
  final int? orderId;

  /// New order: created together with the chosen method + proof.
  final ClockOrderDraft? draft;
  final List<ClockPaymentMethodModel> paymentMethods;
  final VoidCallback onDone;

  const ClockPaymentProofSheet({
    super.key,
    this.orderId,
    this.draft,
    required this.paymentMethods,
    required this.onDone,
  }) : assert(orderId != null || draft != null);

  @override
  State<ClockPaymentProofSheet> createState() => _ClockPaymentProofSheetState();
}

class _ClockPaymentProofSheetState extends State<ClockPaymentProofSheet> {
  final _noteController = TextEditingController();
  ClockPaymentMethodModel? _selectedMethod;
  String? _imagePath;
  String? _uploadedUrl;
  bool _isUploading = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<bool> _ensurePermissionFor(ImageSource source) {
    return source == ImageSource.camera
        ? PermissionService.ensureCameraPermission(context)
        : PermissionService.ensureGalleryPermission(context);
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedOrNull;
    if (source == ImageSource.camera) {
      pickedOrNull = await captureFromCamera(context);
    } else {
      final granted = await _ensurePermissionFor(source);
      if (!granted || !mounted) return;
      pickedOrNull = await ImagePicker().pickImage(
        source: source,
        imageQuality: 85,
      );
    }
    if (pickedOrNull == null || !mounted) return;
    final picked = pickedOrNull;

    setState(() {
      _imagePath = picked.path;
      _uploadedUrl = null;
      _isUploading = true;
    });

    final url = await CloudinaryService.uploadPaymentProof(picked.path);

    if (!mounted) return;
    setState(() {
      _isUploading = false;
      _uploadedUrl = url;
    });

    if (url == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).pedigreePhotoUploadFailedError,
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showPickerOptions(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded),
              title: Text(AppLocalizations.of(context).takePhoto),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: Text(AppLocalizations.of(context).chooseFromGallery),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocConsumer<ClocksBloc, ClocksState>(
      listenWhen: (p, c) => p.orderStatus != c.orderStatus,
      listener: (context, state) {
        if (state.orderStatus == ClockOrderStatus.paid) {
          Navigator.of(context).pop();
          widget.onDone();
        } else if (state.orderStatus == ClockOrderStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? l.errorOccurred7),
              behavior: SnackBarBehavior.floating,
            ),
          );
          context.read<ClocksBloc>().add(ClocksOrderReset());
        }
      },
      buildWhen: (p, c) => p.orderStatus != c.orderStatus,
      builder: (context, state) {
        final isSubmitting = state.orderStatus == ClockOrderStatus.paying ||
            state.orderStatus == ClockOrderStatus.placing;
        final isBusy = isSubmitting || _isUploading;
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          // Scrollable so the sheet doesn't overflow when the keyboard opens
          // for the note field.
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l.paymentProofTitle,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.migratedText093,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),

                // ── Payment method selector ─────────────────────────────────────
                if (widget.paymentMethods.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.inputBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: AppColors.textHint),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l.migratedText094,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  Text(
                    l.migratedText095,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...widget.paymentMethods.map(
                    (method) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _PaymentMethodOption(
                        method: method,
                        isSelected: _selectedMethod?.id == method.id,
                        onTap: isBusy
                            ? null
                            : () => setState(() {
                                _selectedMethod =
                                    _selectedMethod?.id == method.id
                                    ? null
                                    : method;
                              }),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  AnimatedOpacity(
                    opacity: _selectedMethod == null ? 0.4 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: IgnorePointer(
                      ignoring: _selectedMethod == null,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Image picker area ────────────────────────────────
                          GestureDetector(
                            onTap: isBusy
                                ? null
                                : () => _showPickerOptions(context),
                            child: Container(
                              height: 140,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: AppColors.inputBg,
                                border: Border.all(
                                  color: _uploadedUrl != null
                                      ? AppColors.success
                                      : AppColors.border,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: _isUploading
                                  ? Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                          SizedBox(height: 8),
                                          Text(
                                            l.uploadingLabel,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : _imagePath != null
                                  ? Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            9,
                                          ),
                                          child: Image.file(
                                            File(_imagePath!),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        if (_uploadedUrl != null)
                                          Positioned(
                                            top: 8,
                                            left: 8,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: AppColors.success,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.check_circle,
                                                    color: Colors.white,
                                                    size: 14,
                                                  ),
                                                  SizedBox(width: 4),
                                                  Text(
                                                    l.migratedText096,
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 11,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        Positioned(
                                          bottom: 8,
                                          left: 8,
                                          child: GestureDetector(
                                            onTap: () =>
                                                _showPickerOptions(context),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.black54,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                l.change,
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  : Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.add_photo_alternate_outlined,
                                          size: 36,
                                          color: AppColors.textHint,
                                        ),
                                        SizedBox(height: 8),
                                        Text(
                                          l.migratedText097,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          l.migratedText098,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textHint,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          TextField(
                            controller: _noteController,
                            maxLines: 2,
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(context).no78,
                              hintStyle: const TextStyle(
                                color: AppColors.textHint,
                                fontSize: 13,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: AppColors.border,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: AppColors.border,
                                ),
                              ),
                              contentPadding: const EdgeInsets.all(12),
                            ),
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: (isBusy || widget.paymentMethods.isEmpty)
                        ? null
                        : () {
                            if (_selectedMethod == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l.migratedText099),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                              return;
                            }
                            if (_uploadedUrl == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l.migratedText100),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                              return;
                            }
                            final draft = widget.draft;
                            context.read<ClocksBloc>().add(
                              draft != null
                                  ? ClockOrderStarted(
                                      clockId: draft.clockId,
                                      quantity: draft.quantity,
                                      note: draft.note,
                                      promotionGrantId: draft.promotionGrantId,
                                      paymentMethodId: _selectedMethod!.id,
                                      proofUrl: _uploadedUrl!,
                                      paymentNote: _noteController.text.trim(),
                                    )
                                  : ClockPaymentSubmitted(
                                      orderId: widget.orderId!,
                                      proofUrl: _uploadedUrl!,
                                      paymentMethodId: _selectedMethod!.id,
                                      note: _noteController.text.trim(),
                                    ),
                            );
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.success,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            l.migratedText046,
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
        );
      },
    );
  }
}

class _PaymentMethodOption extends StatelessWidget {
  final ClockPaymentMethodModel method;
  final bool isSelected;
  final VoidCallback? onTap;

  const _PaymentMethodOption({
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  String _label(BuildContext context) {
    final l = AppLocalizations.of(context);
    return {
          'instapay': l.paymentMethodInstapay,
          'wallet_cash': l.paymentMethodCashWallet,
          'bank_account': l.hsabBnky,
        }[method.methodType] ??
        method.methodType;
  }

  void _copyDetails(BuildContext context) {
    Clipboard.setData(ClipboardData(text: method.details));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).migratedText101),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : AppColors.inputBg,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  color: isSelected ? AppColors.primary : AppColors.textHint,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _label(context),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            if (isSelected && method.details.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        method.details,
                        textAlign: TextAlign.start,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => _copyDetails(context),
                      borderRadius: BorderRadius.circular(6),
                      child: Padding(
                        padding: EdgeInsets.all(4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.copy_rounded,
                              size: 14,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 2),
                            Text(
                              l.copy,
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
