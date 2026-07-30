import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../pedigree_packages/model/pedigree_package_model.dart';
import '../../../pedigree_packages/view/pages/pedigree_packages_page.dart';
import '../../../pedigree_packages/viewmodel/pedigree_packages_bloc.dart';
import '../../../pedigree_packages/viewmodel/pedigree_packages_event.dart';
import '../../../pedigree_packages/viewmodel/pedigree_packages_state.dart';
import '../../model/pedigree_bird_model.dart';
import '../../model/pedigree_reference_data.dart';
import '../../viewmodel/pedigree_birds_bloc.dart';
import '../../viewmodel/pedigree_birds_event.dart';
import '../../viewmodel/pedigree_birds_state.dart';
import '../widgets/loft_drawer.dart';
import '../widgets/pedigree_gender_stats.dart';
import 'loft_filtered_birds_page.dart';
import 'pedigree_bird_form_page.dart';
import 'pedigrees_page.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

/// Illustrative cover image shown on each category tile, keyed by
/// [PedigreeOption.value] — falls back to a solid color background when a
/// status has no matching artwork (e.g. active_olr/lost_olr).
const Map<String, String> _kCategoryImages = {
  'stock': 'assets/entrypage images/استوك.jpg',
  'flying': 'assets/entrypage images/طيران.jpg',
  'dead': 'assets/entrypage images/حمام ميت.png',
  'lost': 'assets/entrypage images/مفقود.jpeg',
  'sold': 'assets/entrypage images/مباع.jpg',
};

const String _kAllBirdsImage = 'assets/entrypage images/جميع الطيور.PNG';

/// Synthetic "all statuses" entry — an empty [PedigreeOption.value] makes
/// [LoftFilteredBirdsPage] show every bird regardless of status.
const PedigreeOption _kAllBirdsOption = PedigreeOption(
  '',
  'All Birds',
  'جميع الطيور',
);

/// Entry page for the pedigree flow: per-status analytics tiles (tap a
/// category to see the birds in it) plus add.
class MyBirdsPage extends StatefulWidget {
  const MyBirdsPage({super.key});

  @override
  State<MyBirdsPage> createState() => _MyBirdsPageState();
}

class _MyBirdsPageState extends State<MyBirdsPage> {
  late final PedigreeBirdsBloc _bloc;
  late final PedigreePackagesBloc _quotaBloc;

  @override
  void initState() {
    super.initState();
    _bloc = sl<PedigreeBirdsBloc>()..add(const PedigreeBirdsRequested());
    // Both sellers and customers own pedigree birds and are quota-gated by
    // a pedigree package — see apps.packages.PedigreeQuotaService.applies_to_profile.
    _quotaBloc = sl<PedigreePackagesBloc>()
      ..add(PedigreePackagesLoadRequested());
  }

  @override
  void dispose() {
    _bloc.close();
    _quotaBloc.close();
    super.dispose();
  }

  void _reload() => _bloc.add(const PedigreeBirdsRequested());

  void _openForm([PedigreeBirdModel? initial]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: _bloc,
          child: PedigreeBirdFormPage(initial: initial),
        ),
      ),
    );
  }

  void _openPedigreePackages() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PedigreePackagesPage()),
    );
  }

  void _openCategory(PedigreeOption option) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LoftFilteredBirdsPage(
          title: option.label,
          statusFilter: option.value,
        ),
      ),
    );
  }

  void _openPedigreeUpload() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PedigreesPage(documentsOnly: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        drawer: const LoftDrawer(),
        appBar: PPWAppBar(
          showCartAction: false,
          actions: [
            Builder(
              builder: (ctx) => IconButton(
                icon: const Icon(Icons.menu_rounded, color: Colors.white),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
          ],
        ),
        bottomNavigationBar:
            BlocBuilder<PedigreePackagesBloc, PedigreePackagesState>(
              bloc: _quotaBloc,
              builder: (context, quotaState) {
                final activePackage = quotaState.activePackage;
                final canAdd =
                    quotaState.status != PedigreePackagesStatus.loaded ||
                    (activePackage != null && !activePackage.isExhausted);
                return _buildActionBar(
                  l,
                  canAdd: canAdd,
                  quotaMessage:
                      quotaState.status == PedigreePackagesStatus.loaded
                      ? _quotaMessage(activePackage)
                      : null,
                );
              },
            ),
        body: BlocBuilder<PedigreeBirdsBloc, PedigreeBirdsState>(
          builder: (context, state) {
            if (state.status == PedigreeBirdsStatus.loading &&
                state.birds.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == PedigreeBirdsStatus.error &&
                state.birds.isEmpty) {
              return _ErrorView(message: state.errorMessage, onRetry: _reload);
            }
            if (state.birds.isEmpty) {
              return const _EmptyView();
            }
            return _CategoryAnalyticsGrid(
              birds: state.birds,
              onCategoryTap: _openCategory,
            );
          },
        ),
      ),
    );
  }

  String? _quotaMessage(ActivePedigreePackageModel? activePackage) {
    if (activePackage == null) {
      return AppLocalizations.of(context).pedigreePackagesNoActiveMessage;
    }
    if (!activePackage.isExhausted) return null;
    return localizedText(
      ar:
          'لقد استنفدت حصة الطيور في باقة "${activePackage.package.name}". '
          'جدد الباقة لإضافة المزيد من الطيور.',
      en:
          'You have used up the bird quota in your "${activePackage.package.name}" '
          'package. Renew it to add more birds.',
    );
  }

  Widget _buildActionBar(
    AppLocalizations l, {
    required bool canAdd,
    String? quotaMessage,
  }) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (quotaMessage != null) ...[
            _QuotaBanner(message: quotaMessage, onRenew: _openPedigreePackages),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: canAdd ? _openPedigreeUpload : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.document_scanner_outlined),
                  label: Text(l.pedigreeScanAi),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: canAdd ? () => _openForm() : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.add),
                  label: Text(l.pedigreeAddBirdTitle),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryAnalyticsGrid extends StatelessWidget {
  final List<PedigreeBirdModel> birds;
  final ValueChanged<PedigreeOption> onCategoryTap;

  const _CategoryAnalyticsGrid({
    required this.birds,
    required this.onCategoryTap,
  });

  @override
  Widget build(BuildContext context) {
    final byStatus = <String, List<PedigreeBirdModel>>{};
    for (final bird in birds) {
      final status = bird.status.isEmpty ? 'stock' : bird.status;
      byStatus.putIfAbsent(status, () => []).add(bird);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CategoryTile(
            label: _kAllBirdsOption.label,
            count: birds.length,
            genderCounts: PedigreeGenderCounts.fromBirds(birds),
            color: AppColors.primary,
            imageAsset: _kAllBirdsImage,
            onTap: () => onCategoryTap(_kAllBirdsOption),
          ),
          for (final option in PedigreeRef.statuses) ...[
            const SizedBox(height: 12),
            _CategoryTile(
              label: option.label,
              count: (byStatus[option.value] ?? const []).length,
              genderCounts: PedigreeGenderCounts.fromBirds(
                byStatus[option.value] ?? const [],
              ),
              color: _categoryColor(option.value),
              imageAsset: _kCategoryImages[option.value],
              onTap: () => onCategoryTap(option),
            ),
          ],
        ],
      ),
    );
  }

  static Color _categoryColor(String status) => switch (status) {
    'stock' => AppColors.primary,
    'flying' => AppColors.blue,
    'dead' => AppColors.textSecondary,
    'lost' => AppColors.orange,
    'sold' => AppColors.purple,
    'lost_olr' => AppColors.error,
    'active_olr' => const Color(0xFFC9A227),
    _ => AppColors.primary,
  };
}

/// Full-width row card: the category artwork fills the whole tile as a
/// background, with the label/count overlaid in a green pill for legibility.
class _CategoryTile extends StatelessWidget {
  final String label;
  final int count;
  final PedigreeGenderCounts genderCounts;
  final Color color;
  final String? imageAsset;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.label,
    required this.count,
    required this.genderCounts,
    required this.color,
    this.imageAsset,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          height: 160,
          child: Stack(
            fit: StackFit.expand,
            children: [
              imageAsset == null
                  ? ColoredBox(color: color)
                  : Image.asset(imageAsset!, fit: BoxFit.cover),
              PositionedDirectional(
                top: 12,
                end: 12,
                child: PedigreeGenderBadgeRow(counts: genderCounts),
              ),
              PositionedDirectional(
                start: 16,
                bottom: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$count',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuotaBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRenew;

  const _QuotaBanner({required this.message, required this.onRenew});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.orange.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.orange,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          TextButton(
            onPressed: onRenew,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: Text(
              l.pedigreePackagesRenewCta,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.egg_outlined, size: 44, color: AppColors.textHint),
          SizedBox(height: 12),
          Text(l.noBirdsYet, style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String? message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 40, color: AppColors.error),
          const SizedBox(height: 10),
          Text(
            message ?? l.errorOccurred7,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          TextButton(onPressed: onRetry, child: Text(l.retry)),
        ],
      ),
    );
  }
}
