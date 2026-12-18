import '../../../app_ads/view/widgets/popup_ad_host.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/utils/repaint_boundary_exporter.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../../home/view/widgets/welcome_tape_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../../core/utils/file_bytes_exporter.dart';
import '../../model/race_model.dart';
import '../race_results_pdf_exporter.dart';
import '../../model/races_repository.dart';
import '../../viewmodel/races_bloc.dart';
import '../widgets/export_format_sheet.dart';
import '../widgets/race_results_export_view.dart';
import 'race_detail_page.dart';

class RacesPage extends StatelessWidget {
  const RacesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RacesBloc>()..add(const RacesStarted()),
      child: const _RacesView(),
    );
  }
}

class _RacesView extends StatefulWidget {
  const _RacesView();

  @override
  State<_RacesView> createState() => _RacesViewState();
}

class _RacesViewState extends State<_RacesView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<RacesBloc>().add(const RacesFilterOptionsRequested());
      }
    });
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    final raceType = _tabController.index == 0 ? RaceType.club : RaceType.olr;
    context.read<RacesBloc>().add(RacesTypeChanged(raceType));
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        title: l10n.raceResults,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          tabs: [
            Tab(text: l10n.clubRaces),
            Tab(text: l10n.olrRaces),
          ],
        ),
      ),
      body: PopupAdHost(
        screen: 'results',
        child: Column(
          children: [
            const WelcomeTapeBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: const [_ClubFilterTab(), _OlrFilterTab()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Club Races Tab ────────────────────────────────────────────────────────────

class _ClubFilterTab extends StatefulWidget {
  const _ClubFilterTab();

  @override
  State<_ClubFilterTab> createState() => _ClubFilterTabState();
}

class _ClubFilterTabState extends State<_ClubFilterTab> {
  final _rankCtrl = TextEditingController();
  final _birdCtrl = TextEditingController();
  // Autocomplete-driven fields (no TextEditingController needed)
  String _country = '';
  String _club = '';
  String _station = '';
  String _competitorName = '';
  String _selectedYear = '';
  int _resetKey = 0;

  // Cascading filters: top to bottom. Picking a value narrows the lists below
  // it (and clears what was already chosen there).
  static const _cascade = [
    'season_year',
    'station_name',
    'country',
    'club_name',
  ];
  final _picked = <String, String>{};
  // Bumping one counter rebuilds, and so clears, just that field.
  final _fieldResets = <String, int>{};

  Key _fieldKey(String name) =>
      ValueKey('${name}_${_resetKey}_${_fieldResets[name] ?? 0}');

  void _setValue(String name, String value) {
    switch (name) {
      case 'season_year':
        _selectedYear = value;
      case 'station_name':
        _station = value;
      case 'country':
        _country = value;
      case 'club_name':
        _club = value;
    }
  }

  void _commitPick(String name, String value) {
    final v = value.trim();
    if ((_picked[name] ?? '') == v) return;
    setState(() {
      _picked[name] = v;
      for (final lower in _cascade.sublist(_cascade.indexOf(name) + 1)) {
        _picked.remove(lower);
        _fieldResets[lower] = (_fieldResets[lower] ?? 0) + 1;
        _setValue(lower, '');
      }
    });
    context.read<RacesBloc>().add(
      RacesFilterOptionsNarrowed({
        for (final e in _picked.entries)
          if (e.value.isNotEmpty) e.key: e.value,
      }),
    );
  }

  @override
  void dispose() {
    _rankCtrl.dispose();
    _birdCtrl.dispose();
    super.dispose();
  }

  void _search() {
    context.read<RacesBloc>().add(
      RacesFilterSearchRequested(
        rank: _rankCtrl.text.trim(),
        country: _country,
        clubName: _club,
        competitorName: _competitorName,
        seasonYear: _selectedYear,
        stationName: _station,
        birdNumber: _birdCtrl.text.trim(),
      ),
    );
  }

  void _clear() {
    _rankCtrl.clear();
    _birdCtrl.clear();
    setState(() {
      _country = '';
      _club = '';
      _station = '';
      _competitorName = '';
      _selectedYear = '';
      _picked.clear();
      _fieldResets.clear();
      _resetKey++;
    });
    final bloc = context.read<RacesBloc>();
    bloc.add(const RacesFilterOptionsNarrowed({}));
    bloc.add(const RacesStarted());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<RacesBloc, RacesState>(
      buildWhen: (prev, curr) =>
          prev.filterOptions != curr.filterOptions ||
          prev.filterOptionsStatus != curr.filterOptionsStatus,
      builder: (context, state) {
        final opts = state.filterOptions;
        final loading =
            state.filterOptionsStatus == RacesFilterOptionsStatus.loading;
        return _FilterScrollLayout(
          onSearch: _search,
          filterChildren: [
            _SeasonDropdownField(
              key: _fieldKey('season_year'),
              selectedYear: _selectedYear,
              availableYears: opts.seasonYears,
              onPicked: (y) {
                setState(() => _selectedYear = y);
                _commitPick('season_year', y);
              },
            ),
            const SizedBox(height: 10),
            _AutocompleteField(
              key: _fieldKey('station_name'),
              label: l10n.station,
              icon: Icons.train_rounded,
              options: opts.stationNames,
              isLoading: loading,
              onChanged: (v) => _station = v,
              onPicked: (v) => _commitPick('station_name', v),
              onSubmitted: _search,
            ),
            const SizedBox(height: 10),
            _AutocompleteField(
              key: _fieldKey('country'),
              label: l10n.country,
              icon: Icons.flag_rounded,
              options: opts.countries,
              isLoading: loading,
              onChanged: (v) => _country = v,
              onPicked: (v) => _commitPick('country', v),
              onSubmitted: _search,
            ),
            const SizedBox(height: 10),
            _AutocompleteField(
              key: _fieldKey('club_name'),
              label: l10n.clubNameLabel,
              icon: Icons.shield_rounded,
              options: opts.clubNames,
              isLoading: loading,
              onChanged: (v) => _club = v,
              onPicked: (v) => _commitPick('club_name', v),
              onSubmitted: _search,
            ),
            const SizedBox(height: 10),
            _AutocompleteField(
              key: ValueKey('competitor_club_$_resetKey'),
              label: l10n.competitorNameLabel,
              icon: Icons.person_rounded,
              options: opts.competitorNames,
              isLoading: loading,
              onChanged: (v) => _competitorName = v,
              onSubmitted: _search,
            ),
            const SizedBox(height: 10),
            _FilterField(
              controller: _rankCtrl,
              label: l10n.rankLabel,
              icon: Icons.emoji_events_rounded,
              keyboardType: TextInputType.number,
              digitsOnly: true,
              onSubmitted: _search,
            ),
            const SizedBox(height: 10),
            _FilterField(
              controller: _birdCtrl,
              label: l10n.birdRingLabel,
              icon: Icons.flutter_dash_rounded,
              onSubmitted: _search,
            ),
            const SizedBox(height: 14),
            _ActionButtons(onSearch: _search, onClear: _clear),
          ],
        );
      },
    );
  }
}

// ── OLR Tab ───────────────────────────────────────────────────────────────────

class _OlrFilterTab extends StatefulWidget {
  const _OlrFilterTab();

  @override
  State<_OlrFilterTab> createState() => _OlrFilterTabState();
}

class _OlrFilterTabState extends State<_OlrFilterTab> {
  final _rankCtrl = TextEditingController();
  final _birdCtrl = TextEditingController();
  String _pointName = '';
  String _resultStationName = '';
  String _resultSeason = '';
  String _competitorName = '';
  int _resetKey = 0;

  // Cascading filters: season -> point -> station. Picking a value narrows
  // the lists below it (and clears what was already chosen there).
  static const _cascade = [
    'result_season',
    'point_name',
    'result_station_name',
  ];
  final _picked = <String, String>{};
  final _fieldResets = <String, int>{};

  Key _fieldKey(String name) =>
      ValueKey('${name}_${_resetKey}_${_fieldResets[name] ?? 0}');

  void _setValue(String name, String value) {
    switch (name) {
      case 'result_season':
        _resultSeason = value;
      case 'point_name':
        _pointName = value;
      case 'result_station_name':
        _resultStationName = value;
    }
  }

  void _commitPick(String name, String value) {
    final v = value.trim();
    if ((_picked[name] ?? '') == v) return;
    setState(() {
      _picked[name] = v;
      for (final lower in _cascade.sublist(_cascade.indexOf(name) + 1)) {
        _picked.remove(lower);
        _fieldResets[lower] = (_fieldResets[lower] ?? 0) + 1;
        _setValue(lower, '');
      }
    });
    context.read<RacesBloc>().add(
      RacesFilterOptionsNarrowed({
        for (final e in _picked.entries)
          if (e.value.isNotEmpty) e.key: e.value,
      }),
    );
  }

  @override
  void dispose() {
    _rankCtrl.dispose();
    _birdCtrl.dispose();
    super.dispose();
  }

  void _search() {
    context.read<RacesBloc>().add(
      RacesFilterSearchRequested(
        rank: _rankCtrl.text.trim(),
        pointName: _pointName,
        resultStationName: _resultStationName,
        resultSeason: _resultSeason,
        competitorName: _competitorName,
        birdNumber: _birdCtrl.text.trim(),
      ),
    );
  }

  void _clear() {
    _rankCtrl.clear();
    _birdCtrl.clear();
    setState(() {
      _pointName = '';
      _resultStationName = '';
      _resultSeason = '';
      _competitorName = '';
      _picked.clear();
      _fieldResets.clear();
      _resetKey++;
    });
    final bloc = context.read<RacesBloc>();
    bloc.add(const RacesFilterOptionsNarrowed({}));
    bloc.add(const RacesStarted());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<RacesBloc, RacesState>(
      buildWhen: (prev, curr) =>
          prev.filterOptions != curr.filterOptions ||
          prev.filterOptionsStatus != curr.filterOptionsStatus,
      builder: (context, state) {
        final opts = state.filterOptions;
        final loading =
            state.filterOptionsStatus == RacesFilterOptionsStatus.loading;
        return _FilterScrollLayout(
          onSearch: _search,
          filterChildren: [
            // Single season field: the backend's result_season filter
            // matches the result's own season, else the race season_year.
            _AutocompleteField(
              key: _fieldKey('result_season'),
              label: l10n.olrSeasonLabel,
              icon: Icons.event_repeat_rounded,
              options: opts.resultSeasons.map((s) => '$s').toList(),
              isLoading: loading,
              onChanged: (v) => _resultSeason = v,
              onPicked: (v) => _commitPick('result_season', v),
              onSubmitted: _search,
            ),
            const SizedBox(height: 10),
            _AutocompleteField(
              key: _fieldKey('point_name'),
              label: l10n.pointNameLabel,
              icon: Icons.place_rounded,
              options: opts.pointNames,
              isLoading: loading,
              onChanged: (v) => _pointName = v,
              onPicked: (v) => _commitPick('point_name', v),
              onSubmitted: _search,
            ),
            const SizedBox(height: 10),
            _AutocompleteField(
              key: _fieldKey('result_station_name'),
              label: l10n.olrStationNameLabel,
              icon: Icons.train_rounded,
              options: opts.resultStationNames,
              isLoading: loading,
              onChanged: (v) => _resultStationName = v,
              onPicked: (v) => _commitPick('result_station_name', v),
              onSubmitted: _search,
            ),
            const SizedBox(height: 10),
            _AutocompleteField(
              key: ValueKey('competitor_olr_$_resetKey'),
              label: l10n.competitorNameLabel,
              icon: Icons.person_rounded,
              options: opts.competitorNames,
              isLoading: loading,
              onChanged: (v) => _competitorName = v,
              onSubmitted: _search,
            ),
            const SizedBox(height: 10),
            _FilterField(
              controller: _rankCtrl,
              label: l10n.rankLabel,
              icon: Icons.emoji_events_rounded,
              keyboardType: TextInputType.number,
              digitsOnly: true,
              onSubmitted: _search,
            ),
            const SizedBox(height: 10),
            _FilterField(
              controller: _birdCtrl,
              label: l10n.birdRingLabel,
              icon: Icons.flutter_dash_rounded,
              onSubmitted: _search,
            ),
            const SizedBox(height: 14),
            _ActionButtons(onSearch: _search, onClear: _clear),
          ],
        );
      },
    );
  }
}

// ── Unified scroll layout ─────────────────────────────────────────────────────

class _FilterScrollLayout extends StatefulWidget {
  final List<Widget> filterChildren;
  final VoidCallback onSearch;

  const _FilterScrollLayout({
    super.key,
    required this.filterChildren,
    required this.onSearch,
  });

  @override
  State<_FilterScrollLayout> createState() => _FilterScrollLayoutState();
}

class _FilterScrollLayoutState extends State<_FilterScrollLayout> {
  bool _selectionMode = false;
  Set<int> _selectedIds = {};
  bool _bulkBusy = false;
  bool _selectAllLoading = false;

  final _scrollController = ScrollController();
  final _filterCardKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // Pressing the filter button or Enter on a filter field should bring the
  // results into view instead of leaving them below the fold under the
  // filter card — scrolls just past the card's current height.
  void scrollToResults() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final box =
          _filterCardKey.currentContext?.findRenderObject() as RenderBox?;
      if (box == null) return;
      final target = box.size.height.clamp(
        0.0,
        _scrollController.position.maxScrollExtent,
      );
      _scrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    });
  }

  void _toggleSelectionMode() {
    setState(() {
      _selectionMode = !_selectionMode;
      _selectedIds = {};
    });
  }

  void _toggleSelected(int id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _selectAll(List<RaceResultModel> results) {
    setState(() => _selectedIds = results.map((r) => r.id).toSet());
  }

  String? _nullable(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  // A result opened from a by-name search should show that person's rows in
  // the race, not the whole race leaderboard.
  String? _searchedCompetitor(RacesState state, RaceResultModel result) {
    final name = result.competitorName.trim();
    if (name.isEmpty) return null;
    if (state.competitorNameFilter.trim().isNotEmpty) return name;
    final query =
        (state.resultSearchQuery.isNotEmpty
                ? state.resultSearchQuery
                : state.searchQuery)
            .trim()
            .toLowerCase();
    if (query.isNotEmpty && name.toLowerCase().contains(query)) return name;
    return null;
  }

  // "Select all" on the filtered search means every result matching the
  // current filter, not just whatever pagination has loaded into view so
  // far — walks every remaining page itself, pushes the full set into bloc
  // state (so it's visible/downloadable, not just selected invisibly), then
  // selects it all.
  Future<void> _selectAllFiltered(
    RacesState state,
    List<RaceResultModel> loaded,
  ) async {
    if (!state.resultSearchHasMore) {
      _selectAll(loaded);
      return;
    }
    setState(() => _selectAllLoading = true);
    final repository = sl<RacesRepository>();
    var all = loaded;
    var page = state.resultSearchCurrentPage;
    var hasMore = true;
    while (hasMore) {
      page += 1;
      final result = await repository.searchResults(
        raceType: state.raceType == RaceType.club ? 'CLUB' : 'OLR',
        birdRingNumber: _nullable(state.birdNumberFilter),
        clubName: _nullable(state.clubFilter),
        country: _nullable(state.countryFilter),
        seasonYear: _nullable(state.seasonYearFilter),
        stationName: _nullable(state.stationNameFilter),
        rank: _nullable(state.rankFilter),
        pointName: _nullable(state.pointNameFilter),
        competitorName: _nullable(state.competitorNameFilter),
        resultStationName: _nullable(state.resultStationNameFilter),
        resultSeason: _nullable(state.resultSeasonFilter),
        page: page,
      );
      hasMore = result.fold((_) => false, (p) {
        all = [...all, ...p.results];
        return p.hasMore;
      });
    }
    if (!mounted) return;
    context.read<RacesBloc>().add(RacesGlobalResultsReplaced(all));
    _selectAll(all);
    setState(() => _selectAllLoading = false);
  }

  // Off-screen render at full height — every selected row lands in the
  // image, not just what fits on one screen.
  Future<Uint8List?> _captureBulkExport(
    List<RaceResultModel> selected,
    String raceType,
  ) {
    return RepaintBoundaryExporter.captureWidget(
      RaceResultsExportView(
        raceType: raceType,
        title: AppLocalizations.of(context).raceResults,
        includeRaceColumn: true,
        results: selected,
        generatedAt: DateTime.now(),
      ),
      context: context,
    );
  }

  Future<void> _downloadSelected(
    RacesState state,
    List<RaceResultModel> results,
  ) async {
    if (_bulkBusy) return;
    final selected = results.where((r) => _selectedIds.contains(r.id)).toList();
    if (selected.isEmpty) return;
    // The whole filtered set (e.g. every result of a point) is a long sheet —
    // as a PNG it pixelates once zoomed, so it always exports as a vector
    // PDF. Image stays an option only for a partial selection.
    final wholeSetSelected =
        selected.length > 1 &&
        !state.resultSearchHasMore &&
        selected.length == results.length;
    final format = wholeSetSelected
        ? ExportFormat.pdf
        : await showExportFormatSheet(context);
    if (format == null || !mounted) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _bulkBusy = true);
    try {
      final raceType = state.raceType == RaceType.club ? 'CLUB' : 'OLR';
      final Uint8List bytes;
      final String extension;
      if (format == ExportFormat.image) {
        final captured = await _captureBulkExport(selected, raceType);
        if (captured == null || !mounted) {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(l10n.saveFailed)));
          }
          return;
        }
        bytes = captured;
        extension = 'png';
      } else {
        bytes = await RaceResultsPdfExporter.build(
          context: context,
          raceType: raceType,
          title: l10n.raceResults,
          includeRaceColumn: true,
          results: selected,
          generatedAt: DateTime.now(),
        );
        extension = 'pdf';
      }
      if (!mounted) return;
      final saved = await FileBytesExporter.saveAs(
        bytes,
        suggestedFileName:
            'race_results_selected_${DateTime.now().millisecondsSinceEpoch}',
        extension: extension,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(saved ? l10n.saveSuccess : l10n.saveCancelled),
          backgroundColor: saved ? Colors.green : null,
          behavior: SnackBarBehavior.floating,
        ),
      );
      if (saved) {
        setState(() {
          _selectionMode = false;
          _selectedIds = {};
        });
      }
    } catch (e, st) {
      debugPrint('Bulk export failed: $e\n$st');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.saveFailed)));
    } finally {
      if (mounted) setState(() => _bulkBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: BlocConsumer<RacesBloc, RacesState>(
          // The scroll can only reach past the filter card once the result
          // sliver has actually grown past it — scrolling the instant the
          // button/Enter is pressed is a no-op, since the loading/prompt
          // state is sized to exactly fill the remaining viewport (nothing
          // to scroll into yet). So the trigger is the search *completing*
          // (status flips to loaded/error), not the press itself.
          listenWhen: (prev, curr) => prev.status != curr.status,
          listener: (context, state) {
            if (state.status == RacesStatus.loaded ||
                state.status == RacesStatus.error) {
              scrollToResults();
            }
          },
          buildWhen: (prev, curr) =>
              prev.status != curr.status ||
              prev.globalSearchResults != curr.globalSearchResults ||
              prev.errorMessage != curr.errorMessage ||
              prev.resultSearchHasMore != curr.resultSearchHasMore ||
              prev.resultSearchLoadingMore != curr.resultSearchLoadingMore,
          builder: (context, state) {
            final showSelectionBar =
                _selectionMode &&
                state.status == RacesStatus.loaded &&
                state.globalSearchResults.isNotEmpty;
            return Stack(
              children: [
                CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    SliverToBoxAdapter(
                      child: Container(
                        key: _filterCardKey,
                        margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: widget.filterChildren,
                        ),
                      ),
                    ),
                    ..._buildResultSlivers(context, state, l10n),
                  ],
                ),
                if (showSelectionBar)
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: _BulkDownloadBar(
                      selectedCount: _selectedIds.length,
                      busy: _bulkBusy,
                      onDownload: () =>
                          _downloadSelected(state, state.globalSearchResults),
                      onCancel: _toggleSelectionMode,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildResultSlivers(
    BuildContext context,
    RacesState state,
    AppLocalizations l10n,
  ) {
    Widget fillWith(Widget child) =>
        SliverFillRemaining(hasScrollBody: false, child: child);

    if (state.status == RacesStatus.loading) {
      return [fillWith(const Center(child: CircularProgressIndicator()))];
    }
    if (state.status == RacesStatus.error) {
      return [
        fillWith(
          _ErrorView(
            message: state.errorMessage ?? l10n.errorOccurred,
            onRetry: widget.onSearch,
          ),
        ),
      ];
    }
    if (state.status == RacesStatus.initial) {
      return [fillWith(_EmptyPrompt(message: l10n.filterSearchPrompt))];
    }
    if (state.globalSearchResults.isEmpty) {
      return [fillWith(_EmptyView(message: l10n.noMatchingResults))];
    }

    final results = state.globalSearchResults;
    final hasFooter =
        state.resultSearchHasMore || state.resultSearchLoadingMore;
    final count = results.length + (hasFooter ? 1 : 0);
    final raceType = state.raceType == RaceType.club ? 'CLUB' : 'OLR';

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _toggleSelectionMode,
              icon: Icon(
                _selectionMode ? Icons.close_rounded : Icons.checklist_rounded,
                size: 18,
              ),
              label: Text(
                _selectionMode ? l10n.cancelSelection : l10n.selectResults,
              ),
            ),
          ),
        ),
      ),
      if (_selectionMode)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _selectAllLoading
                    ? null
                    : () => _selectAllFiltered(state, results),
                icon: _selectAllLoading
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const SizedBox.shrink(),
                label: Text(l10n.selectAllResults),
              ),
            ),
          ),
        ),
      SliverPadding(
        padding: EdgeInsets.fromLTRB(16, 4, 16, _selectionMode ? 88 : 24),
        sliver: SliverList.separated(
          itemCount: count,
          separatorBuilder: (_, i) => const SizedBox(height: 8),
          itemBuilder: (ctx, i) {
            if (i == results.length) {
              return _LoadMoreButton(
                loading: state.resultSearchLoadingMore,
                label: l10n.loadMore,
                onTap: () => ctx.read<RacesBloc>().add(
                  const RaceResultSearchLoadMoreRequested(),
                ),
              );
            }
            final result = results[i];
            return _ResultRow(
              result: result,
              raceType: raceType,
              selectionMode: _selectionMode,
              selected: _selectedIds.contains(result.id),
              onToggleSelected: () => _toggleSelected(result.id),
              onTap: result.raceId != null
                  ? () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BlocProvider.value(
                          value: context.read<RacesBloc>(),
                          child: RaceDetailPage(
                            raceId: result.raceId!,
                            competitorName: _searchedCompetitor(state, result),
                          ),
                        ),
                      ),
                    )
                  : null,
            );
          },
        ),
      ),
    ];
  }
}

class _BulkDownloadBar extends StatelessWidget {
  final int selectedCount;
  final bool busy;
  final VoidCallback onDownload;
  final VoidCallback onCancel;

  const _BulkDownloadBar({
    required this.selectedCount,
    required this.busy,
    required this.onDownload,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      elevation: 6,
      borderRadius: BorderRadius.circular(14),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            IconButton(
              onPressed: busy ? null : onCancel,
              icon: const Icon(Icons.close_rounded),
              color: AppColors.textSecondary,
            ),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: (busy || selectedCount == 0) ? null : onDownload,
                icon: busy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.picture_as_pdf_rounded, size: 18),
                label: Text(l10n.downloadSelectedCount(selectedCount)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Filter input widgets ──────────────────────────────────────────────────────

class _FilterField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool digitsOnly;
  final VoidCallback? onSubmitted;

  const _FilterField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.digitsOnly = false,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: digitsOnly
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
      textAlign: TextAlign.start,
      textInputAction: TextInputAction.search,
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 18, color: AppColors.textSecondary),
        filled: true,
        fillColor: AppColors.pageBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
    );
  }
}

class _AutocompleteField extends StatelessWidget {
  final String label;
  final IconData icon;
  final List<String> options;
  final ValueChanged<String> onChanged;
  // Fires only when a value is committed (picked from the list or cleared),
  // never per keystroke — used to narrow the dropdowns below this one.
  final ValueChanged<String>? onPicked;
  final bool isLoading;
  final VoidCallback? onSubmitted;

  const _AutocompleteField({
    super.key,
    required this.label,
    required this.icon,
    required this.options,
    required this.onChanged,
    this.onPicked,
    this.isLoading = false,
    this.onSubmitted,
  });

  InputDecoration _decoration(BuildContext context) => InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, size: 18, color: AppColors.textSecondary),
    suffixIcon: isLoading
        ? const Padding(
            padding: EdgeInsets.all(12),
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          )
        : null,
    filled: true,
    fillColor: AppColors.pageBackground,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.primary, width: 1.5),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
  );

  @override
  Widget build(BuildContext context) {
    return Autocomplete<String>(
      optionsBuilder: (value) {
        final q = value.text.toLowerCase().trim();
        if (q.isEmpty) return options;
        return options.where((o) => o.toLowerCase().startsWith(q));
      },
      onSelected: (v) {
        onChanged(v);
        onPicked?.call(v);
      },
      fieldViewBuilder: (ctx, ctrl, focusNode, onFieldSubmitted) => TextField(
        controller: ctrl,
        focusNode: focusNode,
        enabled: !isLoading,
        textAlign: TextAlign.start,
        textInputAction: TextInputAction.search,
        onChanged: (v) {
          onChanged(v);
          if (v.isEmpty) onPicked?.call('');
        },
        onSubmitted: (_) {
          onFieldSubmitted();
          onSubmitted?.call();
        },
        decoration: _decoration(ctx),
        // RawAutocomplete hides the options overlay right after a selection
        // and won't reopen it on refocus alone (only on a text change) — so
        // tapping an already-filled field back in to pick a different value
        // silently does nothing. Clearing it on tap forces the full list to
        // reappear.
        onTap: () {
          if (ctrl.text.isNotEmpty) {
            ctrl.clear();
            onChanged('');
            onPicked?.call('');
          }
        },
      ),
      optionsViewBuilder: (ctx, onSelected, opts) => Align(
        alignment: Alignment.topRight,
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(10),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 200),
            child: Scrollbar(
              child: ListView.builder(
                // Do not inherit the page's PrimaryScrollController. This lets
                // the open menu consume vertical drags independently, while
                // the race-results page stays scrollable outside the menu.
                primary: false,
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: opts.length,
                itemBuilder: (_, i) {
                  final opt = opts.elementAt(i);
                  return ListTile(
                    dense: true,
                    title: Text(opt, style: const TextStyle(fontSize: 13)),
                    onTap: () => onSelected(opt),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SeasonDropdownField extends StatelessWidget {
  final String selectedYear;
  final List<int> availableYears;
  final ValueChanged<String> onPicked;

  const _SeasonDropdownField({
    super.key,
    required this.selectedYear,
    required this.availableYears,
    required this.onPicked,
  });

  Future<void> _showYearPickerDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final initial = DateTime(int.tryParse(selectedYear) ?? now.year);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.chooseSeason),
        contentPadding: const EdgeInsets.fromLTRB(0, 12, 0, 0),
        content: SizedBox(
          width: 280,
          height: 280,
          child: YearPicker(
            firstDate: DateTime(2000),
            lastDate: DateTime(now.year + 5),
            selectedDate: initial,
            onChanged: (date) {
              onPicked('${date.year}');
              Navigator.pop(ctx);
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    if (availableYears.isEmpty) {
      await _showYearPickerDialog(context);
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l10n.chooseSeason),
        children: [
          ...availableYears.map(
            (y) => SimpleDialogOption(
              onPressed: () {
                onPicked('$y');
                Navigator.pop(ctx);
              },
              child: Text(
                '$y',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: selectedYear == '$y'
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: selectedYear == '$y'
                      ? AppColors.primary
                      : AppColors.textPrimary,
                ),
              ),
            ),
          ),
          SimpleDialogOption(
            onPressed: () async {
              Navigator.pop(ctx);
              await _showYearPickerDialog(context);
            },
            child: Text(
              l10n.chooseSeason,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasValue = selectedYear.isNotEmpty;
    return GestureDetector(
      onTap: () => _pick(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.pageBackground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: hasValue ? AppColors.primary : Colors.transparent,
            width: hasValue ? 1.5 : 0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              size: 18,
              color: hasValue ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                hasValue ? selectedYear : l10n.season,
                style: TextStyle(
                  fontSize: 16,
                  color: hasValue
                      ? AppColors.textPrimary
                      : Colors.grey.shade500,
                ),
              ),
            ),
            Icon(Icons.arrow_drop_down_rounded, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final VoidCallback onSearch;
  final VoidCallback onClear;

  const _ActionButtons({required this.onSearch, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onSearch,
            icon: const Icon(Icons.search_rounded, size: 18),
            label: Text(l10n.search),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onClear,
            icon: const Icon(Icons.close_rounded, size: 18),
            label: Text(l10n.clearData),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              side: BorderSide(color: AppColors.border),
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Result card ───────────────────────────────────────────────────────────────

class _ResultRow extends StatefulWidget {
  final RaceResultModel result;
  final String raceType;
  final bool selectionMode;
  final bool selected;
  final VoidCallback? onToggleSelected;
  final VoidCallback? onTap;

  const _ResultRow({
    required this.result,
    required this.raceType,
    this.selectionMode = false,
    this.selected = false,
    this.onToggleSelected,
    this.onTap,
  });

  @override
  State<_ResultRow> createState() => _ResultRowState();
}

class _ResultRowState extends State<_ResultRow> {
  bool _busy = false;

  RaceResultModel get result => widget.result;
  VoidCallback? get onTap => widget.onTap;

  String get _fileNameBase =>
      'race_result_${result.raceId ?? result.competitorName.hashCode}';

  // Same export sheet as the PDF (header, row, full detail block),
  // rendered off-screen — not a screenshot of the on-screen card.
  Future<Uint8List?> _captureOrShowError() async {
    final bytes = await RepaintBoundaryExporter.captureWidget(
      RaceResultsExportView(
        raceType: widget.raceType,
        title: result.competitorName,
        results: [result],
        generatedAt: DateTime.now(),
      ),
      context: context,
    );
    if (bytes == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).migratedText199)),
      );
    }
    return bytes;
  }

  Future<void> _save() async {
    if (_busy) return;
    final format = await showExportFormatSheet(context);
    if (format == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final Uint8List bytes;
      final String extension;
      if (format == ExportFormat.image) {
        final captured = await _captureOrShowError();
        if (captured == null || !mounted) return;
        bytes = captured;
        extension = 'png';
      } else {
        bytes = await RaceResultsPdfExporter.build(
          context: context,
          raceType: widget.raceType,
          title: result.competitorName,
          results: [result],
          generatedAt: DateTime.now(),
        );
        extension = 'pdf';
      }
      if (!mounted) return;
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final saved = await FileBytesExporter.saveAs(
        bytes,
        suggestedFileName: '${_fileNameBase}_$timestamp',
        extension: extension,
      );
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(saved ? l10n.saveSuccess : l10n.saveCancelled),
          backgroundColor: saved ? Colors.green : null,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e, st) {
      debugPrint('Result export failed: $e\n$st');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).saveFailed)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final bytes = await _captureOrShowError();
      if (bytes == null || !mounted) return;
      await RepaintBoundaryExporter.share(bytes, fileName: _fileNameBase);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).migratedText199)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: widget.selectionMode ? widget.onToggleSelected : onTap,
      child: RepaintBoundary(
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header: rank + name + country ───────────────────────
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                ),
                child: Row(
                  children: [
                    if (widget.selectionMode) ...[
                      Checkbox(
                        value: widget.selected,
                        activeColor: AppColors.primary,
                        onChanged: (_) => widget.onToggleSelected?.call(),
                      ),
                      const SizedBox(width: 2),
                    ],
                    _RankBadge(rank: result.rank),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            result.competitorName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (result.clubName != null ||
                              result.pointName != null ||
                              result.raceSeasonYear != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              [
                                if (result.clubName != null &&
                                    result.clubName!.isNotEmpty)
                                  result.clubName!,
                                if (result.pointName != null &&
                                    result.pointName!.isNotEmpty)
                                  result.pointName!,
                                if (result.raceSeasonYear != null)
                                  '${result.raceSeasonYear}',
                              ].join(' · '),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (result.country != null &&
                        result.country!.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Text(
                        result.country!,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                    if (widget.selectionMode)
                      const SizedBox.shrink()
                    else if (_busy)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    else
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _RowActionIcon(
                            icon: Icons.share_rounded,
                            tooltip: l10n.share,
                            onTap: _share,
                          ),
                          _RowActionIcon(
                            icon: Icons.download_rounded,
                            tooltip: l10n.save3,
                            onTap: _save,
                          ),
                        ],
                      ),
                    if (!widget.selectionMode && onTap != null) ...[
                      const SizedBox(width: 4),
                      Icon(
                        Icons.chevron_left_rounded,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ],
                ),
              ),
              // ── Station row ─────────────────────────────────────────
              if (result.raceStationName != null &&
                  result.raceStationName!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.train_rounded,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        result.raceStationName!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              // ── Bird ring ────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.flutter_dash_rounded,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l10n.ringLabel(result.birdRingNumber),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              // ── Arrival datetime ─────────────────────────────────────
              if (result.arrivalDatetime.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${l10n.arrivalDateTimeLabel}: ${result.arrivalDatetime}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              const Divider(height: 1, indent: 12, endIndent: 12),
              // ── Metrics grid ─────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.all(10),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _MetricChip(
                      label: l10n.speedUnit,
                      value: result.speed.toStringAsFixed(2),
                      icon: Icons.speed_rounded,
                      highlight: true,
                    ),
                    if (result.distanceKm != null)
                      _MetricChip(
                        label: l10n.distanceKmUnit,
                        value: result.distanceKm!.toStringAsFixed(2),
                        icon: Icons.straighten_rounded,
                      ),
                    if (result.points != null)
                      _MetricChip(
                        label: l10n.racePointsLabel,
                        value: '${result.points}',
                        icon: Icons.stars_rounded,
                      ),
                    if (result.timeDifference != null &&
                        result.timeDifference!.isNotEmpty)
                      _MetricChip(
                        label: l10n.timeDifferenceLabel,
                        value: result.timeDifference!,
                        icon: Icons.timer_outlined,
                      ),
                    if (result.stationName != null &&
                        result.stationName!.isNotEmpty)
                      _MetricChip(
                        label: l10n.olrStationNameLabel,
                        value: result.stationName!,
                        icon: Icons.train_rounded,
                      ),
                    if (result.season != null)
                      _MetricChip(
                        label: l10n.olrSeasonLabel,
                        value: '${result.season}',
                        icon: Icons.calendar_today_rounded,
                      ),
                    if (result.returningBirdsCount != null)
                      _MetricChip(
                        label: l10n.returningBirdsCountLabel,
                        value: '${result.returningBirdsCount}',
                        icon: Icons.groups_rounded,
                      ),
                    if (result.participatingBirdsCount != null)
                      _MetricChip(
                        label: l10n.participatingBirdsCountLabel,
                        value: '${result.participatingBirdsCount}',
                        icon: Icons.groups_2_rounded,
                      ),
                    if (result.totalBirds != null)
                      _MetricChip(
                        label: l10n.totalBirdsLabel,
                        value: '${result.totalBirds}',
                        icon: Icons.flutter_dash_rounded,
                      ),
                    if (result.basketNumber != null)
                      _MetricChip(
                        label: l10n.baskLabel,
                        value: '${result.basketNumber}',
                        icon: Icons.inventory_2_rounded,
                      ),
                  ],
                ),
              ),
              // ── Result lines ─────────────────────────────────────────
              if ((result.resultLines1 != null &&
                      result.resultLines1!.isNotEmpty) ||
                  (result.resultLines2 != null &&
                      result.resultLines2!.isNotEmpty)) ...[
                const Divider(height: 1, indent: 12, endIndent: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      if (result.resultLines1 != null &&
                          result.resultLines1!.isNotEmpty)
                        Expanded(
                          child: _TimeLine(
                            label: l10n.resultLine1Label,
                            value: result.resultLines1!,
                          ),
                        ),
                      if (result.resultLines1 != null &&
                          result.resultLines1!.isNotEmpty &&
                          result.resultLines2 != null &&
                          result.resultLines2!.isNotEmpty)
                        const SizedBox(width: 12),
                      if (result.resultLines2 != null &&
                          result.resultLines2!.isNotEmpty)
                        Expanded(
                          child: _TimeLine(
                            label: l10n.resultLine2Label,
                            value: result.resultLines2!,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RowActionIcon extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _RowActionIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, size: 16, color: AppColors.primary),
        ),
      ),
    );
  }
}

class _RankBadge extends StatelessWidget {
  final int rank;

  const _RankBadge({required this.rank});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: _rankColor(rank),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '$rank',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Color _rankColor(int rank) {
    switch (rank) {
      case 1:
        return const Color(0xFFFFD700);
      case 2:
        return const Color(0xFFC0C0C0);
      case 3:
        return const Color(0xFFCD7F32);
      default:
        return AppColors.primary;
    }
  }
}

class _MetricChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool highlight;

  const _MetricChip({
    required this.label,
    required this.value,
    required this.icon,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.primary.withValues(alpha: 0.08)
            : AppColors.pageBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: highlight ? AppColors.primary : AppColors.textSecondary,
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: highlight ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(width: 3),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeLine extends StatelessWidget {
  final String label;
  final String value;

  const _TimeLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

// ── Utility widgets ───────────────────────────────────────────────────────────

class _EmptyPrompt extends StatelessWidget {
  final String message;

  const _EmptyPrompt({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.filter_alt_outlined,
              size: 64,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 15),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final String message;

  const _EmptyView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.emoji_events_rounded,
              size: 64,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 15),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const _ErrorView({required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: Text(l10n.retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LoadMoreButton extends StatelessWidget {
  final bool loading;
  final String label;
  final VoidCallback onTap;

  const _LoadMoreButton({
    required this.loading,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Center(
        child: loading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : OutlinedButton.icon(
                onPressed: onTap,
                icon: const Icon(Icons.expand_more_rounded, size: 18),
                label: Text(label),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                ),
              ),
      ),
    );
  }
}
