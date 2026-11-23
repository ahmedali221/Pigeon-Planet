import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../model/agent_request_model.dart';
import '../../viewmodel/agent_request_bloc.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

/// Shows the current user's own agent-request(s) with a way to withdraw a
/// still-pending request or end an already-approved agency — the only prior
/// path for ending an agency required an admin to delete the `ClockAgent`
/// row from the dashboard, with no self-service option at all.
class MyAgentRequestsPage extends StatelessWidget {
  const MyAgentRequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<AgentRequestBloc>()..add(const MyAgentRequestsLoaded()),
      child: const _MyAgentRequestsView(),
    );
  }
}

class _MyAgentRequestsView extends StatelessWidget {
  const _MyAgentRequestsView();

  void _confirmRevoke(BuildContext context, AgentRequestModel request) {
    final l = AppLocalizations.of(context);
    final bloc = context.read<AgentRequestBloc>();
    showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          request.isPending ? l.withdrawAgentRequestButton : l.endAgencyButton,
        ),
        content: Text(
          request.isPending
              ? l.withdrawAgentRequestConfirm
              : l.endAgencyConfirm,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(
              request.isPending
                  ? l.withdrawAgentRequestButton
                  : l.endAgencyButton,
            ),
          ),
        ],
      ),
    ).then((confirmed) {
      if (confirmed == true) {
        bloc.add(AgentRequestRevoked(request.id));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocListener<AgentRequestBloc, AgentRequestState>(
      listenWhen: (p, c) => p.revokeStatus != c.revokeStatus,
      listener: (context, state) {
        if (state.revokeStatus == AgentRequestSubmitStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l.agentRequestRevokedSuccess),
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else if (state.revokeStatus == AgentRequestSubmitStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? l.tryAgainError),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            l.myAgencyStatusTitle,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
        ),
        body: BlocBuilder<AgentRequestBloc, AgentRequestState>(
          buildWhen: (p, c) =>
              p.myRequestsLoading != c.myRequestsLoading ||
              p.myRequests != c.myRequests ||
              p.revokingRequestId != c.revokingRequestId,
          builder: (context, state) {
            if (state.myRequestsLoading && state.myRequests.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.myRequests.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l.noAgentRequestsYet,
                    style: const TextStyle(color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              itemCount: state.myRequests.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _AgentRequestCard(
                request: state.myRequests[i],
                revoking: state.revokingRequestId == state.myRequests[i].id,
                onRevoke: () =>
                    _confirmRevoke(context, state.myRequests[i]),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AgentRequestCard extends StatelessWidget {
  final AgentRequestModel request;
  final bool revoking;
  final VoidCallback onRevoke;

  const _AgentRequestCard({
    required this.request,
    required this.revoking,
    required this.onRevoke,
  });

  (Color, String) _statusStyle(AppLocalizations l) {
    if (request.isApproved) {
      return (Colors.green.shade600, l.agentRequestStatusApproved);
    }
    if (request.isRejected) {
      return (Colors.red.shade600, l.agentRequestStatusRejected);
    }
    if (request.isRevoked) {
      return (Colors.grey.shade600, l.agentRequestStatusRevoked);
    }
    return (Colors.orange.shade700, l.agentRequestStatusPending);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (statusColor, statusLabel) = _statusStyle(l);
    final canRevoke = request.isPending || request.isApproved;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  request.governorate,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          if (request.country.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              request.country,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (request.isRejected && request.adminNote.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              l.agentRequestAdminNoteLabel,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              request.adminNote,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
          ],
          if (canRevoke) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: revoking ? null : onRevoke,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: revoking
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        request.isPending
                            ? l.withdrawAgentRequestButton
                            : l.endAgencyButton,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
