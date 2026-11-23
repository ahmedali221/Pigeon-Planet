import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/viewmodel/auth_bloc.dart';
import '../../model/profile_model.dart';
import '../../viewmodel/loft_account_switcher_cubit.dart';

/// Current Loft name with prev/next chevrons, so an account linked to more
/// than one Loft — the Customer profile and/or one or more Seller rooms;
/// `ProfileModel.loftName` is set for both types — can step between them
/// without leaving the current screen.
///
/// Visual pattern is copied from the only existing dual-arrow stepper in
/// the app, the points-history pagination bar (`_PaginationBar` in
/// points_history_page.dart), but with the chevrons swapped so each one
/// points outward: `chevron_left_rounded` steps back,
/// `chevron_right_rounded` steps forward, in that code order flanking a
/// center label. Row children are left in that logical order — never
/// wrapped in a manual `Directionality` — so the app's normal ambient RTL
/// mirroring lands each arrow on its conventional side in both locales,
/// exactly like the pattern being copied.
///
/// The arrows are hidden (not just disabled) when there's only one linked
/// Loft — nothing to step to, so showing a stepper would be misleading.
class LoftAccountSwitcherBar extends StatelessWidget {
  const LoftAccountSwitcherBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: sl<LoftAccountSwitcherCubit>(),
      child: const _LoftAccountSwitcherBarView(),
    );
  }
}

class _LoftAccountSwitcherBarView extends StatelessWidget {
  const _LoftAccountSwitcherBarView();

  // The customer profile and a seller room often share the same loft name,
  // so the role is appended — otherwise a switch looks like nothing changed.
  static String _labelFor(BuildContext context, ProfileModel account) {
    final l = AppLocalizations.of(context);
    final name = (account.loftName?.trim().isNotEmpty ?? false)
        ? account.loftName!.trim()
        : account.displayName;
    final role = account.isSeller ? l.sellerRole : l.buyerRole;
    return '$name · $role';
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoftAccountSwitcherCubit, LoftSwitcherState>(
      // Only the arrow-driven step: both indices already resolved (skips
      // the initial -1 -> N load) and the account list didn't just change
      // size (skips refresh() picking up a newly created/deleted room).
      listenWhen: (prev, curr) =>
          prev.currentIndex != -1 &&
          curr.currentIndex != -1 &&
          prev.currentIndex != curr.currentIndex &&
          prev.accounts.length == curr.accounts.length,
      listener: (context, switcherState) {
        final account = switcherState.currentAccount;
        if (account == null) return;
        final name = _labelFor(context, account);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).switchedToLoft(name)),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      },
      builder: (context, switcherState) {
        final current = switcherState.currentAccount;
        if (current == null) {
          // Still loading, or a signed-in session with neither a Customer
          // nor a Seller profile at all (e.g. managers — out of scope).
          return const SizedBox.shrink();
        }
        final name = _labelFor(context, current);

        return BlocBuilder<AuthBloc, AuthState>(
          buildWhen: (p, c) => p.runtimeType != c.runtimeType,
          builder: (context, authState) {
            final isSwitching = authState is AuthSwitchingProfile;
            final canStep = switcherState.canSwitch && !isSwitching;
            final cubit = context.read<LoftAccountSwitcherCubit>();

            return Container(
              margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  if (switcherState.canSwitch)
                    IconButton(
                      icon: const Icon(Icons.chevron_left_rounded),
                      color: canStep ? AppColors.primary : AppColors.textHint,
                      onPressed: canStep ? cubit.previous : null,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                    ),
                  Expanded(
                    child: Center(
                      child: isSwitching
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              name,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: AppColors.textPrimary,
                              ),
                            ),
                    ),
                  ),
                  if (switcherState.canSwitch)
                    IconButton(
                      icon: const Icon(Icons.chevron_right_rounded),
                      color: canStep ? AppColors.primary : AppColors.textHint,
                      onPressed: canStep ? cubit.next : null,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
