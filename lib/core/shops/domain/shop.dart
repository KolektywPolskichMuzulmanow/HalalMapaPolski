import 'shop_section.dart';

/// An online shop from one of the client's sheets. Shops have no location, so
/// they never appear on the map or in distance-based lists (006 FR-033).
/// See specs/006-shops-and-rebrand/data-model.md.
class Shop {
  const Shop({
    required this.section,
    required this.position,
    required this.name,
    required this.uri,
    this.comment,
  });

  final ShopSection section;

  /// 0-based index among the section's valid rows; the sheet's row order is
  /// the display order (FR-023).
  final int position;

  final String name;

  /// Opened verbatim, query parameters included (FR-026).
  final Uri uri;

  /// The client's description, shown as written (never translated, FR-027).
  final String? comment;

  String get id => '${section.name}|$position|$name';

  /// The site the link opens, e.g. `instagram.com` (FR-024).
  String get displayHost =>
      uri.host.startsWith('www.') ? uri.host.substring(4) : uri.host;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Shop && other.id == id);

  @override
  int get hashCode => id.hashCode;
}
