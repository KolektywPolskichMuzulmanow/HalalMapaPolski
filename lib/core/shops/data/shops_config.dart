import '../domain/shop_section.dart';

/// The client's published (read-only) shop sheets. The ids are not secrets
/// and can be swapped at build time without changing any screen (FR-031):
/// `--dart-define=MEAT_SHOPS_SHEET_ID=...` / `CLOTHING_SHOPS_SHEET_ID=...`.
const String kMeatShopsSheetId = String.fromEnvironment(
  'MEAT_SHOPS_SHEET_ID',
  defaultValue: '1Jp0nfedALOUyeFMQnkiKbL4zltHv31ZoIsih_Af-dUM',
);

const String kClothingShopsSheetId = String.fromEnvironment(
  'CLOTHING_SHOPS_SHEET_ID',
  defaultValue: '1QLIQCSvU69s-cOG0IyROi0FSHA8MHvewYvHZe-fK9T8',
);

String shopsSheetIdFor(ShopSection section) => switch (section) {
      ShopSection.meat => kMeatShopsSheetId,
      ShopSection.clothing => kClothingShopsSheetId,
    };

/// CSV export endpoint (307-redirects to a signed URL; `dio` follows it).
String shopsCsvUrl(String sheetId) =>
    'https://docs.google.com/spreadsheets/d/$sheetId/export?format=csv';
