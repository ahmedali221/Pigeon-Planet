import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/utils/auction_labels.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/file_source_sheet.dart';
import '../../../../core/widgets/local_datetime_text.dart';
import '../../../../core/widgets/price_text.dart';
import '../../model/auction_entry_deposit_model.dart';
import '../../model/auction_model.dart';
import '../../viewmodel/auction_entry_deposit_bloc.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

/// عربون الدخول — شرط مزايدة يظهر لكل العملاء على مزاد يتطلبه: المبلغ،
/// طرق الدفع، الموعد النهائي، وحالة طلب العميل الحالي (إن وُجد) مع إمكانية
/// تقديم/إعادة تقديم الطلب.
///
/// [myEntryDeposit] is passed explicitly (rather than read off [auction])
/// so the parent page can override it immediately after a successful submit,
/// without needing to re-fetch the whole auction.
class EntryDepositCard extends StatelessWidget {
  final AuctionModel auction;
  final AuctionEntryDepositModel? myEntryDeposit;
  final ValueChanged<AuctionEntryDepositModel> onSubmitted;

  const EntryDepositCard({
    super.key,
    required this.auction,
    required this.myEntryDeposit,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    if (!auction.requiresEntryDeposit) return const SizedBox.shrink();

    return BlocProvider<AuctionEntryDepositBloc>(
      create: (_) => sl<AuctionEntryDepositBloc>(),
      child: BlocListener<AuctionEntryDepositBloc, AuctionEntryDepositState>(
        listenWhen: (p, c) => p.isSubmitting && !c.isSubmitting,
        listener: (context, state) {
          if (state.submitError != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.submitError!),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
          } else if (state.submitted && state.lastSubmitted != null) {
            onSubmitted(state.lastSubmitted!);
          }
        },
        child: _EntryDepositBody(auction: auction, myEntryDeposit: myEntryDeposit),
      ),
    );
  }
}

class _EntryDepositBody extends StatelessWidget {
  final AuctionModel auction;
  final AuctionEntryDepositModel? myEntryDeposit;
  const _EntryDepositBody({required this.auction, required this.myEntryDeposit});

  Future<void> _openSubmitSheet(BuildContext context) async {
    final bloc = context.read<AuctionEntryDepositBloc>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: _EntryDepositSubmitSheet(auction: auction),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final myDeposit = myEntryDeposit;
    final (statusLabel, statusColor) = switch (myDeposit?.status) {
      'pending' => (AppLocalizations.of(context).awaitingSellerApproval, AppColors.orange),
      'approved' => (AppLocalizations.of(context).now5, AppColors.success),
      'rejected' => (AppLocalizations.of(context).mrfwd3, AppColors.error),
      _ => (null, AppColors.purple),
    };

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: BlocBuilder<AuctionEntryDepositBloc, AuctionEntryDepositState>(
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.verified_user_outlined, color: statusColor, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context).migratedText065,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (statusLabel != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border:
                            Border.all(color: statusColor.withValues(alpha: 0.35)),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context).entryDepositRequirement(
                  context.dualPriceString(
                    auction.entryDepositAmount ?? 0,
                    auction.currency,
                  ),
                ),
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              if (auction.entryDepositDeadline != null) ...[
                const SizedBox(height: 6),
                Builder(builder: (context) {
                  final deadline =
                      context.localDateTimeString(auction.entryDepositDeadline!);
                  return Text(
                    localizedText(
                      ar: 'آخر موعد لتقديم الطلب: $deadline',
                      en: 'Application deadline: $deadline',
                    ),
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  );
                }),
              ],
              if (auction.entryDepositPaymentMethods.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: auction.entryDepositPaymentMethods.keys
                      .map(
                        (method) => Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.payments_outlined,
                                size: 14, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(
                              paymentMethodLabel(method, AppLocalizations.of(context)),
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ],
              if (myDeposit != null && myDeposit.isRejected &&
                  myDeposit.rejectionReason.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  localizedText(ar: 'سبب الرفض: ${myDeposit.rejectionReason}', en: 'Reason for rejection: ${myDeposit.rejectionReason}'),
                  style: const TextStyle(fontSize: 12, color: AppColors.error),
                ),
              ],
              if (myDeposit == null || myDeposit.isRejected) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: state.isSubmitting
                        ? null
                        : () => _openSubmitSheet(context),
                    icon: state.isSubmitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.upload_file_rounded,
                            color: Colors.white, size: 18),
                    label: Text(
                      myDeposit == null ? AppLocalizations.of(context).tqdymTlbArbwnAldkhwl : AppLocalizations.of(context).iaadaTqdymAltlb,
                      style:
                          const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.purple,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _EntryDepositSubmitSheet extends StatefulWidget {
  final AuctionModel auction;
  const _EntryDepositSubmitSheet({required this.auction});

  @override
  State<_EntryDepositSubmitSheet> createState() =>
      _EntryDepositSubmitSheetState();
}

class _EntryDepositSubmitSheetState extends State<_EntryDepositSubmitSheet> {
  String? _selectedMethod;
  PlatformFile? _proofFile;

  @override
  void initState() {
    super.initState();
    if (widget.auction.entryDepositPaymentMethods.length == 1) {
      _selectedMethod = widget.auction.entryDepositPaymentMethods.keys.first;
    }
  }

  Future<void> _pickProof() async {
    final file = await FileSourceSheet.show(
      context,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (file != null) setState(() => _proofFile = file);
  }

  bool get _canSubmit => _selectedMethod != null && _proofFile != null;

  void _submit() {
    context.read<AuctionEntryDepositBloc>().add(
          EntryDepositSubmitRequested(
            auctionId: widget.auction.id,
            paymentMethod: _selectedMethod!,
            proofFile: _proofFile!,
          ),
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).tqdymTlbArbwnAldkhwl,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            localizedText(ar: 'المبلغ: ${context.dualPriceString(widget.auction.entryDepositAmount ?? 0, widget.auction.currency)}', en: 'Amount: ${context.dualPriceString(widget.auction.entryDepositAmount ?? 0, widget.auction.currency)}'),
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          Text(AppLocalizations.of(context).migratedText066,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          ...widget.auction.entryDepositPaymentMethods.entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _EntryDepositMethodOption(
                label: paymentMethodLabel(entry.key, AppLocalizations.of(context)),
                account: entry.value,
                selected: _selectedMethod == entry.key,
                onTap: () => setState(() => _selectedMethod = entry.key),
              ),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _pickProof,
            icon: const Icon(Icons.attach_file_rounded),
            label: Text(
              _proofFile == null ? AppLocalizations.of(context).irfaqIthbatAldfa : _proofFile!.name,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _canSubmit ? _submit : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.purple,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                AppLocalizations.of(context).submitRequestBtn,
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryDepositMethodOption extends StatelessWidget {
  const _EntryDepositMethodOption({
    required this.label,
    required this.account,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String account;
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    account,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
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
