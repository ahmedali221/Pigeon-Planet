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
                  l.rankLabel,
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
                  l.migratedText201,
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
                      ? localizedText(ar: 'الفارق الزمني', en: 'Time diff')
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
          return Container(
            margin: const EdgeInsets.only(bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: i.isEven ? Colors.white : const Color(0xFFF8F8F8),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 36,
                      child: RaceRankBadge(rank: r.rank),
                    ),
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
                          Text(
                            r.birdRingNumber,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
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
                                ar: '${r.speed.toStringAsFixed(2)} م/ث',
                                en: '${r.speed.toStringAsFixed(2)} m/s'),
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
                                    en: '${r.distanceKm?.toStringAsFixed(2) ?? '—'} km'),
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
            ),
          );
        }),
      ],
    );
  }

  String? _olrMetaLine(RaceResultModel r) {
    final parts = <String>[];
    if (r.pointName?.isNotEmpty == true) {
      parts.add(localizedText(ar: 'النقطة: ${r.pointName}', en: 'Point: ${r.pointName}'));
    }
    if (r.stationName?.isNotEmpty == true) {
      parts.add(localizedText(ar: 'المحطة: ${r.stationName}', en: 'Station: ${r.stationName}'));
    }
    if (r.season != null) {
      parts.add(localizedText(ar: 'الموسم: ${r.season}', en: 'Season: ${r.season}'));
    }
    if (r.returningBirdsCount != null || r.participatingBirdsCount != null) {
      final returning = r.returningBirdsCount ?? 0;
      final participating = r.participatingBirdsCount ?? 0;
      parts.add(localizedText(
        ar: 'العائدة/المشاركة: $returning/$participating',
        en: 'Returning/Participating: $returning/$participating',
      ));
    }
    return parts.isEmpty ? null : parts.join('  ·  ');
  }
}
