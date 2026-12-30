import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/referral_link_service.dart';
import '../../../../core/utils/legal_links.dart';
import '../../../../l10n/app_localizations.dart';
import '../../viewmodel/auth_bloc.dart';
import 'login_page.dart';
import 'register_personal_page.dart';
import 'register_provider_page.dart';

class AccountTypePage extends StatefulWidget {
  const AccountTypePage({super.key});

  @override
  State<AccountTypePage> createState() => _AccountTypePageState();
}

class _AccountTypePageState extends State<AccountTypePage> {
  @override
  void initState() {
    super.initState();
    // An invite link opened the app while signed out: go straight to the
    // sign-up form, where the code is already filled in.
    ReferralLinkService.pending.addListener(_openSignupForInvite);
    WidgetsBinding.instance.addPostFrameCallback((_) => _openSignupForInvite());
  }

  @override
  void dispose() {
    ReferralLinkService.pending.removeListener(_openSignupForInvite);
    super.dispose();
  }

  void _openSignupForInvite() {
    if (!mounted || ReferralLinkService.pending.value == null) return;
    // Only from this page itself — not while a form is already on top of it.
    if (ModalRoute.of(context)?.isCurrent != true) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RegisterPersonalPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          // ── Green Header ─────────────────────────────────────────────
          _Header(),

          // ── Body ─────────────────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: Column(
                children: [
                  // Welcome text
                  Text(
                    l.welcome,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l.chooseAccountType,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Personal account card
                  _AccountTypeCard(
                    title: l.personalAccount,
                    subtitle: l.personalAccountSub,
                    note: l.personalAccountLoftManagerNote,
                    icon: Icons.person_rounded,
                    accentColor: AppColors.primary,
                    bgColor: AppColors.primaryLight,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RegisterPersonalPage(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Service provider card
                  _AccountTypeCard(
                    title: l.sellerMode,
                    subtitle: l.serviceProviderSubtitle,
                    note: l.loftManagerSeparatePackageNote,
                    icon: Icons.work_rounded,
                    accentColor: AppColors.orange,
                    bgColor: AppColors.orangeLight,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RegisterProviderPage(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Divider with "or"
                  Row(
                    children: [
                      const Expanded(child: Divider(color: AppColors.divider)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          l.orText,
                          style: const TextStyle(
                            color: AppColors.textHint,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const Expanded(child: Divider(color: AppColors.divider)),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Text(
                    l.alreadyHaveAccount,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Login button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => LoginPage()),
                      ),
                      child: Text(l.login),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Browse without an account (App Store guideline 5.1.1(v))
                  const _GuestBrowseButton(),

                  const SizedBox(height: 28),

                  // Footer
                  _Footer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Browse as guest ───────────────────────────────────────────────────────
class _GuestBrowseButton extends StatefulWidget {
  const _GuestBrowseButton();

  @override
  State<_GuestBrowseButton> createState() => _GuestBrowseButtonState();
}

class _GuestBrowseButtonState extends State<_GuestBrowseButton> {
  bool _requested = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (_, state) => _requested && state is AuthFailure,
      listener: (context, state) {
        _requested = false;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text((state as AuthFailure).message)),
        );
      },
      buildWhen: (previous, current) =>
          (previous is AuthLoading) != (current is AuthLoading),
      builder: (context, state) {
        final loading = _requested && state is AuthLoading;
        return SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: loading
                ? null
                : () {
                    setState(() => _requested = true);
                    context.read<AuthBloc>().add(const AuthGuestLoginRequested());
                  },
            child: loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l.browseAsGuest),
          ),
        );
      },
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────
class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: topPadding + 24,
        bottom: 32,
        left: 24,
        right: 24,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.primaryDark, AppColors.primary],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        children: [
          Text(
            AppLocalizations.of(context).appName,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppLocalizations.of(context).appTagline,
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.85),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Account Type Card ─────────────────────────────────────────────────────
class _AccountTypeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? note;
  final IconData icon;
  final Color accentColor;
  final Color bgColor;
  final VoidCallback onTap;

  const _AccountTypeCard({
    required this.title,
    required this.subtitle,
    this.note,
    required this.icon,
    required this.accentColor,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (note != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      note!,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: accentColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(width: 14),

            // Icon box
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.white, size: 24),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Footer ────────────────────────────────────────────────────────────────
class _Footer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.verified_rounded,
              color: AppColors.primary,
              size: 16,
            ),
            const SizedBox(width: 6),
            Text(
              l.trustedPlatform,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            text: l.byProceedingYouAgree,
            style: const TextStyle(fontSize: 11, color: AppColors.textHint),
            children: [
              legalLinkSpan(
                text: l.termsLink,
                onTap: () => LegalLinks.openTerms(context),
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(text: l.andConnector),
              legalLinkSpan(
                text: l.privacyLink,
                onTap: () => LegalLinks.openPrivacy(context),
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
