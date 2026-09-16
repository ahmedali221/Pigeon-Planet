import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../../../../core/widgets/whatsapp_contact_button.dart';
import '../../../../../core/di/injection.dart';
import '../../../support/model/repositories/support_repository.dart';
import '../../model/complaint_model.dart';
import '../../viewmodel/complaints_bloc.dart';
import '../../viewmodel/complaints_event.dart';
import '../../viewmodel/complaints_state.dart';
import 'account_approval_complaint_page.dart';
import 'complaint_detail_page.dart';

import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';
class ComplaintsPage extends StatelessWidget {
  const ComplaintsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ComplaintsBloc>()..add(ComplaintsLoadRequested()),
      child: _ComplaintsView(),
    );
  }
}

class _ComplaintsView extends StatelessWidget {
  const _ComplaintsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        title: AppLocalizations.of(context).complaints,
      ),
      // General "other issue" entry point — not tied to a payment request
      // (that flow starts from a payment request's own detail page via
      // ComplaintCreatePage instead).
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AccountApprovalComplaintPage(),
          ),
        ),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          localizedText(ar: 'مشكلة أخرى', en: 'Other issue'),
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          const _WhatsAppSupportCard(),
          Expanded(
            child: BlocConsumer<ComplaintsBloc, ComplaintsState>(
              listenWhen: (p, c) =>
                  p.errorMessage != c.errorMessage && c.errorMessage != null,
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
                if (state.status == ComplaintsStatus.loading ||
                    state.status == ComplaintsStatus.initial) {
                  return Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }

                if (state.status == ComplaintsStatus.error &&
                    state.complaints.isEmpty) {
                  return _ErrorState(
                    message: state.errorMessage ?? AppLocalizations.of(context).errorOccurred,
                    onRetry: () => context
                        .read<ComplaintsBloc>()
                        .add(ComplaintsLoadRequested()),
                  );
                }

                if (state.complaints.isEmpty) {
                  return _EmptyState();
                }

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async => context
                      .read<ComplaintsBloc>()
                      .add(ComplaintsLoadRequested()),
                  child: ListView.separated(
                    padding: EdgeInsets.all(16),
                    itemCount: state.complaints.length,
                    separatorBuilder: (_, _) => SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final complaint = state.complaints[index];
                      return _ComplaintCard(
                        complaint: complaint,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BlocProvider.value(
                              value: context.read<ComplaintsBloc>(),
                              child: ComplaintDetailPage(initialComplaint: complaint),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Offers a direct `wa.me` chat with the company's support number (same
/// contact number and mechanism as the Support page) as an alternative to
/// waiting for a manager to review the complaint on the dashboard.
class _WhatsAppSupportCard extends StatefulWidget {
  const _WhatsAppSupportCard();

  @override
  State<_WhatsAppSupportCard> createState() => _WhatsAppSupportCardState();
}

class _WhatsAppSupportCardState extends State<_WhatsAppSupportCard> {
  String? _phone;

  @override
  void initState() {
    super.initState();
    sl<SupportRepository>().fetchContact().then((result) {
      if (!mounted) return;
      result.fold((_) => null, (contact) {
        if (contact.phoneNumber != null && contact.phoneNumber!.isNotEmpty) {
          setState(() => _phone = contact.phoneNumber);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final phone = _phone;
    if (phone == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: WhatsAppContactButton(
        phone: phone,
        label: AppLocalizations.of(context).contactViaWhatsapp,
      ),
    );
  }
}

class _ComplaintCard extends StatelessWidget {
  final ComplaintModel complaint;
  final VoidCallback onTap;

  const _ComplaintCard({required this.complaint, required this.onTap});

  Color get _statusColor => switch (complaint.status) {
        'open' => AppColors.orange,
        'in_review' => AppColors.blue,
        'resolved' => AppColors.success,
        'rejected' => AppColors.error,
        'cancelled' => AppColors.textSecondary,
        _ => AppColors.textSecondary,
      };

  @override
  Widget build(BuildContext context) {
    final color = _statusColor;
    final date = DateFormat('yyyy/MM/dd').format(complaint.createdAt);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.report_problem_outlined,
                color: color,
                size: 22,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    complaint.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    complaint.hasPaymentRequest
                        ? localizedText(ar: '${complaint.typeLabel} · طلب دفع #${complaint.paymentRequestId}', en: '${complaint.typeLabel} · Payment request #${complaint.paymentRequestId}')
                        : complaint.typeLabel,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    date,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding:
                  EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withValues(alpha: 0.3)),
              ),
              child: Text(
                complaint.statusLabel,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.assignment_late_outlined,
            size: 64,
            color: AppColors.textHint,
          ),
          SizedBox(height: 12),
          Text(
            l.migratedText075,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: AppColors.error),
            SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(AppLocalizations.of(context).retry),
            ),
          ],
        ),
      ),
    );
  }
}
