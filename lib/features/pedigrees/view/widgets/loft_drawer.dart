import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../viewmodel/pedigree_birds_bloc.dart';
import '../../viewmodel/pedigree_birds_event.dart';
import '../pages/loft_filtered_birds_page.dart';
import '../pages/loft_medications_page.dart';
import '../../../transfers/view/pages/loft_addition_requests_page.dart';
import '../../../auth/viewmodel/auth_bloc.dart';
import '../../../subscriptions/view/pages/my_subscription_page.dart';
import '../../../profile/view/pages/profile_page.dart';
import '../../../profile/viewmodel/profile_bloc.dart';
import '../../../support/view/pages/support_page.dart';
import '../../../../l10n/app_localizations.dart';

class LoftDrawer extends StatelessWidget {
  const LoftDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _DrawerHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _LoftDrawerGroup(
                    icon: Icons.egg_outlined,
                    label: l.loftDrawerAllPigeons,
                    children: [
                      _LoftDrawerTile(
                        icon: Icons.inventory_2_outlined,
                        label: l.loftDrawerStock,
                        onTap: () => _openCategory(
                          context,
                          title: l.loftDrawerStock,
                          status: 'stock',
                        ),
                      ),
                      _LoftDrawerTile(
                        icon: Icons.flight_takeoff_rounded,
                        label: l.loftDrawerFlying,
                        onTap: () => _openCategory(
                          context,
                          title: l.loftDrawerFlying,
                          status: 'flying',
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 1),
                  _LoftDrawerGroup(
                    icon: Icons.favorite_border_rounded,
                    label: l.loftDrawerStatusSection,
                    children: [
                      _LoftDrawerTile(
                        icon: Icons.heart_broken_outlined,
                        label: l.loftDrawerDead,
                        onTap: () => _openCategory(
                          context,
                          title: l.loftDrawerDead,
                          status: 'dead',
                        ),
                      ),
                      _LoftDrawerTile(
                        icon: Icons.help_outline_rounded,
                        label: l.loftDrawerLost,
                        onTap: () => _openCategory(
                          context,
                          title: l.loftDrawerLost,
                          status: 'lost',
                        ),
                      ),
                      _LoftDrawerTile(
                        icon: Icons.sell_outlined,
                        label: l.loftDrawerSold,
                        onTap: () => _openCategory(
                          context,
                          title: l.loftDrawerSold,
                          status: 'sold',
                        ),
                      ),
                      _LoftDrawerTile(
                        icon: Icons.search_off_rounded,
                        label: l.loftDrawerLostOlr,
                        onTap: () => _openCategory(
                          context,
                          title: l.loftDrawerLostOlr,
                          status: 'lost_olr',
                        ),
                      ),
                      _LoftDrawerTile(
                        icon: Icons.emoji_events_outlined,
                        label: l.loftDrawerActiveRace,
                        onTap: () => _openCategory(
                          context,
                          title: l.loftDrawerActiveRace,
                          status: 'active_olr',
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 1),
                  _LoftDrawerTile(
                    icon: Icons.medication_outlined,
                    label: l.loftDrawerMedicationLog,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LoftMedicationsPage(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  _LoftDrawerTile(
                    icon: Icons.move_to_inbox_rounded,
                    label: l.loftAdditionRequestsTitle,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LoftAdditionRequestsPage(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  _LoftDrawerTile(
                    icon: Icons.person_outline_rounded,
                    label: l.loftDrawerProfile,
                    onTap: () {
                      final authState = context.read<AuthBloc>().state;
                      final profileType = _isSeller(authState)
                          ? 'Seller'
                          : 'Customer';
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BlocProvider(
                            create: (_) =>
                                sl<ProfileBloc>()
                                  ..add(ProfileStarted(profileType)),
                            child: ProfilePage(),
                          ),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  _LoftDrawerTile(
                    icon: Icons.workspace_premium_rounded,
                    label: l.loftDrawerPackages,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MySubscriptionPage(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  _LoftDrawerTile(
                    icon: Icons.headset_mic_outlined,
                    label: l.contactUs,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SupportPage()),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  _LogoutTile(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static bool _isSeller(AuthState state) {
    if (state is AuthSuccess) return state.user.isSeller;
    if (state is AuthSwitchingProfile) return state.user.isSeller;
    if (state is AuthProfileSwitchFailure) return state.user.isSeller;
    return false;
  }

  // MyBirdsPage's category tile counts come from its own PedigreeBirdsBloc
  // (read here since this drawer lives inside that page's BlocProvider).
  // LoftFilteredBirdsPage below uses a separate bloc instance for its
  // server-side status filtering, so edits made in there never reach this
  // one — reload it on return so the counts stay accurate.
  static void _openCategory(
    BuildContext context, {
    required String title,
    required String status,
  }) {
    final bloc = context.read<PedigreeBirdsBloc>();
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LoftFilteredBirdsPage(title: title, statusFilter: status),
      ),
    ).then((_) => bloc.add(const PedigreeBirdsRequested()));
  }
}

class _LogoutTile extends StatelessWidget {
  const _LogoutTile();

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(Icons.logout_rounded, color: Colors.red.shade400, size: 24),
      title: Text(
        AppLocalizations.of(context).logout,
        style: TextStyle(color: Colors.red.shade400),
      ),
      onTap: () {
        final authBloc = context.read<AuthBloc>();
        final l10n = AppLocalizations.of(context);
        Navigator.pop(context);
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.logout),
            content: Text(l10n.logoutConfirm),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  authBloc.add(AuthLogoutRequested());
                },
                child: Text(
                  AppLocalizations.of(context).logout,
                  style: TextStyle(color: Colors.red.shade400),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
      decoration: const BoxDecoration(color: AppColors.primary),
      child: SizedBox(
        height: 40,
        child: SvgPicture.asset('assets/brand/logo.svg', fit: BoxFit.contain),
      ),
    );
  }
}

class _LoftDrawerGroup extends StatelessWidget {
  final IconData icon;
  final String label;
  final List<Widget> children;

  const _LoftDrawerGroup({
    required this.icon,
    required this.label,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        leading: Icon(icon, color: AppColors.primary, size: 24),
        title: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        childrenPadding: const EdgeInsetsDirectional.only(start: 16),
        children: children,
      ),
    );
  }
}

class _LoftDrawerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _LoftDrawerTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textSecondary, size: 20),
      title: Text(label),
      onTap: onTap,
    );
  }
}
