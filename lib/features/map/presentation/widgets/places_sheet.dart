import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halal_map_polskie/core/places/domain/place.dart';
import 'package:halal_map_polskie/core/theme/tokens.dart';
import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';

import '../state/map_providers.dart';
import 'list_row.dart';
import 'sheet_surface.dart';
import 'sort_pill.dart';

/// The three resting heights of [PlacesSheet], as fractions of the map's
/// height (007 FR-010).
@immutable
class SheetHeights {
  const SheetHeights._(this.slim, this.half, this.full);

  /// [slim] is the header's height and [top] the space the search bar keeps
  /// at full height, both in logical pixels.
  factory SheetHeights.of({
    required double available,
    required double slim,
    required double top,
  }) {
    final s = (slim / available).clamp(0.05, 0.5);
    final full = ((available - top) / available).clamp(s + 0.1, 1.0);
    // On a very short map 45% may not fit between the other two.
    final half = full - 0.05 > 0.45 && s + 0.05 < 0.45 ? 0.45 : (s + full) / 2;
    return SheetHeights._(s, half, full);
  }

  final double slim;
  final double half;
  final double full;

  @override
  bool operator ==(Object other) =>
      other is SheetHeights &&
      other.slim == slim &&
      other.half == half &&
      other.full == full;

  @override
  int get hashCode => Object.hash(slim, half, full);

  /// The height a sheet let go at [size] with [velocity] settles on.
  /// Velocity is in logical pixels per second, positive upwards.
  double settle(double size, double velocity) {
    final stops = [slim, half, full];
    if (velocity.abs() > 400) {
      return velocity > 0
          ? stops.firstWhere((s) => s > size, orElse: () => full)
          : stops.lastWhere((s) => s < size, orElse: () => slim);
    }
    stops.sort((a, b) => (a - size).abs().compareTo((b - size).abs()));
    return stops.first;
  }

  /// The next height when the handle is tapped: up a step, then back to slim.
  double next(double size) {
    if (size < half - 0.02) return half;
    if (size < full - 0.02) return full;
    return slim;
  }
}

/// The draggable list sheet (007 FR-010–FR-013): slim it shows how many places
/// are on screen; pulled up it lists them, then all the others.
class PlacesSheet extends ConsumerWidget {
  const PlacesSheet({
    required this.controller,
    required this.heights,
    required this.onSelect,
    super.key,
  });

  final DraggableScrollableController controller;
  final SheetHeights heights;
  final ValueChanged<Place> onSelect;

  /// Height of the header, which is all that shows when slim. It grows with
  /// the user's text size.
  static double slimHeight(BuildContext context) =>
      44 + MediaQuery.textScalerOf(context).scale(20);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(mapListProvider);
    return DraggableScrollableSheet(
      controller: controller,
      initialChildSize: heights.slim,
      minChildSize: heights.slim,
      maxChildSize: heights.full,
      snap: true,
      snapSizes: [heights.half],
      builder: (context, scrollController) => SheetSurface(
        child: Column(
          children: [
            _Header(
              count: list.inView.length,
              controller: controller,
              heights: heights,
            ),
            Expanded(
              child: CustomScrollView(
                controller: scrollController,
                slivers: [
                  _rows(list.inView),
                  if (list.others.isNotEmpty) ...[
                    const SliverToBoxAdapter(child: _OthersHeading()),
                    _rows(list.others),
                  ],
                  const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rows(List<Place> places) => SliverList.separated(
        itemCount: places.length,
        separatorBuilder: (_, __) => const Divider(
          height: 1,
          thickness: 1,
          indent: 20,
          endIndent: 20,
          color: Color(0x142A2021),
        ),
        itemBuilder: (_, i) => ListRow(
          place: places[i],
          onTap: () => onSelect(places[i]),
        ),
      );
}

/// Handle, count and sort. Dragging it moves the sheet, tapping the count or
/// handle steps through the heights.
class _Header extends StatelessWidget {
  const _Header({
    required this.count,
    required this.controller,
    required this.heights,
  });

  final int count;
  final DraggableScrollableController controller;
  final SheetHeights heights;

  void _moveTo(BuildContext context, double size) {
    if (MediaQuery.of(context).disableAnimations) {
      controller.jumpTo(size);
    } else {
      controller.animateTo(
        size,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: PlacesSheet.slimHeight(context),
      child: Semantics(
        button: true,
        label: l10n.mapSheetHandle,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _moveTo(context, heights.next(controller.size)),
          onVerticalDragUpdate: (d) => controller.jumpTo(
            (controller.size - controller.pixelsToSize(d.delta.dy))
                .clamp(heights.slim, heights.full),
          ),
          onVerticalDragEnd: (d) => _moveTo(
            context,
            heights.settle(controller.size, -(d.primaryVelocity ?? 0)),
          ),
          child: Column(
            children: [
              const SheetHandle(),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 20, end: 8),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          l10n.mapPlacesInView(count),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: HmpFonts.ui,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: HmpColors.plum900,
                          ),
                        ),
                      ),
                      const Flexible(
                        flex: 2,
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: SortPill(),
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

class _OthersHeading extends StatelessWidget {
  const _OthersHeading();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
        child: Text(
          AppLocalizations.of(context).mapPlacesOutsideView,
          style: const TextStyle(
            fontFamily: HmpFonts.ui,
            fontWeight: FontWeight.w700,
            fontSize: HmpType.tiny,
            color: HmpColors.mauve600,
          ),
        ),
      ),
    );
  }
}
