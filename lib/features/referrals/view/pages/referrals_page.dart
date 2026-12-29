import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../viewmodel/referrals_bloc.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class ReferralsPage extends StatefulWidget {
  /// Invite code from a shared link, pre-filled in the redeem field.
  final String? initialCode;

  const ReferralsPage({super.key, this.initialCode});

  @override
  State<ReferralsPage> createState() => _ReferralsPageState();
}

class _ReferralsPageState extends State<ReferralsPage> {
  late final _redeemCtrl = TextEditingController(text: widget.initialCode);

  @override
  void initState() {
    super.initState();
    context.read<ReferralsBloc>().add(ReferralsCodeRequested());
  }

  @override
  void dispose() {
    _redeemCtrl.dispose();
    super.dispose();
  }

  void _redeem() {
    final code = _redeemCtrl.text.trim();
    if (code.isEmpty) return;
    context.read<ReferralsBloc>().add(ReferralsRedeemRequested(code));
    _redeemCtrl.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReferralsBloc, ReferralsState>(
      listenWhen: (p, c) =>
          c.redeemSuccess != p.redeemSuccess ||
          (c.errorMessage != p.errorMessage && c.errorMessage != null),
      listener: (context, state) {
        if (state.redeemSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).migratedText206),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(title: AppLocalizations.of(context).brnamjAlihala),
          body: ListView(
            padding: EdgeInsets.all(16),
            children: [
              _MyCodeCard(state: state),
              SizedBox(height: 16),
              _RedeemCard(
                controller: _redeemCtrl,
                isRedeeming: state.status == ReferralsStatus.redeeming,
                onRedeem: _redeem,
              ),
              SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }
}

class _MyCodeCard extends StatelessWidget {
  final ReferralsState state;

  const _MyCodeCard({required this.state});

  String _formatDate(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}  '
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.redeem_rounded, color: AppColors.primary),
              SizedBox(width: 8),
              Text(
                AppLocalizations.of(context).migratedText207,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 6),
          Text(
            AppLocalizations.of(context).migratedText208,
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          SizedBox(height: 16),
          if (state.status == ReferralsStatus.loading)
            Center(child: CircularProgressIndicator(color: AppColors.primary))
          else if (state.myCode != null) ...[
            _CodeDisplay(code: state.myCode!.code),
            if (state.myCode!.shareUrl != null) ...[
              SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(
                      ClipboardData(text: state.myCode!.shareUrl!),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          AppLocalizations.of(context).migratedText209,
                        ),
                        behavior: SnackBarBehavior.floating,
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  icon: Icon(Icons.share_rounded, size: 16),
                  label: Text(AppLocalizations.of(context).migratedText210),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
            if (state.myCode!.expiresAt != null) ...[
              SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.access_time_rounded,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  SizedBox(width: 4),
                  Text(
                    localizedText(
                      ar: 'ينتهي: ${_formatDate(state.myCode!.expiresAt!)}',
                      en: 'Ends: ${_formatDate(state.myCode!.expiresAt!)}',
                    ),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ] else if (state.status == ReferralsStatus.error)
            Text(
              state.errorMessage ?? AppLocalizations.of(context).loading10,
              style: TextStyle(color: AppColors.error, fontSize: 13),
            ),
        ],
      ),
    );
  }
}

class _CodeDisplay extends StatelessWidget {
  final String code;

  const _CodeDisplay({required this.code});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              code,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
                letterSpacing: 3,
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.copy_rounded, color: AppColors.primary),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: code));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l.migratedText211),
                  behavior: SnackBarBehavior.floating,
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RedeemCard extends StatelessWidget {
  final TextEditingController controller;
  final bool isRedeeming;
  final VoidCallback onRedeem;

  const _RedeemCard({
    required this.controller,
    required this.isRedeeming,
    required this.onRedeem,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.redeem_rounded, color: AppColors.orange),
              SizedBox(width: 8),
              Text(
                AppLocalizations.of(context).migratedText212,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 6),
          Text(
            AppLocalizations.of(context).migratedText213,
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          SizedBox(height: 16),
          TextField(
            controller: controller,
            enabled: !isRedeeming,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context).adkhlAlkwdHna,
              filled: true,
              fillColor: AppColors.pageBackground,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.primary),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
          ),
          SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isRedeeming ? null : onRedeem,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isRedeeming
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      AppLocalizations.of(context).migratedText214,
                      style: TextStyle(fontSize: 15),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
