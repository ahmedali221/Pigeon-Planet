import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../subscriptions/services/addon_access.dart';
import '../../model/pedigree_bird_model.dart';
import '../../model/pedigree_reference_data.dart';
import '../../viewmodel/pedigree_birds_bloc.dart';
import '../../viewmodel/pedigree_birds_event.dart';
import '../../viewmodel/pedigree_birds_state.dart';
import '../widgets/loft_action_button.dart';
import '../widgets/pedigree_bird_card.dart';
import '../widgets/pedigree_gender_stats.dart';
import 'pedigree_bird_detail_page.dart';
import 'pedigree_bird_form_page.dart';
import 'pedigrees_page.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

const PedigreeOption _kAnyOption = PedigreeOption('', 'All', 'الكل');

/// Bird list scoped to a single loft drawer category (status or "all").
/// [statusFilter] empty shows every bird regardless of status.
class LoftFilteredBirdsPage extends StatelessWidget {
  final String title;
  final String statusFilter;

  const LoftFilteredBirdsPage({
    super.key,
    required this.title,
    this.statusFilter = '',
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<PedigreeBirdsBloc>()
            ..add(PedigreeBirdsRequested(status: statusFilter)),
      child: _LoftFilteredBirdsView(title: title, initialStatus: statusFilter),
    );
  }
}

class _LoftFilteredBirdsView extends StatefulWidget {
  final String title;
  final String initialStatus;

  const _LoftFilteredBirdsView({
    required this.title,
    required this.initialStatus,
  });

  @override
  State<_LoftFilteredBirdsView> createState() => _LoftFilteredBirdsViewState();
}

class _LoftFilteredBirdsViewState extends State<_LoftFilteredBirdsView> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  String _sex = '';
  late String _status = widget.initialStatus;

  bool get _allowStatusFilter => widget.initialStatus.isEmpty;

  // With no explicit status chosen, "all" means all owned/tracked birds —
  // ancestor-only pedigree-chain placeholders are excluded unless the user
  // explicitly picks "اهالي الطيور" from the status filter.
  List<PedigreeBirdModel> _visibleBirds(List<PedigreeBirdModel> birds) =>
      _status.isEmpty
      ? birds.where((b) => b.status != 'ancestor').toList()
      : birds;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    context.read<PedigreeBirdsBloc>().add(
      PedigreeBirdsRequested(
        search: _searchController.text.trim(),
        sex: _sex,
        status: _status,
      ),
    );
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _applyFilters);
  }

  // Creating a new bird (not editing) is proactively gated on bird quota —
  // mirrors MyBirdsPage's gate so the user finds out before filling out the
  // whole form, not after a backend rejection.
  Future<void> _openForm([PedigreeBirdModel? initial]) async {
    if (initial == null) {
      final hasQuota = await ensureBirdQuotaAccess(context);
      if (!mounted || !hasQuota) return;
    }
    final bloc = context.read<PedigreeBirdsBloc>();
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: PedigreeBirdFormPage(initial: initial),
        ),
      ),
    );
    if (!mounted) return;
    _applyFilters();
  }

  Future<void> _openPedigreeUpload() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PedigreesPage(documentsOnly: true),
      ),
    );
    if (!mounted) return;
    _applyFilters();
  }

  Future<void> _openFilterSheet() async {
    var pendingSex = _sex;
    var pendingStatus = _status;

    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  localizedText(ar: 'الفلاتر', en: 'Filters'),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  AppLocalizations.of(context).gender,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final option in [_kAnyOption, ...PedigreeRef.sexes])
                      ChoiceChip(
                        label: Text(option.label),
                        selected: pendingSex == option.value,
                        selectedColor: AppColors.primaryLight,
                        labelStyle: TextStyle(
                          color: pendingSex == option.value
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          fontWeight: pendingSex == option.value
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                        onSelected: (_) =>
                            setSheetState(() => pendingSex = option.value),
                      ),
                  ],
                ),
                if (_allowStatusFilter) ...[
                  const SizedBox(height: 16),
                  Text(
                    localizedText(ar: 'الحالة', en: 'Status'),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final option in [
                        _kAnyOption,
                        ...PedigreeRef.statuses,
                      ])
                        ChoiceChip(
                          label: Text(option.label),
                          selected: pendingStatus == option.value,
                          selectedColor: AppColors.primaryLight,
                          labelStyle: TextStyle(
                            color: pendingStatus == option.value
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            fontWeight: pendingStatus == option.value
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          onSelected: (_) =>
                              setSheetState(() => pendingStatus = option.value),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _sex = '';
                            _status = widget.initialStatus;
                          });
                          _applyFilters();
                          Navigator.pop(sheetContext);
                        },
                        child: Text(AppLocalizations.of(context).clear),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                        ),
                        onPressed: () {
                          setState(() {
                            _sex = pendingSex;
                            _status = pendingStatus;
                          });
                          _applyFilters();
                          Navigator.pop(sheetContext);
                        },
                        child: Text(AppLocalizations.of(context).applyFilter),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final hasActiveFilter =
        _sex.isNotEmpty || (_allowStatusFilter && _status.isNotEmpty);

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        title: widget.title,
        showCartAction: false,
        actions: [
          IconButton(
            icon: Icon(
              Icons.filter_list_rounded,
              color: hasActiveFilter ? Colors.amberAccent : Colors.white,
            ),
            onPressed: _openFilterSheet,
          ),
        ],
      ),
      bottomNavigationBar: _buildActionBar(l),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: _searchController,
                textAlign: TextAlign.start,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: localizedText(
                    ar: 'ابحث بالاسم أو رقم الحلقة',
                    en: 'Search by name or ring number',
                  ),
                  hintStyle: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 13,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textHint,
                    size: 20,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          if (hasActiveFilter)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (_sex.isNotEmpty)
                    _ActiveFilterChip(
                      label:
                          '${l.gender}: ${PedigreeRef.label(PedigreeRef.sexes, _sex)}',
                      onRemove: () {
                        setState(() => _sex = '');
                        _applyFilters();
                      },
                    ),
                  if (_allowStatusFilter && _status.isNotEmpty)
                    _ActiveFilterChip(
                      label:
                          '${l.birdStatus}: ${PedigreeRef.label(PedigreeRef.statuses, _status)}',
                      onRemove: () {
                        setState(() => _status = '');
                        _applyFilters();
                      },
                    ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _sex = '';
                        _status = widget.initialStatus;
                      });
                      _applyFilters();
                    },
                    child: Text(
                      l.clear,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          BlocBuilder<PedigreeBirdsBloc, PedigreeBirdsState>(
            buildWhen: (prev, curr) => prev.birds != curr.birds,
            builder: (context, state) {
              final birds = _visibleBirds(state.birds);
              if (birds.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: PedigreeGenderStatsCard(
                  counts: PedigreeGenderCounts.fromBirds(birds),
                  activeSex: _sex,
                  onSexTap: (sex) {
                    setState(() => _sex = sex);
                    _applyFilters();
                  },
                ),
              );
            },
          ),
          Expanded(
            child: BlocBuilder<PedigreeBirdsBloc, PedigreeBirdsState>(
              builder: (context, state) {
                final birds = _visibleBirds(state.birds);
                if (state.status == PedigreeBirdsStatus.loading &&
                    birds.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status == PedigreeBirdsStatus.error &&
                    birds.isEmpty) {
                  return Center(
                    child: Text(
                      state.errorMessage ?? l.errorOccurred,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  );
                }
                if (birds.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          hasActiveFilter ? l.noBirdsWithFilter : l.noBirdsYet,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (!hasActiveFilter) ...[
                          const SizedBox(height: 8),
                          Text(
                            l.addBirdsToAuctionsAndMarket,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: birds.length,
                  itemBuilder: (context, i) {
                    final bird = birds[i];
                    return PedigreeBirdCard(
                      bird: bird,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BlocProvider.value(
                            value: context.read<PedigreeBirdsBloc>(),
                            child: PedigreeBirdDetailPage(bird: bird),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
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

class _ActiveFilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;

  const _ActiveFilterChip({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(
              Icons.close_rounded,
              size: 14,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
