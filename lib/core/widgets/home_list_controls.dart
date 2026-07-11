import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Section header: optional leading icon, title, optional count badge,
/// optional trailing "view all" link. Shared by every home list section so
/// headers stay visually identical across the customer homepage.
class HomeSectionHeader extends StatelessWidget {
  final String title;
  final Widget? leading;
  final String? badgeText;
  final VoidCallback? onViewAll;
  final String? viewAllLabel;

  const HomeSectionHeader({
    super.key,
    required this.title,
    this.leading,
    this.badgeText,
    this.onViewAll,
    this.viewAllLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 8)],
          Flexible(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (badgeText != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badgeText!,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
          const Spacer(),
          if (onViewAll != null)
            GestureDetector(
              onTap: onViewAll,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    viewAllLabel ?? '',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Icon(Icons.chevron_left_rounded,
                      color: AppColors.primary, size: 20),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Square icon toggle used in filter rows (search / favorites / layout switch).
class HomeIconToggleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool active;
  final double size;

  const HomeIconToggleButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.active = false,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: active ? AppColors.primaryLight : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: active ? AppColors.primary : AppColors.border),
        ),
        child: Icon(icon,
            color: active ? AppColors.primary : AppColors.textSecondary,
            size: size * 0.5),
      ),
    );
  }
}

/// Generic string dropdown (category/type filter) styled for the filter row.
class HomeFilterDropdown extends StatelessWidget {
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const HomeFilterDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final safeValue =
        options.contains(value) ? value : (options.isNotEmpty ? options.first : value);
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: safeValue,
          isExpanded: true,
          style: const TextStyle(
              color: AppColors.textPrimary, fontSize: 13, fontFamily: 'Cairo'),
          icon: const Icon(Icons.keyboard_arrow_down_rounded,
              color: AppColors.textSecondary),
          items: options
              .map((v) => DropdownMenuItem(
                  value: v, child: Text(v, textAlign: TextAlign.start)))
              .toList(),
          onChanged: (v) => onChanged(v ?? safeValue),
        ),
      ),
    );
  }
}

/// Small "items per page" dropdown shown only in grid mode.
class HomeCountDropdown extends StatelessWidget {
  final int value;
  final List<int> options;
  final ValueChanged<int> onChanged;

  const HomeCountDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    // `value` can drift past the fixed `options` (e.g. a "load more" button
    // elsewhere bumped the count beyond the largest option) — fall back to
    // the closest option so the dropdown never renders an orphaned value.
    final safeValue = options.contains(value)
        ? value
        : options.reduce((a, b) => (a - value).abs() < (b - value).abs() ? a : b);
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: safeValue,
          style: const TextStyle(
              color: AppColors.textPrimary, fontSize: 13, fontFamily: 'Cairo'),
          icon: const Icon(Icons.keyboard_arrow_down_rounded,
              color: AppColors.textSecondary, size: 18),
          items: options
              .map((n) => DropdownMenuItem(value: n, child: Text('$n')))
              .toList(),
          onChanged: (v) => onChanged(v ?? safeValue),
        ),
      ),
    );
  }
}

/// Collapsible search field revealed by the search toggle icon.
class HomeSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;

  const HomeSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: controller,
        autofocus: true,
        textAlign: TextAlign.start,
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 13),
          prefixIcon: const Icon(Icons.search_rounded,
              color: AppColors.textSecondary, size: 20),
          isDense: true,
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
        onChanged: onChanged,
      ),
    );
  }
}

/// "Showing X of Y ..." label placed under the filter row.
class HomeResultsCountLabel extends StatelessWidget {
  final String text;

  const HomeResultsCountLabel({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        textAlign: TextAlign.start,
      ),
    );
  }
}

/// Empty-state placeholder shown when a filtered/searched list has no results.
class HomeEmptyState extends StatelessWidget {
  final String message;
  final IconData icon;

  const HomeEmptyState({
    super.key,
    required this.message,
    this.icon = Icons.search_off_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      child: Center(
        child: Column(
          children: [
            Icon(icon, size: 40, color: AppColors.textHint.withValues(alpha: 0.7)),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-width "view all" call-to-action shown below a section's content.
class HomeViewAllButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData icon;

  const HomeViewAllButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon = Icons.chevron_left_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        height: 46,
        child: ElevatedButton.icon(
          onPressed: onTap,
          icon: Icon(icon, size: 18),
          label: Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }
}

/// Responsive grid: column count adapts to the available width instead of a
/// fixed device breakpoint, so the same section looks right on a small phone,
/// a large phone, and a tablet/web canvas.
class HomeResponsiveGrid extends StatelessWidget {
  final int itemCount;
  final Widget Function(BuildContext, int) itemBuilder;
  final double Function(int columns) aspectRatioFor;
  final int Function(double width) columnsFor;
  final EdgeInsetsGeometry padding;

  /// When true, a single-column layout renders as a plain vertical list
  /// (each card keeps its natural height) instead of being forced into
  /// [aspectRatioFor]'s ratio. Use this for content-rich cards (countdown
  /// timers, multi-line descriptions) where a fixed ratio either clips the
  /// content or leaves a stretch of empty space beneath it. Multi-column
  /// layouts still use the fixed-ratio grid so rows line up.
  final bool singleColumnAsList;

  const HomeResponsiveGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.aspectRatioFor,
    this.columnsFor = HomeResponsiveGrid.defaultColumns,
    this.padding = const EdgeInsets.symmetric(horizontal: 12),
    this.singleColumnAsList = false,
  });

  static int defaultColumns(double width) =>
      width < 380 ? 1 : (width < 640 ? 2 : 3);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: LayoutBuilder(
        builder: (ctx, constraints) {
          final cols = columnsFor(constraints.maxWidth);
          if (singleColumnAsList && cols == 1) {
            return Column(
              children: [
                for (int i = 0; i < itemCount; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  itemBuilder(ctx, i),
                ],
              ],
            );
          }
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: aspectRatioFor(cols),
            ),
            itemCount: itemCount,
            itemBuilder: itemBuilder,
          );
        },
      ),
    );
  }
}

/// Horizontal carousel sized off the current screen so cards keep sensible
/// proportions on any device.
class HomeResponsiveCarousel extends StatelessWidget {
  final int itemCount;
  final Widget Function(BuildContext, int) itemBuilder;
  final double heightFactor;
  final double itemWidthFactor;

  /// When true, the row height matches the tallest card's own content
  /// instead of a fixed [heightFactor], so cards without an internal
  /// `Spacer` (countdown/description-heavy cards) don't get stretched into
  /// a box taller than their content and leave a blank gap at the bottom.
  final bool useIntrinsicHeight;

  const HomeResponsiveCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.heightFactor = 0.30,
    this.itemWidthFactor = 0.42,
    this.useIntrinsicHeight = false,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    if (useIntrinsicHeight) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.only(start: 12),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < itemCount; i++)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 10),
                  child: SizedBox(
                    width: size.width * itemWidthFactor,
                    child: itemBuilder(context, i),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: size.height * heightFactor,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.only(start: 12),
        itemCount: itemCount,
        itemBuilder: (context, i) => Padding(
          padding: const EdgeInsetsDirectional.only(end: 10),
          child: SizedBox(
            width: size.width * itemWidthFactor,
            child: itemBuilder(context, i),
          ),
        ),
      ),
    );
  }
}
