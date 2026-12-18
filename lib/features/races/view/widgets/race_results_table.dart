import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../model/race_model.dart';
import 'race_rank_badge.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

/// Ranked table of race results.
///
/// CLUB races show speed/distance (per-competitor distance, since birds fly
/// from different lofts to one release point). OLR (one-loft) races have no
/// per-result distance — every bird shares Race.plannedDistanceKm — so this
/// shows the real OLR template's fields instead: point/station name, season,
/// time difference, returning/participating bird counts.
class RaceResultsTable extends StatelessWidget {
  const RaceResultsTable({
    super.key,
    required this.results,
    required this.raceType,
  });

  final List<RaceResultModel> results;
  final String raceType;

  bool get _isOlr => raceType == 'OLR';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 36,
                child: Text(
                  _isOlr
                      ? localizedText(ar: 'ترتيب الطير', en: 'Bird Rank')
                      : l.rankLabel,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: Text(
                  _isOlr
                      ? localizedText(
                          ar: 'اسم صاحب الطير / دبلة الطير',
                          en: 'Loft Owner / Ring',
                        )
                      : l.migratedText201,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                flex: 2,
                child: Text(
                  _isOlr
                      ? localizedText(ar: 'الوقت المسغرق', en: 'Time diff')
                      : l.migratedText202,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        ...results.asMap().entries.map((entry) {
          final i = entry.key;
          final r = entry.value;
          final olrMeta = _isOlr ? _olrMetaLine(r) : null;
          final hasMultipleClockings = r.clockings.length > 1;

          final rowContent = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SizedBox(width: 36, child: RaceRankBadge(rank: r.rank)),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.competitorName,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Row(
                          children: [
                            Text(
                              r.birdRingNumber,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            if (hasMultipleClockings) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.amber.shade50,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  localizedText(
                                    ar: '${r.clockings.length} قراءات',
                                    en: '${r.clockings.length} clockings',
                                  ),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.amber.shade800,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          localizedText(
                            ar: '${r.speed.toStringAsFixed(2)} م/د',
                            en: '${r.speed.toStringAsFixed(2)} m/min',
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        Text(
                          _isOlr
                              ? (r.timeDifference?.isNotEmpty == true
                                    ? r.timeDifference!
                                    : '—')
                              : localizedText(
                                  ar: '${r.distanceKm?.toStringAsFixed(2) ?? '—'} كم',
                                  en: '${r.distanceKm?.toStringAsFixed(2) ?? '—'} km',
                                ),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (olrMeta != null) ...[
                const SizedBox(height: 6),
                Text(
                  olrMeta,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          );

          return Container(
            margin: const EdgeInsets.only(bottom: 4),
            decoration: BoxDecoration(
              color: i.isEven ? Colors.white : const Color(0xFFF8F8F8),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: hasMultipleClockings
                ? Theme(
                    data: Theme.of(
                      context,
                    ).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                      childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                      title: rowContent,
                      children: [
                        _ClockingsList(clockings: r.clockings, isOlr: _isOlr),
                      ],
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: rowContent,
                  ),
          );
        }),
      ],
    );
  }

  String? _olrMetaLine(RaceResultModel r) {
    final parts = <String>[];
    if (r.pointName?.isNotEmpty == true) {
      parts.add(
        localizedText(
          ar: 'إسم النقطة: ${r.pointName}',
          en: 'Point: ${r.pointName}',
        ),
      );
    }
    if (r.stationName?.isNotEmpty == true) {
      parts.add(
        localizedText(
          ar: 'إسم المحطة: ${r.stationName}',
          en: 'Station: ${r.stationName}',
        ),
      );
    }
    if (r.season != null) {
      parts.add(
        localizedText(ar: 'الموسم: ${r.season}', en: 'Season: ${r.season}'),
      );
    }
    if (r.returningBirdsCount != null || r.participatingBirdsCount != null) {
      final returning = r.returningBirdsCount ?? 0;
      final participating = r.participatingBirdsCount ?? 0;
      parts.add(
        localizedText(
          ar: 'العائدة/المشاركة: $returning/$participating',
          en: 'Returning/Participating: $returning/$participating',
        ),
      );
    }
    return parts.isEmpty ? null : parts.join('  ·  ');
  }
}

/// Breakdown of every clocking recorded for one bird, shown when a
/// [RaceResultModel] has more than one (multiple timing checkpoints merged
/// into a single result).
class _ClockingsList extends StatelessWidget {
  const _ClockingsList({required this.clockings, required this.isOlr});

  final List<RaceClockingModel> clockings;
  final bool isOlr;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: clockings
          .map(
            (c) => Container(
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  Text(
                    localizedText(
                      ar: 'السرعة: ${c.speed?.toStringAsFixed(2) ?? '—'}',
                      en: 'Speed: ${c.speed?.toStringAsFixed(2) ?? '—'}',
                    ),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    localizedText(
                      ar: 'الوصول: ${c.arrivalDatetime ?? '—'}',
                      en: 'Arrival: ${c.arrivalDatetime ?? '—'}',
                    ),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (isOlr && c.stationName?.isNotEmpty == true)
                    Text(
                      localizedText(
                        ar: 'إسم المحطة: ${c.stationName}',
                        en: 'Station: ${c.stationName}',
                      ),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    )
                  else if (!isOlr && c.distanceKm != null)
                    Text(
                      localizedText(
                        ar: 'المسافة: ${c.distanceKm!.toStringAsFixed(2)} كم',
                        en: 'Distance: ${c.distanceKm!.toStringAsFixed(2)} km',
                      ),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
