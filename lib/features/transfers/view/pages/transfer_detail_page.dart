import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../model/ownership_transfer_model.dart';
import '../widgets/transfer_widgets.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

class TransferDetailPage extends StatelessWidget {
  final OwnershipTransferModel transfer;
  const TransferDetailPage({super.key, required this.transfer});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(title: AppLocalizations.of(context).tfasylAlnql(transfer.id)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _HeaderCard(transfer: transfer),
          const SizedBox(height: 14),
          _PartiesCard(transfer: transfer),
          const SizedBox(height: 14),
          _DetailsCard(transfer: transfer),
          if (transfer.note?.isNotEmpty == true) ...[
            const SizedBox(height: 14),
            _NoteCard(note: transfer.note!),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final OwnershipTransferModel transfer;
  const _HeaderCard({required this.transfer});

  @override
  Widget build(BuildContext context) {
    final color = transferTypeColor(transfer.transferType);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.flutter_dash_rounded, color: color, size: 30),
          ),
          const SizedBox(height: 12),
          Text(
            transfer.assetTitle.isNotEmpty
                ? transfer.assetTitle
                : AppLocalizations.of(
                    context,
                  ).birdNumber(
                    transfer.assetId ?? transfer.auctionBirdId ?? '-',
                  ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          TransferTypeBadge(label: transfer.typeLabel, color: color),
        ],
      ),
    );
  }
}

class _PartiesCard extends StatelessWidget {
  final OwnershipTransferModel transfer;
  const _PartiesCard({required this.transfer});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: TransferProfileChip(
              name: transfer.fromProfile?.displayName ?? AppLocalizations.of(context).malkAsly,
              icon: Icons.person_outline_rounded,
              color: AppColors.textSecondary,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Icon(
              Icons.arrow_back_rounded,
              size: 20,
              color: AppColors.textHint,
            ),
          ),
          Expanded(
            child: TransferProfileChip(
              name: transfer.toProfile.displayName,
              icon: Icons.person_rounded,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsCard extends StatelessWidget {
  final OwnershipTransferModel transfer;
  const _DetailsCard({required this.transfer});

  @override
  Widget build(BuildContext context) {
    final d = transfer.createdAt.toLocal();
    final formattedDate =
        '${d.year}/${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')} '
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _Row(
            icon: Icons.tag_rounded,
            label: AppLocalizations.of(context).rqmAlnql,
            value: '#${transfer.id}',
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          _Row(
            icon: Icons.swap_horiz_rounded,
            label: AppLocalizations.of(context).nwaAlnql,
            value: transfer.typeLabel,
          ),
          if (transfer.assetId != null) ...[
            const Divider(height: 1, indent: 16, endIndent: 16),
            _Row(
              icon: Icons.inventory_2_outlined,
              label: AppLocalizations.of(context).rqmAlasl,
              value: '#${transfer.assetId}',
            ),
          ],
          if (transfer.auctionBirdId != null) ...[
            const Divider(height: 1, indent: 16, endIndent: 16),
            _Row(
              icon: Icons.gavel_rounded,
              label: AppLocalizations.of(context).auction41,
              value: '#${transfer.auctionBirdId}',
            ),
          ],
          if (transfer.fromProfile?.phone != null) ...[
            const Divider(height: 1, indent: 16, endIndent: 16),
            _Row(
              icon: Icons.phone_outlined,
              label: AppLocalizations.of(context).hatfAlmrsl,
              value: transfer.fromProfile!.phone!,
            ),
          ],
          const Divider(height: 1, indent: 16, endIndent: 16),
          _Row(
            icon: Icons.phone_android_outlined,
            label: AppLocalizations.of(context).hatfAlmstlm,
            value: transfer.toProfile.phone ?? '-',
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          _Row(
            icon: Icons.calendar_today_outlined,
            label: AppLocalizations.of(context).tarykhAlnql,
            value: formattedDate,
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _Row({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 18),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  final String note;
  const _NoteCard({required this.note});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.badgeRequestNoteLabel,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            note,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
