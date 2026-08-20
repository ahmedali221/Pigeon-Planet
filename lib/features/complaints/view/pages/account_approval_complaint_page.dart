import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../viewmodel/complaints_bloc.dart';
import '../../viewmodel/complaints_event.dart';
import '../../viewmodel/complaints_state.dart';

import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

/// General "submit a complaint" entry point with no payment request
/// attached — posts `{"complaint_type": "account_approval", ...}` with no
/// `payment_request_id` key at all. Reached from the pending-approval
/// banner on Home, and from [ComplaintsPage] for anyone with a general
/// issue outside the payment-request complaint flow
/// ([ComplaintCreatePage]).
class AccountApprovalComplaintPage extends StatelessWidget {
  const AccountApprovalComplaintPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ComplaintsBloc>(),
      child: const _AccountApprovalComplaintView(),
    );
  }
}

class _AccountApprovalComplaintView extends StatefulWidget {
  const _AccountApprovalComplaintView();

  @override
  State<_AccountApprovalComplaintView> createState() =>
      _AccountApprovalComplaintViewState();
}

class _AccountApprovalComplaintViewState
    extends State<_AccountApprovalComplaintView> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descriptionCtrl;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController();
    _descriptionCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    final title = _titleCtrl.text.trim();
    final description = _descriptionCtrl.text.trim();
    if (title.isEmpty || description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).complaintValidation),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    context.read<ComplaintsBloc>().add(
          ComplaintCreateRequested(
            title: title,
            description: description,
            complaintType: 'account_approval',
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ComplaintsBloc, ComplaintsState>(
      listenWhen: (p, c) =>
          p.createSuccess != c.createSuccess ||
          (p.errorMessage != c.errorMessage && c.errorMessage != null),
      listener: (context, state) {
        if (state.createSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context).complaintSubmittedSuccess,
              ),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.pop(context, true);
          return;
        }
        if (state.errorMessage != null) {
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
        final creating = state.status == ComplaintsStatus.creating;
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(
            title: localizedText(ar: 'تقديم شكوى', en: 'Submit a complaint'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizedText(
                        ar:
                            'استخدم هذا النموذج لأي مشكلة عامة لا ترتبط بطلب دفع محدد — مثل الاستعلام عن حالة تفعيل حسابك.',
                        en:
                            'Use this form for any general issue not tied to a specific payment request — such as asking about your account activation status.',
                      ),
                      textAlign: TextAlign.start,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _titleCtrl,
                      textAlign: TextAlign.start,
                      decoration: InputDecoration(
                        labelText:
                            AppLocalizations.of(context).complaintTitleLabel,
                        border: const OutlineInputBorder(),
                        filled: true,
                        fillColor: AppColors.pageBackground,
                      ),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _descriptionCtrl,
                      textAlign: TextAlign.start,
                      decoration: InputDecoration(
                        labelText:
                            AppLocalizations.of(context).complaintDescLabel,
                        hintText:
                            AppLocalizations.of(context).complaintDescHint,
                        border: const OutlineInputBorder(),
                        filled: true,
                        fillColor: AppColors.pageBackground,
                      ),
                      minLines: 4,
                      maxLines: 6,
                      textInputAction: TextInputAction.newline,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: creating ? null : () => _submit(context),
                        icon: creating
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send_rounded, size: 18),
                        label: Text(
                          creating
                              ? AppLocalizations.of(context).submit
                              : AppLocalizations.of(
                                  context,
                                ).submitComplaintAction,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
