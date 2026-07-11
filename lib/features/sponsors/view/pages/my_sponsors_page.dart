import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../model/seller_sponsor_model.dart';
import '../../viewmodel/seller_sponsors_bloc.dart';

import '../../../../l10n/app_localizations.dart';

class MySponsorsPage extends StatelessWidget {
  const MySponsorsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SellerSponsorsBloc>()..add(SellerSponsorsListLoaded()),
      child: const _MySponsorsView(),
    );
  }
}

class _MySponsorsView extends StatelessWidget {
  const _MySponsorsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<SellerSponsorsBloc, SellerSponsorsState>(
      listenWhen: (prev, curr) =>
          curr.errorMessage != null && curr.errorMessage != prev.errorMessage,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.errorMessage!),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(title: l10n.mySponsors),
          body: _buildBody(context, state, l10n),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    SellerSponsorsState state,
    AppLocalizations l10n,
  ) {
    if (state.status == SellerSponsorsStatus.loading ||
        state.status == SellerSponsorsStatus.initial) {
      return Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    if (state.status == SellerSponsorsStatus.error && state.sponsors.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: AppColors.error,
              ),
              const SizedBox(height: 16),
              Text(
                state.errorMessage ?? l10n.mySponsorsLoadError,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.read<SellerSponsorsBloc>().add(
                  SellerSponsorsListLoaded(),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                child: Text(
                  l10n.retry,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (state.sponsors.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.handshake_outlined,
                size: 52,
                color: AppColors.textHint,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.noSponsorsYet,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final allVisible = state.sponsors.every((sponsor) => sponsor.isVisible);
    final allHidden = state.sponsors.every((sponsor) => !sponsor.isVisible);
    final isUpdating = state.updatingIds.isNotEmpty;

    return Column(
      children: [
        _BulkVisibilityActions(
          selectAllLabel: l10n.selectAll,
          deselectAllLabel: l10n.deselectAll,
          canSelectAll: !allVisible && !isUpdating,
          canDeselectAll: !allHidden && !isUpdating,
        ),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async => context.read<SellerSponsorsBloc>().add(
              SellerSponsorsListLoaded(),
            ),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              itemCount: state.sponsors.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _SponsorVisibilityTile(
                sponsor: state.sponsors[i],
                isUpdating: state.updatingIds.contains(state.sponsors[i].id),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BulkVisibilityActions extends StatelessWidget {
  final String selectAllLabel;
  final String deselectAllLabel;
  final bool canSelectAll;
  final bool canDeselectAll;

  const _BulkVisibilityActions({
    required this.selectAllLabel,
    required this.deselectAllLabel,
    required this.canSelectAll,
    required this.canDeselectAll,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: canSelectAll
                  ? () => context.read<SellerSponsorsBloc>().add(
                      SellerSponsorsBulkVisibilityChanged(show: true),
                    )
                  : null,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(selectAllLabel),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton(
              onPressed: canDeselectAll
                  ? () => context.read<SellerSponsorsBloc>().add(
                      SellerSponsorsBulkVisibilityChanged(show: false),
                    )
                  : null,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(deselectAllLabel),
            ),
          ),
        ],
      ),
    );
  }
}

class _SponsorVisibilityTile extends StatelessWidget {
  final SellerSponsorModel sponsor;
  final bool isUpdating;

  const _SponsorVisibilityTile({
    required this.sponsor,
    required this.isUpdating,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: sponsor.image.isNotEmpty
                ? Image.network(
                    sponsor.image,
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _fallbackAvatar(),
                  )
                : _fallbackAvatar(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              sponsor.name,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          if (isUpdating)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            _VisibilityToggle(
              isVisible: sponsor.isVisible,
              showLabel: l10n.show,
              hideLabel: l10n.hide,
              onChanged: (show) => context.read<SellerSponsorsBloc>().add(
                SellerSponsorVisibilityToggled(
                  sponsorId: sponsor.id,
                  show: show,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _fallbackAvatar() {
    return Container(
      width: 52,
      height: 52,
      color: AppColors.primaryLight,
      alignment: Alignment.center,
      child: const Icon(
        Icons.handshake_outlined,
        color: AppColors.primary,
        size: 22,
      ),
    );
  }
}

class _VisibilityToggle extends StatelessWidget {
  final bool isVisible;
  final String showLabel;
  final String hideLabel;
  final ValueChanged<bool> onChanged;

  const _VisibilityToggle({
    required this.isVisible,
    required this.showLabel,
    required this.hideLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.inputBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ToggleButton(
            label: showLabel,
            selected: isVisible,
            onTap: () => onChanged(true),
          ),
          _ToggleButton(
            label: hideLabel,
            selected: !isVisible,
            onTap: () => onChanged(false),
          ),
        ],
      ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ToggleButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: selected ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
