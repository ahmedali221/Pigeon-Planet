import '../../../app_ads/view/widgets/popup_ad_host.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/home_list_controls.dart';
import '../../../home/view/widgets/welcome_tape_bar.dart';
import '../../model/electronic_clock_model.dart';
import '../../viewmodel/clocks_bloc.dart';
import '../widgets/clock_card.dart';
import 'agent_request_page.dart';
import 'clock_detail_page.dart';
import 'my_agent_requests_page.dart';
import 'my_clock_orders_page.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

class ElectronicClocksPage extends StatelessWidget {
  const ElectronicClocksPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ClocksBloc>()
        ..add(ClocksListLoaded())
        ..add(ClockAgentsLoaded()),
      child: const _ClocksView(),
    );
  }
}

class _ClocksView extends StatefulWidget {
  const _ClocksView();

  @override
  State<_ClocksView> createState() => _ClocksViewState();
}

class _ClocksViewState extends State<_ClocksView>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  void _onTabChanged() => setState(() {});

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      body: PopupAdHost(
        screen: 'clocks',
        child: Column(
          children: [
            _ClocksHeader(
              showFilter: _tabController.index == 0,
              onFilterInStock: (val) => context.read<ClocksBloc>().add(
                ClocksListLoaded(
                  search: _searchController.text,
                  inStockOnly: val,
                ),
              ),
            ),
            _ClocksTabBar(controller: _tabController),
            const WelcomeTapeBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _ClocksTabContent(searchController: _searchController),
                  const _AgentsTabContent(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Tab bar ───────────────────────────────────────────────────────────────────

class _ClocksTabBar extends StatelessWidget {
  final TabController controller;

  const _ClocksTabBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: controller,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.primary,
        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        unselectedLabelStyle: const TextStyle(fontSize: 14),
        tabs: [
          Tab(text: AppLocalizations.of(context).alsaaat),
          Tab(text: AppLocalizations.of(context).no79),
        ],
      ),
    );
  }
}

// ── Clocks tab content ────────────────────────────────────────────────────────

class _ClocksTabContent extends StatefulWidget {
  final TextEditingController searchController;

  const _ClocksTabContent({required this.searchController});

  @override
  State<_ClocksTabContent> createState() => _ClocksTabContentState();
}

class _ClocksTabContentState extends State<_ClocksTabContent> {
  String get _allBrandsLabel => AppLocalizations.of(context).klAlmarkat;
  static const _countOptions = [6, 12, 18, 24];

  String _selectedBrand = '';
  bool _searchOpen = false;
  bool _isHorizontal = false;
  int _displayCount = _countOptions.first;

  List<String> _brandOptions(List<ElectronicClockModel> clocks) {
    final brands =
        clocks.map((c) => c.brand).where((b) => b.isNotEmpty).toSet().toList()
          ..sort();
    return [_allBrandsLabel, ...brands];
  }

  List<ElectronicClockModel> _applyBrandFilter(
    List<ElectronicClockModel> clocks,
  ) {
    if (_selectedBrand == _allBrandsLabel) return clocks;
    return clocks.where((c) => c.brand == _selectedBrand).toList();
  }

  void _navigateToClock(BuildContext context, ElectronicClockModel clock) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ClockDetailPage(clockId: clock.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocBuilder<ClocksBloc, ClocksState>(
      buildWhen: (p, c) =>
          p.listStatus != c.listStatus ||
          p.clocks != c.clocks ||
          p.errorMessage != c.errorMessage,
      builder: (context, state) {
        final brandOptions = _brandOptions(state.clocks);
        if (!brandOptions.contains(_selectedBrand)) {
          _selectedBrand = _allBrandsLabel;
        }
        final safeBrand = _selectedBrand;
        final filtered = _applyBrandFilter(state.clocks);
        final isLoading = state.listStatus == ClocksListStatus.loading;
        final isError = state.listStatus == ClocksListStatus.error;

        return SingleChildScrollView(
          padding: const EdgeInsets.only(top: 12, bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Section header ─────────────────────────────────────────────
              HomeSectionHeader(
                title: AppLocalizations.of(context).alsaaatAlilktrwnya,
                leading: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.timer_rounded,
                    color: AppColors.primary,
                    size: 18,
                  ),
                ),
                badgeText: state.clocks.isEmpty
                    ? null
                    : '${state.clocks.length}',
              ),

              const SizedBox(height: 10),

              // ── Filter row ───────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: HomeFilterDropdown(
                        value: safeBrand,
                        options: brandOptions,
                        onChanged: (v) => setState(() => _selectedBrand = v),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Count dropdown — shown only in vertical/grid mode
                    if (!_isHorizontal) ...[
                      HomeCountDropdown(
                        value: _displayCount,
                        options: _countOptions,
                        onChanged: (v) => setState(() => _displayCount = v),
                      ),
                      const SizedBox(width: 8),
                    ],
                    HomeIconToggleButton(
                      icon: _searchOpen
                          ? Icons.close_rounded
                          : Icons.search_rounded,
                      active: _searchOpen,
                      onTap: () => setState(() {
                        _searchOpen = !_searchOpen;
                        if (!_searchOpen) {
                          widget.searchController.clear();
                          context.read<ClocksBloc>().add(
                            ClocksSearchChanged(''),
                          );
                        }
                      }),
                    ),
                    const SizedBox(width: 8),
                    // Layout toggle
                    HomeIconToggleButton(
                      icon: _isHorizontal
                          ? Icons.grid_view_rounded
                          : Icons.view_carousel_rounded,
                      onTap: () =>
                          setState(() => _isHorizontal = !_isHorizontal),
                    ),
                  ],
                ),
              ),

              // ── Search field ─────────────────────────────────────────────────
              if (_searchOpen) ...[
                const SizedBox(height: 8),
                HomeSearchField(
                  controller: widget.searchController,
                  hintText: AppLocalizations.of(context).search5,
                  onChanged: (q) =>
                      context.read<ClocksBloc>().add(ClocksSearchChanged(q)),
                ),
              ],

              const SizedBox(height: 8),

              // ── Count label ────────────────────────────────────────────────────
              HomeResultsCountLabel(
                text: () {
                  final shown = _isHorizontal
                      ? filtered.length
                      : (filtered.length > _displayCount
                            ? _displayCount
                            : filtered.length);
                  return AppLocalizations.of(
                    context,
                  ).view4(shown, state.clocks.length);
                }(),
              ),

              const SizedBox(height: 10),

              // ── Content ────────────────────────────────────────────────────────
              if (isLoading)
                const _ClockSkeletonList()
              else if (isError)
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: _ErrorView(
                    message: state.errorMessage ?? l.errorOccurred7,
                    onRetry: () =>
                        context.read<ClocksBloc>().add(ClocksListLoaded()),
                  ),
                )
              else if (filtered.isEmpty)
                HomeEmptyState(
                  icon: Icons.timer_off_rounded,
                  message: state.clocks.isEmpty
                      ? AppLocalizations.of(context).no80
                      : AppLocalizations.of(context).no81,
                )
              else if (_isHorizontal)
                // ── Horizontal carousel ──────────────────────────────────────────
                HomeResponsiveCarousel(
                  itemCount: filtered.length,
                  itemBuilder: (context, i) => ClockCard(
                    clock: filtered[i],
                    onTap: () => _navigateToClock(context, filtered[i]),
                  ),
                )
              else
                // ── Responsive grid ──────────────────────────────────────────────
                HomeResponsiveGrid(
                  itemCount: filtered.length > _displayCount
                      ? _displayCount
                      : filtered.length,
                  itemBuilder: (context, i) => ClockCard(
                    clock: filtered[i],
                    onTap: () => _navigateToClock(context, filtered[i]),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ── Agents tab content ────────────────────────────────────────────────────────

class _AgentsTabContent extends StatelessWidget {
  const _AgentsTabContent();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocBuilder<ClocksBloc, ClocksState>(
      buildWhen: (p, c) =>
          p.agentsLoading != c.agentsLoading || p.agents != c.agents,
      builder: (context, state) {
        if (state.agentsLoading && state.agents.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        final agents = state.agents;

        return Column(
          children: [
            Expanded(
              child: agents.isEmpty
                  ? const _EmptyAgentsView()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                      itemCount: agents.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => _AgentCard(agent: agents[i]),
                    ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  children: [
                    TextButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const MyAgentRequestsPage(),
                        ),
                      ),
                      icon: const Icon(Icons.fact_check_outlined, size: 18),
                      label: Text(
                        l.myAgencyStatusEntryButton,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const AgentRequestPage(),
                          ),
                        ),
                        icon: const Icon(Icons.badge_outlined, size: 18),
                        label: Text(
                          l.migratedText102,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── Agent card ────────────────────────────────────────────────────────────────

class _AgentCard extends StatelessWidget {
  final ClockAgentModel agent;

  const _AgentCard({required this.agent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.border,
                backgroundImage: agent.imageUrl != null
                    ? NetworkImage(agent.imageUrl!)
                    : null,
                onBackgroundImageError: agent.imageUrl != null
                    ? (_, _) {}
                    : null,
                child: agent.imageUrl == null
                    ? const Icon(
                        Icons.person,
                        size: 24,
                        color: AppColors.textHint,
                      )
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            agent.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.verified_rounded,
                          size: 15,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    _AgentInfoRow(
                      icon: Icons.location_on_outlined,
                      value: agent.governorate,
                    ),
                    _AgentInfoRow(
                      icon: Icons.phone_outlined,
                      value: agent.phoneNumber,
                    ),
                    if (agent.whatsappNumber.isNotEmpty)
                      _AgentInfoRow(
                        icon: Icons.chat_bubble_outline_rounded,
                        value: agent.whatsappNumber,
                      ),
                    if (agent.email.isNotEmpty)
                      _AgentInfoRow(
                        icon: Icons.email_outlined,
                        value: agent.email,
                      ),
                    if (agent.country.isNotEmpty)
                      _AgentInfoRow(
                        icon: Icons.flag_outlined,
                        value: agent.country,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AgentInfoRow extends StatelessWidget {
  final IconData icon;
  final String value;

  const _AgentInfoRow({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Loading skeleton ────────────────────────────────────────────────────────────

class _ClockSkeletonList extends StatelessWidget {
  const _ClockSkeletonList();

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.sizeOf(context).height;
    return SizedBox(
      height: screenH * 0.30,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: 4,
        itemBuilder: (_, _) => const _ClockSkeletonCard(),
      ),
    );
  }
}

class _ClockSkeletonCard extends StatelessWidget {
  const _ClockSkeletonCard();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width * 0.42;
    return Container(
      width: width,
      margin: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _ClocksHeader extends StatefulWidget {
  final ValueChanged<bool> onFilterInStock;
  final bool showFilter;

  const _ClocksHeader({
    required this.onFilterInStock,
    required this.showFilter,
  });

  @override
  State<_ClocksHeader> createState() => _ClocksHeaderState();
}

class _ClocksHeaderState extends State<_ClocksHeader> {
  bool _inStockOnly = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      color: AppColors.primary,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 10,
        bottom: 14,
        right: 20,
        left: 20,
      ),
      child: Row(
        children: [
          AnimatedOpacity(
            opacity: widget.showFilter ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 200),
            child: IgnorePointer(
              ignoring: !widget.showFilter,
              child: GestureDetector(
                onTap: () {
                  setState(() => _inStockOnly = !_inStockOnly);
                  widget.onFilterInStock(_inStockOnly);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _inStockOnly
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    l.migratedText103,
                    style: TextStyle(
                      color: _inStockOnly ? AppColors.primary : Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            l.migratedText104,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Icon(Icons.timer_rounded, color: Colors.white, size: 22),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.receipt_long_outlined, color: Colors.white),
            tooltip: AppLocalizations.of(context).myClockOrdersEntryButton,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const MyClockOrdersPage(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty / Error states ──────────────────────────────────────────────────────

class _EmptyAgentsView extends StatelessWidget {
  const _EmptyAgentsView();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.storefront_outlined, size: 56, color: AppColors.textHint),
          SizedBox(height: 12),
          Text(
            l.migratedText105,
            style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.error),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              child: Text(l.retry),
            ),
          ],
        ),
      ),
    );
  }
}
