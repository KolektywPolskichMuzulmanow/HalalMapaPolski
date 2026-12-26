import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halal_map_polskie/core/location/distance.dart';
import 'package:halal_map_polskie/core/location/location_service.dart';
import 'package:halal_map_polskie/core/map/map_engine.dart';
import 'package:halal_map_polskie/core/places/data/place_repository.dart';
import 'package:halal_map_polskie/core/places/domain/place.dart';
import 'package:halal_map_polskie/core/theme/tokens.dart';

import 'presentation/state/map_filter_notifier.dart';
import 'presentation/state/map_providers.dart';
import 'presentation/state/map_search_notifier.dart';
import 'presentation/state/map_selection_notifier.dart';
import 'presentation/widgets/filter_sheet.dart';
import 'presentation/widgets/locate_me_fab.dart';
import 'presentation/widgets/map_category_chips.dart';
import 'presentation/widgets/map_empty_error.dart';
import 'presentation/widgets/map_search_bar.dart';
import 'presentation/widgets/map_search_overlay.dart';
import 'presentation/widgets/map_view.dart';
import 'presentation/widgets/place_card.dart';
import 'presentation/widgets/places_sheet.dart';

/// The Mapa tab (003-map-screen, redesigned by 007-map-redesign): a full-bleed
/// map with a search pill and category chips on top, and one surface at the
/// bottom — the draggable list sheet, or the selected place's card.
class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final style = ref.watch(mapStyleProvider(isDark)).value;
    // The map runs under the status bar and is pale, so its icons are dark.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: HmpColors.parchment,
        // Null while loading or if the bundled style can't be read.
        body: style == null
            ? null
            : LayoutBuilder(
                builder: (context, constraints) => _MapBody(
                  styleJson: style,
                  height: constraints.maxHeight,
                ),
              ),
      ),
    );
  }
}

class _MapBody extends ConsumerStatefulWidget {
  const _MapBody({required this.styleJson, required this.height});

  final String styleJson;
  final double height;

  @override
  ConsumerState<_MapBody> createState() => _MapBodyState();
}

class _MapBodyState extends ConsumerState<_MapBody> {
  static const double _gap = 8;
  static const Duration _motion = Duration(milliseconds: 250);

  /// Close enough to see the streets around a place picked from a list.
  static const double _placeZoom = 15;

  final _sheet = DraggableScrollableController();
  final _cardKey = GlobalKey();

  /// How much of the map's bottom the sheet or card covers right now.
  final _covered = ValueNotifier<double>(0);

  /// The resting heights the sheet was last laid out with.
  SheetHeights? _laidOut;

  bool get _animate => !MediaQuery.of(context).disableAnimations;
  double get _slim => PlacesSheet.slimHeight(context);

  /// Bottom edge of the search pill, which stays visible at every height.
  double get _searchBottom =>
      MediaQuery.paddingOf(context).top + _gap + MapSearchBar.height + _gap;

  double get _chromeBottom => _searchBottom + MapCategoryChips.height(context);

  SheetHeights get _heights => SheetHeights.of(
        available: widget.height,
        slim: _slim,
        top: _searchBottom,
      );

  @override
  void initState() {
    super.initState();
    _sheet.addListener(_onSheetMoved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_covered.value == 0) _covered.value = _slim;
    _keepRestingHeight();
  }

  @override
  void didUpdateWidget(_MapBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    _keepRestingHeight();
  }

  /// The sheet stores its height as a fraction of the map's. When the map is
  /// resized (keyboard, rotation, text size) that fraction is no longer the
  /// height it was resting at, so move it to where that height is now.
  void _keepRestingHeight() {
    final before = _laidOut;
    final now = _laidOut = _heights;
    if (before == null || before == now || !_sheet.isAttached) return;
    final size = switch (before.settle(_sheet.size, 0)) {
      final s when s == before.slim => now.slim,
      final s when s == before.half => now.half,
      _ => now.full,
    };
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_sheet.isAttached) return;
      _sheet.jumpTo(size);
      _syncCovered();
    });
  }

  @override
  void dispose() {
    _sheet.dispose();
    _covered.dispose();
    super.dispose();
  }

  /// The sheet also reports changes while it is being laid out again, when its
  /// height is not known yet; those are read once the frame is done.
  void _onSheetMoved() {
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      scheduler.addPostFrameCallback((_) {
        if (mounted) _syncCovered();
      });
    } else {
      _syncCovered();
    }
  }

  /// Re-reads how much of the map is covered.
  void _syncCovered() {
    if (ref.read(selectedPlaceIdProvider) != null) {
      _covered.value = _cardKey.currentContext?.size?.height ?? _covered.value;
    } else if (_sheet.isAttached) {
      _covered.value = _sheet.pixels;
    }
  }

  bool get _raised => _sheet.isAttached && _sheet.size > _heights.slim + 0.02;

  void _collapse() {
    if (!_raised) return;
    if (_animate) {
      _sheet.animateTo(_heights.slim, duration: _motion, curve: Curves.easeOut);
    } else {
      _sheet.jumpTo(_heights.slim);
    }
  }

  /// Opens [place]'s card and eases it into the free part of the map. A pin
  /// tap keeps the zoom the user chose; a list or search pick zooms in.
  void _show(Place place, {required bool zoomIn}) {
    ref.read(selectedPlaceIdProvider.notifier).select(place.id);
    // The card must be laid out before we know how much it covers.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncCovered();
      final engine = ref.read(mapEngineProvider);
      engine.flyTo(
        lat: place.lat,
        lng: place.lng,
        zoom: zoomIn && engine.zoom < _placeZoom ? _placeZoom : null,
        padding: EdgeInsets.only(top: _chromeBottom, bottom: _covered.value),
        animate: _animate,
      );
    });
  }

  void _showById(String id) {
    for (final p in ref.read(categoryFilteredProvider)) {
      if (p.id == id) return _show(p, zoomIn: false);
    }
  }

  void _closeCard() {
    if (ref.read(selectedPlaceIdProvider) == null) return;
    ref.read(selectedPlaceIdProvider.notifier).select(null);
    _syncCovered();
  }

  void _closeSearch() {
    ref.read(mapSearchQueryProvider.notifier).clear();
    ref.read(mapSearchActiveProvider.notifier).close();
  }

  void _onBack() {
    if (ref.read(mapSearchActiveProvider)) {
      _closeSearch();
    } else if (ref.read(selectedPlaceIdProvider) != null) {
      _closeCard();
    } else {
      _collapse();
    }
  }

  void _locateMe() {
    final user = ref.read(userLatLngProvider);
    if (user == null) {
      ref.invalidate(locationProvider);
      return;
    }
    ref.read(mapEngineProvider).flyTo(
          lat: user.lat,
          lng: user.lng,
          zoom: _placeZoom,
          padding: EdgeInsets.only(top: _chromeBottom, bottom: _covered.value),
          animate: _animate,
        );
  }

  @override
  Widget build(BuildContext context) {
    final places = ref.watch(placesProvider);
    final selected = ref.watch(selectedPlaceProvider);
    final searching = ref.watch(mapSearchActiveProvider);
    final hasNoData = places.hasError && (places.value?.isEmpty ?? true);

    // Filtering the selected place away closes its card.
    ref.listen(activeCategoriesProvider, (_, active) {
      final place = ref.read(selectedPlaceProvider);
      if (place != null &&
          active.isNotEmpty &&
          !active.contains(place.category)) {
        _closeCard();
      }
    });

    return ValueListenableBuilder<double>(
      valueListenable: _covered,
      builder: (context, _, child) => PopScope(
        canPop: !searching && selected == null && !_raised,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _onBack();
        },
        child: child!,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: MapView(
              initialCamera: const CameraTarget(
                lat: kWarsawLat,
                lng: kWarsawLng,
                zoom: kDefaultZoom,
              ),
              styleJson: widget.styleJson,
              restingPadding:
                  EdgeInsets.only(top: _chromeBottom, bottom: _slim),
              onPlaceTap: _showById,
              onMapTap: _closeCard,
              onMapDrag: _collapse,
            ),
          ),

          // Below the sheet, so a full-height sheet covers the chips.
          PositionedDirectional(
            // The row has 4 px of its own space above and below the chips.
            top: _searchBottom - 4,
            start: 0,
            end: 0,
            child: const MapCategoryChips(),
          ),

          ValueListenableBuilder<double>(
            valueListenable: _covered,
            builder: (context, covered, fab) {
              final fits =
                  widget.height - covered > _chromeBottom + 12 + 48 + _gap;
              // Physically right in every language: the attribution button
              // sits bottom-left.
              return Positioned(
                right: 14,
                bottom: covered + 12,
                child: fits ? fab! : const SizedBox.shrink(),
              );
            },
            child: LocateMeFab(onTap: _locateMe),
          ),

          // Kept while a card is open, so closing it returns to the same
          // height and scroll position.
          Positioned.fill(
            child: Offstage(
              offstage: selected != null,
              child: PlacesSheet(
                controller: _sheet,
                heights: _heights,
                onSelect: (place) => _show(place, zoomIn: true),
              ),
            ),
          ),
          if (selected != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _SlideUp(
                duration: _animate ? _motion : Duration.zero,
                child: PlaceCard(
                  key: _cardKey,
                  place: selected,
                  onClose: _closeCard,
                ),
              ),
            ),

          if (places.isLoading)
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: LinearProgressIndicator(
                color: HmpColors.plum800,
                backgroundColor: Colors.transparent,
              ),
            ),
          if (hasNoData)
            Positioned.fill(
              child: ColoredBox(
                color: HmpColors.parchment,
                child: MapEmptyError(
                  onRetry: () => ref.invalidate(placesProvider),
                ),
              ),
            ),

          Positioned(
            top: MediaQuery.paddingOf(context).top + _gap,
            left: 14,
            right: 14,
            child: MapSearchBar(
              onOpenSearch: ref.read(mapSearchActiveProvider.notifier).open,
              onOpenFilter: () => showMapFilterSheet(context),
            ),
          ),
          if (searching)
            Positioned.fill(
              // The covered map must not be reachable by a screen reader.
              child: BlockSemantics(
                child: MapSearchOverlay(
                  onPlaceSelected: (place) => _show(place, zoomIn: true),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Slides [child] up from the bottom edge once, when it first appears.
class _SlideUp extends StatelessWidget {
  const _SlideUp({required this.duration, required this.child});

  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: duration,
      curve: Curves.easeOut,
      builder: (_, t, child) =>
          FractionalTranslation(translation: Offset(0, t), child: child),
      child: child,
    );
  }
}
