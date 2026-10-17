import 'package:csv/csv.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../api/dio_client.dart';
import '../../storage/prefs_provider.dart';
import '../domain/shop.dart';
import '../domain/shop_section.dart';
import 'shops_config.dart';

/// Loads the client-curated online shops, one sheet per [ShopSection].
/// Mirrors `PlaceRepository`: read the published Google Sheet (CSV), keep the
/// last good copy for offline use. See contracts/shop_repository.md (006).
abstract class ShopRepository {
  /// Loads one section's shops in sheet order.
  ///
  /// - Network + parse OK → caches the raw CSV, returns `isStale: false`
  ///   (an empty-but-valid sheet returns `[]` and is cached too).
  /// - Network or format failure with a cache → cached shops, `isStale: true`.
  /// - Failure without a cache → throws [ShopLoadException].
  Future<ShopListResult> fetch(ShopSection section);
}

class ShopListResult {
  const ShopListResult({required this.shops, required this.isStale});

  final List<Shop> shops;

  /// True when the live sheet could not be loaded and [shops] came from the
  /// offline cache — pull-to-refresh reports this to the user (FR-029).
  final bool isStale;
}

/// The sheet's contents can't be read as a shop list (missing header, or a
/// non-CSV response such as Google's sign-in page for an unpublished sheet).
class ShopFormatException implements Exception {
  const ShopFormatException(this.message);
  final String message;

  @override
  String toString() => 'ShopFormatException: $message';
}

class ShopLoadException implements Exception {
  const ShopLoadException(this.section, this.cause);
  final ShopSection section;
  final Object cause;

  @override
  String toString() => 'ShopLoadException(${section.name}): $cause';
}

class GoogleSheetShopRepository implements ShopRepository {
  GoogleSheetShopRepository(
    this._dio,
    this._prefs, {
    String Function(ShopSection) sheetIdFor = shopsSheetIdFor,
  }) : _sheetIdFor = sheetIdFor;

  final Dio _dio;
  final SharedPreferences _prefs;
  final String Function(ShopSection) _sheetIdFor;

  @override
  Future<ShopListResult> fetch(ShopSection section) async {
    try {
      final res = await _dio.get<String>(
        shopsCsvUrl(_sheetIdFor(section)),
        options: Options(responseType: ResponseType.plain),
      );
      final csv = res.data ?? '';
      final shops = parseShopsCsv(csv, section);
      // Cache even an empty valid sheet, so a client clearing it is respected.
      await _prefs.setString(section.cacheKey, csv);
      return ShopListResult(shops: shops, isStale: false);
    } catch (error) {
      final cached = _prefs.getString(section.cacheKey);
      if (cached != null) {
        try {
          return ShopListResult(
            shops: parseShopsCsv(cached, section),
            isStale: true,
          );
        } on ShopFormatException {
          // A corrupt cache is no better than none — fall through.
        }
      }
      throw ShopLoadException(section, error);
    }
  }
}

/// Pure CSV → [Shop] mapping. Maps columns by header name and keeps sheet
/// order; skips rows with a blank name or an unusable link (FR-026).
@visibleForTesting
List<Shop> parseShopsCsv(String csv, ShopSection section) {
  if (csv.trim().isEmpty) {
    throw const ShopFormatException('empty response');
  }
  // Delimiter pinned, as for places: the sheet export is always
  // comma-separated, so content-based auto-detection is disabled.
  final rows = Csv(autoDetect: false).decode(csv);
  final header = rows.first.map((c) => c.toString().trim()).toList();
  final iName = header.indexOf('Name');
  final iLink = header.indexOf('Contact info');
  final iComment = header.indexOf('Comments');
  if (iName < 0 || iLink < 0) {
    throw ShopFormatException('missing Name/Contact info header: $header');
  }

  String cell(List<dynamic> row, int i) =>
      (i >= 0 && i < row.length) ? row[i].toString().trim() : '';

  final out = <Shop>[];
  for (final row in rows.skip(1)) {
    final name = cell(row, iName);
    final uri = normalizeShopUri(cell(row, iLink));
    if (name.isEmpty || uri == null) continue;
    final comment = cell(row, iComment);
    out.add(
      Shop(
        section: section,
        position: out.length,
        name: name,
        uri: uri,
        comment: comment.isEmpty ? null : comment,
      ),
    );
  }
  return out;
}

/// Matches a non-web scheme such as `mailto:` or `tel:` (a scheme followed by
/// something other than `//` or a port number).
final _otherScheme = RegExp(r'^[a-zA-Z][a-zA-Z0-9+.\-]*:(?!//|\d)');

/// `www.shop.pl` → `https://www.shop.pl`; anything that is not an http(s)
/// link with a real host returns null. Query strings are kept verbatim.
@visibleForTesting
Uri? normalizeShopUri(String raw) {
  final link = raw.trim();
  if (link.isEmpty || _otherScheme.hasMatch(link)) return null;
  final candidate = link.contains('://') ? link : 'https://$link';
  final uri = Uri.tryParse(candidate);
  if (uri == null) return null;
  if (uri.scheme != 'https' && uri.scheme != 'http') return null;
  if (uri.host.isEmpty || !uri.host.contains('.')) return null;
  // `user@host` links are a classic way to disguise the real destination.
  if (uri.userInfo.isNotEmpty) return null;
  return uri;
}

final shopRepositoryProvider = Provider<ShopRepository>((ref) {
  return GoogleSheetShopRepository(
    ref.watch(dioProvider),
    ref.watch(sharedPreferencesProvider),
  );
});

/// One section's shops. Prefetched at app start (startup_prefetch.dart) so
/// Home search can find shops before E-sklepy is ever opened (FR-028).
final shopListProvider =
    FutureProvider.family<ShopListResult, ShopSection>((ref, section) {
  return ref.watch(shopRepositoryProvider).fetch(section);
});
