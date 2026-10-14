import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../auth/viewmodel/auth_bloc.dart';
import '../../../insights/viewmodel/loft_overview_cubit.dart';
import '../../../profile/view/widgets/loft_account_switcher_bar.dart';
import '../../../subscriptions/services/addon_access.dart';
import '../../model/pedigree_bird_model.dart';
import '../../model/pedigree_reference_data.dart';
import '../../viewmodel/pedigree_birds_bloc.dart';
import '../../viewmodel/pedigree_birds_event.dart';
import '../../viewmodel/pedigree_birds_state.dart';
import '../widgets/loft_action_button.dart';
import '../widgets/loft_drawer.dart';
import '../widgets/loft_overview_stats_bar.dart';
import '../widgets/pedigree_gender_stats.dart';
import 'loft_filtered_birds_page.dart';
import 'pedigree_bird_form_page.dart';
import 'pedigrees_page.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

/// Illustrative cover image shown on each category tile, keyed by
/// [PedigreeOption.value].
const Map<String, String> _kCategoryImages = {
  'stock': 'assets/entrypage images/استوك.jpg',
  'flying': 'assets/entrypage images/طيران.jpg',
  'dead': 'assets/entrypage images/حمام ميت.png',
  'lost': 'assets/entrypage images/مفقود.jpeg',
  'sold': 'assets/entrypage images/مباع.jpg',
  'active_olr': 'assets/entrypage images/نشط اولر.jpeg',
  'lost_olr': 'assets/entrypage images/مفقود اولر.jpeg',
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
  late final LoftOverviewCubit _loftOverviewCubit;

  @override
  void initState() {
    super.initState();
    _bloc = sl<PedigreeBirdsBloc>()..add(const PedigreeBirdsRequested());
    _loftOverviewCubit = sl<LoftOverviewCubit>()..load();
  }

  @override
  void dispose() {
    _bloc.close();
    _loftOverviewCubit.close();
    super.dispose();
  }

  void _reload() => _bloc.add(const PedigreeBirdsRequested());

  Future<void> _onRefresh() async {
    _bloc.add(const PedigreeBirdsRequested());
    final loftOverviewLoad = _loftOverviewCubit.load();
    await Future.wait([
      _bloc.stream.firstWhere((s) => s.status != PedigreeBirdsStatus.loading),
      loftOverviewLoad,
    ]);
  }

  // Creating a new bird (not editing) is proactively gated on bird quota —
  // mirrors the AI-scan/medication-log add-on gates so the user finds out
  // before filling out the whole form, not after a backend rejection.
  Future<void> _openForm([PedigreeBirdModel? initial]) async {
    if (initial == null) {
      final hasQuota = await ensureBirdQuotaAccess(context);
      if (!mounted || !hasQuota) return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: _bloc,
          child: PedigreeBirdFormPage(initial: initial),
        ),
      ),
    ).then((_) => _reload());
  }

  // LoftFilteredBirdsPage owns its own PedigreeBirdsBloc instance (it needs
  // server-side filtering by status), so edits/deletes made in there — or in
  // any bird detail/edit page pushed from it — never touch this page's
  // _bloc. Reload on return so the category tile counts stay accurate.
  void _openCategory(PedigreeOption option) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LoftFilteredBirdsPage(
          title: option.label,
          statusFilter: option.value,
        ),
      ),
    ).then((_) => _reload());
  }

  void _openPedigreeUpload() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PedigreesPage(documentsOnly: true),
      ),
    ).then((_) => _reload());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _bloc),
        BlocProvider.value(value: _loftOverviewCubit),
      ],
      // The Loft tab stays mounted across the switcher bar's account flip
      // (see shell_scaffold.dart) — initState won't re-fire, so refetch
      // explicitly once the new profile is active.
      child: BlocListener<AuthBloc, AuthState>(
        listenWhen: (prev, curr) =>
            prev is AuthSwitchingProfile && curr is AuthSuccess,
        listener: (_, _) {
          _bloc.add(const PedigreeBirdsRequested());
          _loftOverviewCubit.load();
        },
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
          bottomNavigationBar: _buildActionBar(l),
          body: Column(
            children: [
              const LoftAccountSwitcherBar(),
              BlocBuilder<PedigreeBirdsBloc, PedigreeBirdsState>(
                buildWhen: (previous, current) =>
                    previous.birds.length != current.birds.length,
                builder: (context, birdsState) {
                  return BlocBuilder<LoftOverviewCubit, LoftOverviewState>(
                    builder: (context, overviewState) {
                      final isPlatformStatsLoading =
                          overviewState.status == LoftOverviewStatus.loading &&
                          overviewState.overview == null;
                      final hasPlatformStatsError =
                          overviewState.status == LoftOverviewStatus.error &&
                          overviewState.overview == null;
                      return LoftOverviewStatsBar(
                        subscribersCount:
                            overviewState.overview?.subscribersCount ?? 0,
                        totalBirdsCount:
                            overviewState.overview?.totalBirdsCount ?? 0,
                        isSubscribersLoading: isPlatformStatsLoading,
                        isTotalBirdsLoading: isPlatformStatsLoading,
                        hasError: hasPlatformStatsError,
                        onRetry: hasPlatformStatsError
                            ? () => _loftOverviewCubit.load()
                            : null,
                      );
                    },
                  );
                },
              ),
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _onRefresh,
                  child: BlocBuilder<PedigreeBirdsBloc, PedigreeBirdsState>(
                    builder: (context, state) {
                      if (state.status == PedigreeBirdsStatus.loading &&
                          state.birds.isEmpty) {
                        return _PullToRefreshFallback(
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                      if (state.status == PedigreeBirdsStatus.error &&
                          state.birds.isEmpty) {
                        return _PullToRefreshFallback(
                          child: _ErrorView(
                            message: state.errorMessage,
                            onRetry: _reload,
                          ),
                        );
                      }
                      // Category tiles always render, even with zero birds —
                      // every count and gender badge just reads 0, rather than
                      // hiding the whole grid behind a separate empty state.
                      return _CategoryAnalyticsGrid(
                        birds: state.birds,
                        onCategoryTap: _openCategory,
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionBar(AppLocalizations l) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: LoftActionButton(
              onPressed: _openPedigreeUpload,
              icon: Icons.document_scanner_outlined,
              label: l.pedigreeScanAi,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: LoftActionButton(
              onPressed: () => _openForm(),
              icon: Icons.add,
              label: l.pedigreeAddBirdTitle,
            ),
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
      physics: const AlwaysScrollableScrollPhysics(),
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

/// Makes a non-scrolling child (loading spinner, error view) draggable so
/// [RefreshIndicator] can still be pulled from these states, not just once
/// the category grid has data.
class _PullToRefreshFallback extends StatelessWidget {
  final Widget child;

  const _PullToRefreshFallback({required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [SizedBox(height: constraints.maxHeight, child: child)],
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
