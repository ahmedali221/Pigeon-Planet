import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/currency/currency_cubit.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../../../../core/widgets/price_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../cart/view/pages/cart_page.dart';
import '../../../cart/viewmodel/cart_bloc.dart';
import '../../../pigeon_id/model/bird_edit_request_model.dart';
import '../../../pigeon_id/model/pigeon_model.dart';
import '../../../pigeon_id/model/pigeon_repository.dart';
import '../../../pigeon_id/view/pages/pigeon_id_card_page.dart';
import '../../../pigeon_id/view/pages/pigeon_id_form_page.dart';
import '../../../pigeon_id/viewmodel/pigeon_id_bloc.dart';
import '../../../support/view/widgets/support_lock_dialog.dart';
import '../../model/bird_summary_model.dart';
import '../widgets/auction_bird_info_section.dart';
import '../widgets/auction_description_section.dart';
import '../widgets/auction_details_grid.dart';
import '../widgets/auction_media_section.dart';
// import '../widgets/auction_verification_row.dart';

class BirdDetailPage extends StatefulWidget {
  final BirdSummaryModel bird;
  final String sellerNickname;
  final bool isOwner;

  const BirdDetailPage({
    super.key,
    required this.bird,
    required this.sellerNickname,
    this.isOwner = false,
  });

  @override
  State<BirdDetailPage> createState() => _BirdDetailPageState();
}

class _BirdDetailPageState extends State<BirdDetailPage> {
  int _currentImage = 0;
  bool _isFavorite = false;
  bool _isDeleting = false;
  bool _isOpeningEdit = false;
  bool _isCancellingEditRequest = false;

  /// Full bird from the API (payment methods, status, approximate price) —
  /// [BirdSummaryModel] lacks those, and editing without them would wipe them.
  PigeonModel? _fullBird;
  BirdEditRequestModel? _editRequest;

  bool get _tracksEditRequests => widget.isOwner && widget.bird.isMarketListed;

  @override
  void initState() {
    super.initState();
    if (widget.isOwner) _loadFullBird();
    if (_tracksEditRequests) _loadEditRequest();
  }

  Future<PigeonModel?> _loadFullBird() async {
    final result = await sl<PigeonRepository>().fetchBird(widget.bird.id);
    final bird = result.fold((_) => null, (b) => b);
    if (mounted && bird != null) setState(() => _fullBird = bird);
    return bird;
  }

  Future<void> _loadEditRequest() async {
    final result =
        await sl<PigeonRepository>().fetchLatestEditRequest(widget.bird.id);
    if (!mounted) return;
    result.fold((_) {}, (r) => setState(() => _editRequest = r));
  }

  Future<void> _cancelEditRequest() async {
    setState(() => _isCancellingEditRequest = true);
    final result =
        await sl<PigeonRepository>().cancelEditRequest(widget.bird.id);
    if (!mounted) return;
    setState(() => _isCancellingEditRequest = false);
    result.fold(
      (f) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(f.message), backgroundColor: AppColors.error),
      ),
      (_) => setState(() => _editRequest = null),
    );
  }

  Map<String, dynamic> _buildData(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bird = widget.bird;

    return {
      'name': bird.name.isNotEmpty ? bird.name : bird.ringNumber,
      'breed': bird.colour.isNotEmpty ? bird.colour : '—',
      'isLimited': false,
      'age': l.unspecified,
      'location': l.notAvailable,
      'breeder': widget.sellerNickname.isNotEmpty ? widget.sellerNickname : '—',
      'hasCertifiedPedigree': true,
      'hasDNA': true,
      'hasHealthGuarantee': true,
      'price': bird.price,
      'currency': bird.currency,
      // Ratings/reviews are intentionally hidden for now.
      // 'rating': 0.0,
      // 'reviewCount': 0,
      'description': bird.description.isNotEmpty
          ? bird.description
          : l.noDescription,
      'seed': bird.id,
      'color': 0xFF3E7B52,
      'ringNumber': bird.ringNumber,
      'gender': bird.gender,
    };
  }

  PigeonModel _toPigeonModel() {
    final full = _fullBird;
    if (full != null) {
      return full.copyWith(qrPayloadUrl: widget.bird.qrPayloadUrl);
    }
    final b = widget.bird;
    PigeonGender gender;
    switch (b.gender) {
      case 'female':
        gender = PigeonGender.female;
        break;
      case 'unspecified':
        gender = PigeonGender.unspecified;
        break;
      default:
        gender = PigeonGender.male;
    }
    return PigeonModel(
      id: b.id,
      ringNumber: b.ringNumber,
      name: b.name,
      breed: b.colour,
      gender: gender,
      photoPaths: b.imageUrls,
      videoPath: b.videoUrl,
      price: b.price,
      description: b.description,
      isMarketListed: b.isMarketListed,
      qrPayloadUrl: b.qrPayloadUrl,
    );
  }

  void _openDigitalId(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => sl<PigeonIdBloc>()
            ..add(PigeonIdLoadedForEdit(_toPigeonModel())),
          child: const PigeonIdCardPage(),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (widget.bird.isMarketListed) {
      showSupportLockDialog(
        context,
        message: l.marketBirdLockedAfterListingNote,
      );
      return;
    }
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(l.deleteBirdTitle),
        content: Text(l.deleteBirdConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              _deleteBird(context);
            },
            child: Text(l.delete, style: const TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteBird(BuildContext context) async {
    final l = AppLocalizations.of(context);
    setState(() => _isDeleting = true);
    final result = await sl<PigeonRepository>().deleteBird(widget.bird.id);
    if (!mounted) return;
    setState(() => _isDeleting = false);
    result.fold(
      (failure) {
        // A 400/403 here is the backend's sale/listing lock: tell the
        // seller plainly and point them to support, not a passing snackbar.
        if (failure is ValidationFailure || failure is ForbiddenFailure) {
          showSupportLockDialog(
            context,
            message: failure.message.isNotEmpty
                ? failure.message
                : l.birdDeleteLockedNote,
          );
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failure.message),
            backgroundColor: AppColors.error,
          ),
        );
      },
      (_) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l.birdDeletedSuccess),
            backgroundColor: AppColors.success,
          ),
        );
      },
    );
  }

  /// A market-listed bird opens the same form, but saving sends an
  /// admin-reviewed edit request instead of changing the live listing.
  Future<void> _openEdit(BuildContext context) async {
    if (_fullBird == null) {
      setState(() => _isOpeningEdit = true);
      await _loadFullBird();
      if (!context.mounted) return;
      setState(() => _isOpeningEdit = false);
      if (_fullBird == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).errorOccurred),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    }
    if (!context.mounted) return;
    final sent = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => sl<PigeonIdBloc>(),
          child: PigeonIdFormPage(initialPigeon: _toPigeonModel()),
        ),
      ),
    );
    if (sent == true && _tracksEditRequests) _loadEditRequest();
  }

  bool _hasCartBloc(BuildContext context) {
    try {
      context.read<CartBloc>();
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (!_hasCartBloc(context)) {
      return BlocProvider.value(
        value: sl<CartBloc>(),
        child: BirdDetailPage(
          bird: widget.bird,
          sellerNickname: widget.sellerNickname,
          isOwner: widget.isOwner,
        ),
      );
    }

    final d = _buildData(context);
    return Scaffold(
        backgroundColor: AppColors.pageBackground,
        appBar: PPWAppBar(
          title: l.pigeonDetails,
          actions: widget.isOwner
              ? [
                  IconButton(
                    icon: const Icon(Icons.qr_code_2_rounded, color: Colors.white),
                    tooltip: l.viewDigitalId,
                    onPressed: () => _openDigitalId(context),
                  ),
                  IconButton(
                    icon: _isOpeningEdit
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.edit_rounded, color: Colors.white),
                    tooltip: l.edit,
                    onPressed: _isOpeningEdit ? null : () => _openEdit(context),
                  ),
                  IconButton(
                    icon: _isDeleting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.delete_rounded, color: Colors.white),
                    tooltip: l.delete,
                    onPressed: _isDeleting
                        ? null
                        : () => _confirmDelete(context),
                  ),
                ]
              : null,
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuctionMediaSection(
                currentImage: _currentImage,
                isFavorite: _isFavorite,
                onPageChanged: (i) => setState(() => _currentImage = i),
                onFavorite: () => setState(() => _isFavorite = !_isFavorite),
                imageUrls: widget.bird.imageUrls,
                videoUrl: widget.bird.videoUrl,
              ),
              if (_tracksEditRequests && _editRequest != null)
                _EditRequestBanner(
                  request: _editRequest!,
                  isCancelling: _isCancellingEditRequest,
                  onCancel: _cancelEditRequest,
                ),
              AuctionBirdInfoSection(data: d),
              // Verification badges (certified pedigree / DNA / health
              // guarantee) hidden — the source fields were hardcoded to
              // true for every bird, not backed by real data.
              // AuctionVerificationRow(data: d),
              // const SizedBox(height: 8),
              AuctionDetailsGrid(data: d),
              const SizedBox(height: 12),
              AuctionDescriptionSection(text: d['description'] as String),
              const SizedBox(height: 12),
              _BirdPriceSection(
                data: d,
                assetId: widget.bird.id,
                isOwner: widget.isOwner,
                isMarketListed: widget.bird.isMarketListed,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
    );
  }
}

// ── Price section (buy now — no bidding) ─────────────────────────────────────
class _BirdPriceSection extends StatefulWidget {
  final Map<String, dynamic> data;
  final int assetId;
  final bool isOwner;
  final bool isMarketListed;

  const _BirdPriceSection({
    required this.data,
    required this.assetId,
    required this.isOwner,
    required this.isMarketListed,
  });

  @override
  State<_BirdPriceSection> createState() => _BirdPriceSectionState();
}

class _BirdPriceSectionState extends State<_BirdPriceSection> {
  bool _isAddingToCart = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocListener<CartBloc, CartState>(
      listenWhen: (prev, curr) =>
          _isAddingToCart &&
          ((curr.status == CartStatus.loaded &&
                  prev.status == CartStatus.mutating) ||
              (curr.status == CartStatus.error &&
                  prev.status == CartStatus.mutating)),
      listener: (context, state) {
        if (!_isAddingToCart) return;
        setState(() => _isAddingToCart = false);
        if (state.status == CartStatus.loaded) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<CartBloc>(),
                child: const CartPage(),
              ),
            ),
          );
        } else if (state.status == CartStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? l.errorOccurred),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.orange.withValues(alpha: 0.7)),
            boxShadow: [
              BoxShadow(
                color: AppColors.orange.withValues(alpha: 0.10),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                decoration: BoxDecoration(
                  color: AppColors.orangeLight,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(13),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.local_offer_rounded,
                          size: 14,
                          color: AppColors.orange,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l.price,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.orange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: _BirdPriceDisplay(
                        amount: widget.data['price'] as num,
                        currency: widget.data['currency'] as String,
                        isOwner: widget.isOwner,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: AppColors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(height: 20, color: AppColors.divider),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: BlocBuilder<CartBloc, CartState>(
                    buildWhen: (p, c) => p.status != c.status,
                    builder: (context, cartState) {
                      final isBusy = _isAddingToCart ||
                          cartState.status == CartStatus.mutating;
                      return ElevatedButton(
                        onPressed: widget.isOwner || isBusy || !widget.isMarketListed
                            ? null
                            : () {
                                setState(() => _isAddingToCart = true);
                                context.read<CartBloc>().add(
                                  CartItemAdded(widget.assetId, 1),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.orange,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: AppColors.textHint,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: isBusy
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                widget.isOwner
                                    ? l.thisBirdIsYours
                                    : l.buyNowLimitedOffer,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Owner sees only the native listing price; everyone else sees the native
// price plus its live-converted equivalent in their own currency ───────────
class _BirdPriceDisplay extends StatelessWidget {
  final num amount;
  final String currency;
  final bool isOwner;
  final TextStyle? style;

  const _BirdPriceDisplay({
    required this.amount,
    required this.currency,
    required this.isOwner,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    if (!isOwner) {
      return OwnerAwarePriceText(
        amount,
        currency,
        isOwner: false,
        style: style,
      );
    }
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final state = context.read<CurrencyCubit>().state;
    return Text(
      state.formatIn(amount, currency, isArabic: isArabic),
      style: style,
    );
  }
}

// ── Edit request status (owner, market-listed bird) ──────────────────────────
class _EditRequestBanner extends StatelessWidget {
  final BirdEditRequestModel request;
  final bool isCancelling;
  final VoidCallback onCancel;

  const _EditRequestBanner({
    required this.request,
    required this.isCancelling,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final String message;
    final Color color;
    final IconData icon;
    if (request.isPending) {
      message = l.birdEditRequestPendingNote;
      color = AppColors.pending;
      icon = Icons.hourglass_top_rounded;
    } else if (request.isRejected) {
      message = request.rejectionReason.isNotEmpty
          ? l.birdEditRequestRejectedWithReason(request.rejectionReason)
          : l.birdEditRequestRejectedNote;
      color = AppColors.error;
      icon = Icons.cancel_outlined;
    } else {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              textAlign: TextAlign.start,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          if (request.isPending)
            isCancelling
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : TextButton(
                    onPressed: onCancel,
                    child: Text(l.birdEditRequestCancel),
                  ),
        ],
      ),
    );
  }
}
