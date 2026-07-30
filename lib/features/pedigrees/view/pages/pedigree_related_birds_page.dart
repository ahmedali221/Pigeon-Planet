import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../model/pedigree_bird_model.dart';
import '../../viewmodel/pedigree_birds_bloc.dart';
import '../../viewmodel/pedigree_birds_event.dart';
import '../../viewmodel/pedigree_birds_state.dart';
import '../widgets/pedigree_bird_card.dart';
import '../widgets/pedigree_gender_stats.dart';
import 'pedigree_bird_detail_page.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

enum PedigreeRelation { siblings, offspring }

/// Siblings (birds sharing a father or mother) or offspring (birds whose
/// father or mother is this bird) of [subject]. Loads the full, unfiltered
/// bird list itself — the caller's own list may already be status/sex
/// filtered, which would miss relatives outside that filter.
class PedigreeRelatedBirdsPage extends StatelessWidget {
  final PedigreeBirdModel subject;
  final PedigreeRelation relation;

  const PedigreeRelatedBirdsPage({
    super.key,
    required this.subject,
    required this.relation,
  });

  List<PedigreeBirdModel> _filter(List<PedigreeBirdModel> all) {
    if (relation == PedigreeRelation.offspring) {
      return all
          .where((b) => b.father == subject.id || b.mother == subject.id)
          .toList();
    }
    return all.where((b) {
      if (b.id == subject.id) return false;
      final sameFather = subject.father != null && b.father == subject.father;
      final sameMother = subject.mother != null && b.mother == subject.mother;
      return sameFather || sameMother;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<PedigreeBirdsBloc>()..add(const PedigreeBirdsRequested()),
      child: _RelatedBirdsView(
        subject: subject,
        filter: _filter,
        relation: relation,
      ),
    );
  }
}

class _RelatedBirdsView extends StatefulWidget {
  final PedigreeBirdModel subject;
  final List<PedigreeBirdModel> Function(List<PedigreeBirdModel>) filter;
  final PedigreeRelation relation;

  const _RelatedBirdsView({
    required this.subject,
    required this.filter,
    required this.relation,
  });

  @override
  State<_RelatedBirdsView> createState() => _RelatedBirdsViewState();
}

class _RelatedBirdsViewState extends State<_RelatedBirdsView> {
  String _sex = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final title = widget.relation == PedigreeRelation.offspring
        ? localizedText(
            ar: 'أبناء ${widget.subject.ringNumber}',
            en: "${widget.subject.ringNumber}'s offspring",
          )
        : localizedText(
            ar: 'إخوة ${widget.subject.ringNumber}',
            en: "${widget.subject.ringNumber}'s siblings",
          );

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(title: title, showCartAction: false),
      body: BlocBuilder<PedigreeBirdsBloc, PedigreeBirdsState>(
        builder: (context, state) {
          if (state.status == PedigreeBirdsStatus.loading &&
              state.birds.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == PedigreeBirdsStatus.error &&
              state.birds.isEmpty) {
            return Center(
              child: Text(
                state.errorMessage ?? l.errorOccurred,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            );
          }
          final related = widget.filter(state.birds);
          if (related.isEmpty) {
            return Center(
              child: Text(
                l.noBirdsYet,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            );
          }
          final shown = _sex.isEmpty
              ? related
              : related.where((b) => b.sex == _sex).toList();
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            itemCount: shown.length + 1,
            itemBuilder: (context, i) {
              if (i == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: PedigreeGenderStatsCard(
                    counts: PedigreeGenderCounts.fromBirds(related),
                    activeSex: _sex,
                    onSexTap: (sex) => setState(() => _sex = sex),
                  ),
                );
              }
              final bird = shown[i - 1];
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
    );
  }
}
