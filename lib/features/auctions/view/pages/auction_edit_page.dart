import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../model/auction_model.dart';
import '../../viewmodel/auctions_bloc.dart';
import '../widgets/auction_create_widgets.dart';

class AuctionEditPage extends StatefulWidget {
  final AuctionModel auction;

  const AuctionEditPage({super.key, required this.auction});

  @override
  State<AuctionEditPage> createState() => _AuctionEditPageState();
}

class _AuctionEditPageState extends State<AuctionEditPage> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _tagsCtrl;
  final _formKey = GlobalKey<FormState>();

  late DateTime _startTime;
  late DateTime _endTime;
  // The start time can no longer be edited once the auction has already
  // started — locked against the original value, not whatever the user
  // may pick afterwards.
  late final bool _startTimeLocked;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.auction.title);
    _descCtrl = TextEditingController(text: widget.auction.description);
    _tagsCtrl = TextEditingController(text: widget.auction.tags ?? '');
    // Backend times are UTC; the date/time pickers below operate in the
    // device's own wall-clock time, so convert for editing — submission
    // converts back to UTC regardless of the DateTime's .isUtc flag.
    _startTime = widget.auction.startTime.toLocal();
    _endTime = widget.auction.endTime.toLocal();
    _startTimeLocked = widget.auction.startTime.isBefore(DateTime.now());
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _tagsCtrl.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    if (!_endTime.isAfter(_startTime)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).migratedText022)),
      );
      return;
    }
    if (!_startTimeLocked && !_startTime.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).migratedText021)),
      );
      return;
    }
    context.read<AuctionsBloc>().add(AuctionUpdateRequested(
          auctionId: widget.auction.id,
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          tags: _tagsCtrl.text.trim().isEmpty ? null : _tagsCtrl.text.trim(),
          startTime: _startTimeLocked ? null : _startTime,
          endTime: _endTime,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocConsumer<AuctionsBloc, AuctionsState>(
      listenWhen: (p, c) =>
          (p.isUpdating && !c.isUpdating) ||
          (c.updateError != null && c.updateError != p.updateError),
      listener: (context, state) {
        if (!state.isUpdating && state.updateError == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l.auctionUpdatedSuccess),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context);
        } else if (state.updateError != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.updateError!),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(
            title: l.editAuction,
            actions: [
              if (state.isUpdating)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  ),
                )
              else
                TextButton(
                  onPressed: () => _submit(context),
                  child: Text(l.save,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _FieldCard(
                  label: l.auctionTitleLabel,
                  child: TextFormField(
                    controller: _titleCtrl,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? l.auctionTitleRequired : null,
                    decoration: _inputDec(hint: l.auctionTitleHint),
                  ),
                ),
                const SizedBox(height: 12),
                _FieldCard(
                  label: l.description,
                  child: TextFormField(
                    controller: _descCtrl,
                    maxLines: 4,
                    decoration: _inputDec(hint: l.auctionDescHint),
                  ),
                ),
                const SizedBox(height: 12),
                _FieldCard(
                  label: l.tagsLabel,
                  child: TextFormField(
                    controller: _tagsCtrl,
                    decoration: _inputDec(hint: l.tagsHint),
                  ),
                ),
                const SizedBox(height: 12),
                AcSectionCard(
                  title: l.altwqyt4,
                  trailing: null,
                  children: [
                    AcFieldLabel(l.wqtAlbdaya),
                    Opacity(
                      opacity: _startTimeLocked ? 0.5 : 1,
                      child: IgnorePointer(
                        ignoring: _startTimeLocked,
                        child: AcDateButton(
                          hint: l.akhtrWqtAlbdaya,
                          value: acFmtDt(_startTime),
                          onTap: () async {
                            final picked = await acPickDateTime(
                                context, _startTime,
                                isStartTime: true);
                            if (picked != null) setState(() => _startTime = picked);
                          },
                        ),
                      ),
                    ),
                    if (_startTimeLocked) ...[
                      const SizedBox(height: 6),
                      Text(
                        l.auctionLockedAfterStartNote,
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                    const SizedBox(height: 12),
                    AcFieldLabel(l.wqtAlnhaya),
                    AcDateButton(
                      hint: l.akhtrWqtAlnhaya,
                      value: acFmtDt(_endTime),
                      onTap: () async {
                        final picked = await acPickDateTime(context, _endTime);
                        if (picked != null) setState(() => _endTime = picked);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    l.auctionEditNote,
                    style:
                        const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    l.auctionEditTeamOnlyNote,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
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

  InputDecoration _inputDec({required String hint}) => InputDecoration(
        hintText: hint,
        hintStyle:
            const TextStyle(fontSize: 14, color: AppColors.textHint),
        filled: true,
        fillColor: AppColors.pageBackground,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide:
                const BorderSide(color: AppColors.primary, width: 2)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide:
                const BorderSide(color: AppColors.error, width: 1.5)),
      );
}

class _FieldCard extends StatelessWidget {
  final String label;
  final Widget child;
  const _FieldCard({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
