import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../model/loft_addition_request_model.dart';
import '../../viewmodel/loft_addition_requests_bloc.dart';
import '../widgets/loft_request_contact_bar.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

/// Requests to add a scanned bird to a profile's own loft — the current
/// owner sees "Incoming" requests to approve/reject; the scanner sees
/// "Sent" requests they've made and their outcome.
class LoftAdditionRequestsPage extends StatelessWidget {
  /// Which tab opens first — `false` (default) opens "Incoming" (the
  /// current owner reviewing requests), `true` opens "Sent" (the requester
  /// checking the outcome of their own request).
  final bool initialTabIsSent;

  const LoftAdditionRequestsPage({super.key, this.initialTabIsSent = false});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LoftAdditionRequestsBloc>()
        ..add(
          LoftAdditionRequestsLoadRequested(
            role: initialTabIsSent ? 'sent' : 'incoming',
          ),
        ),
      child: _LoftAdditionRequestsView(initialTabIsSent: initialTabIsSent),
    );
  }
}

class _LoftAdditionRequestsView extends StatefulWidget {
  final bool initialTabIsSent;
  const _LoftAdditionRequestsView({required this.initialTabIsSent});

  @override
  State<_LoftAdditionRequestsView> createState() =>
      _LoftAdditionRequestsViewState();
}

class _LoftAdditionRequestsViewState extends State<_LoftAdditionRequestsView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTabIsSent ? 1 : 0,
    )..addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    setState(() {});
    context.read<LoftAdditionRequestsBloc>().add(
      LoftAdditionRequestsLoadRequested(
        role: _tabController.index == 0 ? 'incoming' : 'sent',
      ),
    );
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _reload() {
    context.read<LoftAdditionRequestsBloc>().add(
      LoftAdditionRequestsLoadRequested(
        role: _tabController.index == 0 ? 'incoming' : 'sent',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final isIncomingTab = _tabController.index == 0;

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        title: l.loftAdditionRequestsTitle,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: [
            Tab(text: l.loftAdditionRequestsIncomingTab),
            Tab(text: l.loftAdditionRequestsSentTab),
          ],
        ),
      ),
      body: BlocConsumer<LoftAdditionRequestsBloc, LoftAdditionRequestsState>(
        listenWhen: (p, c) =>
            p.decidingRequestId != null &&
            c.decidingRequestId == null &&
            c.decisionError != null,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.decisionError!),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        builder: (context, state) {
          if (state.status == LoftAdditionRequestsStatus.loading ||
              state.status == LoftAdditionRequestsStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == LoftAdditionRequestsStatus.error) {
            return _ErrorState(message: state.errorMessage, onRetry: _reload);
          }

          if (state.requests.isEmpty) {
            return _EmptyState(isIncomingTab: isIncomingTab);
          }

          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: state.requests.length,
              itemBuilder: (context, i) => _RequestTile(
                request: state.requests[i],
                isIncomingTab: isIncomingTab,
                deciding: state.decidingRequestId == state.requests[i].id,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RequestTile extends StatelessWidget {
  final LoftAdditionRequestModel request;
  final bool isIncomingTab;
  final bool deciding;

  const _RequestTile({
    required this.request,
    required this.isIncomingTab,
    required this.deciding,
  });

  Color get _statusColor => switch (request.status) {
    LoftAdditionRequestStatus.pending => AppColors.orange,
    LoftAdditionRequestStatus.approved => AppColors.success,
    LoftAdditionRequestStatus.rejected => AppColors.error,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final counterpart = isIncomingTab ? request.requester : request.owner;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                  image: request.bird.thumbnailUrl != null
                      ? DecorationImage(
                          image: NetworkImage(request.bird.thumbnailUrl!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: request.bird.thumbnailUrl == null
                    ? Icon(
                        Icons.flutter_dash_rounded,
                        color: AppColors.primary,
                        size: 24,
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.bird.name.isNotEmpty
                          ? request.bird.name
                          : request.bird.ringNumber,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isIncomingTab
                          ? l.loftAdditionRequestFrom(counterpart.displayName)
                          : l.loftAdditionRequestOwner(counterpart.displayName),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _statusColor.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  request.status.label,
                  style: TextStyle(
                    color: _statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          LoftRequestContactBar(
            counterpart: counterpart,
            myProfileType: isIncomingTab
                ? request.owner.type
                : request.requester.type,
            canChat: request.canChat,
          ),
          if (request.status == LoftAdditionRequestStatus.rejected &&
              request.ownerNote.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              request.ownerNote,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (isIncomingTab &&
              request.status == LoftAdditionRequestStatus.pending) ...[
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: deciding
                        ? null
                        : () => _showRejectSheet(context, request.id),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: Text(l.reject),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: deciding
                        ? null
                        : () => context.read<LoftAdditionRequestsBloc>().add(
                            LoftAdditionRequestApproveRequested(request.id),
                          ),
                    icon: deciding
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_rounded, size: 18),
                    label: Text(l.approve),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showRejectSheet(BuildContext context, int requestId) {
    final controller = TextEditingController();
    final bloc = context.read<LoftAdditionRequestsBloc>();
    final l = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: 16 + MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.rejectLoftAdditionRequestTitle,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: l.rejectionReasonOptional,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  bloc.add(
                    LoftAdditionRequestRejectRequested(
                      requestId,
                      ownerNote: controller.text.trim(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white,
                ),
                child: Text(l.reject),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isIncomingTab;
  const _EmptyState({required this.isIncomingTab});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.qr_code_2_rounded,
            size: 56,
            color: AppColors.textHint,
          ),
          const SizedBox(height: 12),
          Text(
            isIncomingTab
                ? l.noIncomingLoftRequests
                : l.noSentLoftRequests,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String? message;
  final VoidCallback onRetry;
  const _ErrorState({this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 48,
            color: AppColors.error,
          ),
          const SizedBox(height: 12),
          Text(
            message ?? l.errorOccurred7,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l.retry),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
