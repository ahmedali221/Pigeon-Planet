import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../../auctions/model/bird_summary_model.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/home_store_birds_section.dart';

/// Full list of market-listed (fixed-price) birds, opened from the home
/// section's "view all" entry points. Reuses the home section's filters,
/// search and cards in full-list mode.
class FixedPriceBirdsPage extends StatelessWidget {
  final List<BirdSummaryModel> birds;

  const FixedPriceBirdsPage({super.key, required this.birds});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(title: AppLocalizations.of(context).fixedPriceBirds),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: HomeStoreBirdsSection(birds: birds, showAll: true),
      ),
    );
  }
}
