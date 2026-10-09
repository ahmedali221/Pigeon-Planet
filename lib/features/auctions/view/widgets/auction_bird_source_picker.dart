import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/locale/localized_text.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../model/auction_bird_draft.dart';
import '../../model/auction_bird_model.dart';
import '../../viewmodel/auctions_bloc.dart';
import '../pages/auction_bird_form_page.dart';

enum _BirdSourceChoice { existing, newBird }

/// Lets the seller pick a bird for an auction item: either an existing bird
/// from their loft (prefilling the form so already-hosted media isn't
/// re-uploaded) or a brand-new bird entered from scratch. Always returns
/// through [AuctionBirdFormPage] so required fields (video, min photos) are
/// validated the same way regardless of source.
Future<AuctionBirdDraft?> pickAuctionBird(
  BuildContext context, {
  required AuctionsBloc bloc,
  AuctionBirdDraft? initialDraft,
  bool showRacingFields = false,
}) async {
  final choice = await showModalBottomSheet<_BirdSourceChoice>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const _BirdSourceSheet(),
  );
  if (choice == null || !context.mounted) return null;

  if (choice == _BirdSourceChoice.newBird) {
    return Navigator.push<AuctionBirdDraft?>(
      context,
      MaterialPageRoute(
        builder: (_) => AuctionBirdFormPage(
          initialDraft: initialDraft,
          showRacingFields: showRacingFields,
        ),
      ),
    );
  }

  final picked = await Navigator.push<AuctionBirdModel?>(
    context,
    MaterialPageRoute(builder: (_) => _ExistingBirdPickerPage(bloc: bloc)),
  );
  if (picked == null || !context.mounted) return null;

  return Navigator.push<AuctionBirdDraft?>(
    context,
    MaterialPageRoute(
      builder: (_) => AuctionBirdFormPage(
        initialBirdSummary: picked,
        showRacingFields: showRacingFields,
      ),
    ),
  );
}

class _BirdSourceSheet extends StatelessWidget {
  const _BirdSourceSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              localizedText(ar: 'اختر مصدر الطائر', en: 'Choose bird source'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 18),
            _SourceOption(
              icon: Icons.flutter_dash,
              title: localizedText(
                ar: 'اختيار من حماماتي المضافة',
                en: 'Choose from my added birds',
              ),
              subtitle: localizedText(
                ar: 'استخدم طائرًا موجودًا في حسابك دون إعادة إدخال بياناته',
                en: "Use a bird already in your account without re-entering its data",
              ),
              onTap: () => Navigator.pop(context, _BirdSourceChoice.existing),
            ),
            const SizedBox(height: 12),
            _SourceOption(
              icon: Icons.add_circle_outline,
              title: localizedText(ar: 'إضافة طائر جديد', en: 'Add a new bird'),
              subtitle: localizedText(
                ar: 'أدخل بيانات طائر جديد بالكامل',
                en: "Enter a brand-new bird's details from scratch",
              ),
              onTap: () => Navigator.pop(context, _BirdSourceChoice.newBird),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceOption extends StatelessWidget {
  const _SourceOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.inputBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textHint),
          ],
        ),
      ),
    );
  }
}

class _ExistingBirdPickerPage extends StatefulWidget {
  const _ExistingBirdPickerPage({required this.bloc});

  final AuctionsBloc bloc;

  @override
  State<_ExistingBirdPickerPage> createState() =>
      _ExistingBirdPickerPageState();
}

class _ExistingBirdPickerPageState extends State<_ExistingBirdPickerPage> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    widget.bloc.add(const AuctionBirdsRequested());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<AuctionBirdModel> _filter(List<AuctionBirdModel> birds) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return birds;
    return birds
        .where(
          (b) =>
              b.name.toLowerCase().contains(q) ||
              b.ringNumber.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: widget.bloc,
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        appBar: PPWAppBar(
          title: localizedText(ar: 'اختر طائرًا', en: 'Choose a bird'),
          showCartAction: false,
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: localizedText(
                    ar: 'بحث بالاسم أو رقم الحلقة',
                    en: 'Search by name or ring number',
                  ),
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: AppColors.inputBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<AuctionsBloc, AuctionsState>(
                builder: (context, state) {
                  if (state.auctionBirdsLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    );
                  }
                  if (state.auctionBirds.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          localizedText(
                            ar: 'لا توجد لديك طيور متاحة للمزاد بعد. أضف طائرًا جديدًا بدلاً من ذلك.',
                            en: 'You have no birds available for auction yet. Add a new bird instead.',
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }
                  final birds = _filter(state.auctionBirds);
                  if (birds.isEmpty) {
                    return Center(
                      child: Text(
                        localizedText(ar: 'لا توجد نتائج', en: 'No results'),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: birds.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _PickableBirdTile(
                      bird: birds[i],
                      onTap: () => Navigator.pop(context, birds[i]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickableBirdTile extends StatelessWidget {
  const _PickableBirdTile({required this.bird, required this.onTap});

  final AuctionBirdModel bird;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(13),
              ),
              child: SizedBox(
                width: 72,
                height: 72,
                child: bird.thumbnailUrl != null
                    ? Image.network(bird.thumbnailUrl!, fit: BoxFit.cover)
                    : Container(
                        color: AppColors.primaryLight,
                        child: const Icon(
                          Icons.flutter_dash,
                          color: AppColors.primary,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bird.name.isNotEmpty ? bird.name : bird.ringNumber,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      bird.ringNumber,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsetsDirectional.only(end: 12),
              child: Icon(
                Icons.chevron_right_rounded,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
