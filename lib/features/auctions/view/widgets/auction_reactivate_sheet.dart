import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../viewmodel/auctions_bloc.dart';
import 'auction_create_widgets.dart';

/// Lets the owner relist a closed/cancelled, zero-bid auction under a fresh
/// future start/end window. Only ever offered when the auction is actually
/// eligible — callers must gate on that before invoking this.
Future<void> showReactivateAuctionSheet(
  BuildContext context, {
  required int auctionId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => BlocProvider.value(
      value: context.read<AuctionsBloc>(),
      child: _ReactivateAuctionSheetContent(auctionId: auctionId),
    ),
  );
}

class _ReactivateAuctionSheetContent extends StatefulWidget {
  final int auctionId;
  const _ReactivateAuctionSheetContent({required this.auctionId});

  @override
  State<_ReactivateAuctionSheetContent> createState() =>
      _ReactivateAuctionSheetContentState();
}

class _ReactivateAuctionSheetContentState
    extends State<_ReactivateAuctionSheetContent> {
  DateTime? _startTime;
  DateTime? _endTime;

  void _submit(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (_startTime == null || _endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l.migratedText020)),
      );
      return;
    }
    if (!_endTime!.isAfter(_startTime!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l.migratedText022)),
      );
      return;
    }
    context.read<AuctionsBloc>().add(AuctionReactivateRequested(
          auctionId: widget.auctionId,
          startTime: _startTime!,
          endTime: _endTime!,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocConsumer<AuctionsBloc, AuctionsState>(
      listenWhen: (p, c) =>
          (p.isReactivating && !c.isReactivating) ||
          (c.reactivateError != null && c.reactivateError != p.reactivateError),
      listener: (context, state) {
        if (!state.isReactivating && state.reactivateError == null) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l.auctionReactivatedSuccess),
              backgroundColor: AppColors.success,
            ),
          );
        } else if (state.reactivateError != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.reactivateError!),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  l.reactivateAuction,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.reactivateAuctionHint,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                AcFieldLabel(l.wqtAlbdaya),
                AcDateButton(
                  hint: l.akhtrWqtAlbdaya,
                  value: _startTime != null ? acFmtDt(_startTime!) : null,
                  onTap: () async {
                    final picked = await acPickDateTime(
                        context, _startTime,
                        isStartTime: true);
                    if (picked != null) setState(() => _startTime = picked);
                  },
                ),
                const SizedBox(height: 12),
                AcFieldLabel(l.wqtAlnhaya),
                AcDateButton(
                  hint: l.akhtrWqtAlnhaya,
                  value: _endTime != null ? acFmtDt(_endTime!) : null,
                  onTap: () async {
                    final picked = await acPickDateTime(context, _endTime);
                    if (picked != null) setState(() => _endTime = picked);
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: state.isReactivating
                        ? null
                        : () => _submit(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: state.isReactivating
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : Text(
                            l.reactivateAuction,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold),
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
