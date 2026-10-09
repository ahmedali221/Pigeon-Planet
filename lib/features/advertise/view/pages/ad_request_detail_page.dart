import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/locale/localized_text.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../model/ad_request_model.dart';
import '../../model/repositories/advertise_repository.dart';
import '../../viewmodel/ad_request_detail_cubit.dart';
import '../../viewmodel/ad_request_detail_state.dart';

/// Deep-link target for `ad_request_*` notifications — lets the sender see
/// the manager's reply and keep the conversation going from the mobile app.
class AdRequestDetailPage extends StatelessWidget {
  final int adRequestId;

  const AdRequestDetailPage({super.key, required this.adRequestId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdRequestDetailCubit(
        repository: sl<AdvertiseRepository>(),
        adRequestId: adRequestId,
      )..load(),
      child: const _AdRequestDetailView(),
    );
  }
}

class _AdRequestDetailView extends StatefulWidget {
  const _AdRequestDetailView();

  @override
  State<_AdRequestDetailView> createState() => _AdRequestDetailViewState();
}

class _AdRequestDetailViewState extends State<_AdRequestDetailView> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollCtrl.hasClients) return;
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  void _send(BuildContext context) {
    final body = _inputCtrl.text.trim();
    if (body.isEmpty) return;
    context.read<AdRequestDetailCubit>().sendMessage(body);
    _inputCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdRequestDetailCubit, AdRequestDetailState>(
      listenWhen: (p, c) => p.adRequest?.messages.length != c.adRequest?.messages.length,
      listener: (context, state) => _scrollToBottom(),
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(
            title: localizedText(ar: 'طلب الإعلان', en: 'Ad Request'),
          ),
          body: switch (state.status) {
            AdRequestDetailStatus.loading => const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            AdRequestDetailStatus.error when state.adRequest == null =>
              _ErrorView(
                message: state.errorMessage,
                onRetry: () => context.read<AdRequestDetailCubit>().load(),
              ),
            _ => _Content(
                adRequest: state.adRequest!,
                sending: state.status == AdRequestDetailStatus.sending,
                scrollController: _scrollCtrl,
                inputController: _inputCtrl,
                onSend: () => _send(context),
              ),
          },
        );
      },
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String? message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.error),
            const SizedBox(height: 12),
            Text(
              message ??
                  localizedText(ar: 'حدث خطأ', en: 'Something went wrong'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: Text(localizedText(ar: 'إعادة المحاولة', en: 'Retry')),
            ),
          ],
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  final AdRequestModel adRequest;
  final bool sending;
  final ScrollController scrollController;
  final TextEditingController inputController;
  final VoidCallback onSend;

  const _Content({
    required this.adRequest,
    required this.sending,
    required this.scrollController,
    required this.inputController,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(16),
            children: [
              _StatusCard(adRequest: adRequest),
              const SizedBox(height: 14),
              _OriginalMessageCard(adRequest: adRequest),
              if (adRequest.adminReply != null) ...[
                const SizedBox(height: 14),
                _AdminReplyCard(reply: adRequest.adminReply!),
              ],
              if (adRequest.messages.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  localizedText(ar: 'المحادثة', en: 'Conversation'),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                ...adRequest.messages.map(
                  (m) => _MessageBubble(message: m),
                ),
              ],
              const SizedBox(height: 12),
            ],
          ),
        ),
        if (adRequest.canReply)
          _Composer(
            controller: inputController,
            sending: sending,
            onSend: onSend,
          )
        else
          _ComposerDisabledHint(),
      ],
    );
  }
}

class _ComposerDisabledHint extends StatelessWidget {
  const _ComposerDisabledHint();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Text(
          localizedText(
            ar: 'سيتم تفعيل الرد بمجرد رد فريق الدعم على طلبك.',
            en: 'Replying will be enabled once our support team responds.',
          ),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, color: AppColors.textHint),
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final AdRequestModel adRequest;

  const _StatusCard({required this.adRequest});

  Color get _color => switch (adRequest.status) {
        'pending' => AppColors.orange,
        'in_review' => AppColors.blue,
        'answered' => AppColors.success,
        'rejected' => AppColors.error,
        _ => AppColors.textSecondary,
      };

  @override
  Widget build(BuildContext context) {
    final color = _color;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.campaign_outlined, color: color, size: 30),
          ),
          const SizedBox(height: 12),
          Text(
            localizedText(ar: 'طلب الإعلان #${adRequest.id}', en: 'Ad Request #${adRequest.id}'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withValues(alpha: 0.4)),
            ),
            child: Text(
              adRequest.statusLabel,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _OriginalMessageCard extends StatelessWidget {
  final AdRequestModel adRequest;

  const _OriginalMessageCard({required this.adRequest});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('yyyy/MM/dd HH:mm');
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
            localizedText(ar: 'رسالتك', en: 'Your message'),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 10),
          Text(
            adRequest.message,
            style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            fmt.format(adRequest.createdAt),
            style: const TextStyle(fontSize: 11, color: AppColors.textHint),
          ),
        ],
      ),
    );
  }
}

class _AdminReplyCard extends StatelessWidget {
  final String reply;

  const _AdminReplyCard({required this.reply});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.blue.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.support_agent_outlined, color: AppColors.blue, size: 16),
              const SizedBox(width: 6),
              Text(
                localizedText(ar: 'رد فريق الدعم', en: 'Support team reply'),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.blue),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            reply,
            style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final AdRequestMessageModel message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isFromManager = message.isFromManager;
    return Align(
      alignment: isFromManager
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isFromManager ? Colors.white : AppColors.primary,
          borderRadius: BorderRadius.circular(16),
          border: isFromManager ? Border.all(color: AppColors.border) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message.body,
              style: TextStyle(
                fontSize: 14,
                height: 1.4,
                color: isFromManager ? AppColors.textPrimary : Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('HH:mm').format(message.createdAt),
              style: TextStyle(
                fontSize: 10,
                color: isFromManager
                    ? AppColors.textHint
                    : Colors.white.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;

  const _Composer({required this.controller, required this.sending, required this.onSend});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: localizedText(ar: 'اكتب رسالة...', en: 'Type a message...'),
                  filled: true,
                  fillColor: AppColors.pageBackground,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            sending
                ? const Padding(
                    padding: EdgeInsets.all(10),
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                    ),
                  )
                : IconButton(
                    onPressed: onSend,
                    icon: const Icon(Icons.send_rounded, color: AppColors.primary),
                  ),
          ],
        ),
      ),
    );
  }
}
