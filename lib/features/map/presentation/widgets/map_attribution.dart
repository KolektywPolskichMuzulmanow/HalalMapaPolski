import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halal_map_polskie/features/profile/presentation/link_actions.dart';

/// Keeps the credits clear of the place sheet and the locate button.
/// Logo rendered from https://api.maptiler.com/resources/logo.svg at 4x.
class MapAttribution extends ConsumerWidget {
  const MapAttribution({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget link(String url, Widget child) => InkWell(
      onTap: () => openExternalLink(context, ref, url),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Align(widthFactor: 1, heightFactor: 1, child: child),
        ),
      ),
    );

    return Material(
      color: const Color(0xFF20252A),
      child: SafeArea(
        top: false,
        bottom: false, // The parent tab bar handles the bottom inset.
        child: DefaultTextStyle(
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            decoration: TextDecoration.underline,
            decorationColor: Colors.white,
          ),
          child: Wrap(
            textDirection: TextDirection.ltr,
            alignment: WrapAlignment.spaceEvenly,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              link(
                'https://www.maptiler.com/',
                Image.asset(
                  'assets/maptiler.png',
                  width: 67,
                  height: 20,
                  semanticLabel: 'MapTiler',
                ),
              ),
              link(
                'https://www.maptiler.com/copyright/',
                const Text('© MapTiler', textDirection: TextDirection.ltr),
              ),
              link(
                'https://www.openstreetmap.org/copyright',
                const Text(
                  '© OpenStreetMap contributors',
                  textDirection: TextDirection.ltr,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
