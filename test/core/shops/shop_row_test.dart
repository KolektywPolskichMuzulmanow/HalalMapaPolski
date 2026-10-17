import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/core/shops/domain/shop_section.dart';
import 'package:halal_map_polskie/core/shops/presentation/shop_row.dart';

import '../../helpers/pump_app.dart';
import '../../support/fake_shop_repository.dart';

void main() {
  final shop = sampleShop(
    'Halal4Poland',
    url: 'https://www.halal4poland.com/pl/',
    comment: 'Sklep z produktami halal',
  );

  Future<void> pumpRow(
    WidgetTester tester, {
    required VoidCallback onTap,
    Locale locale = const Locale('pl'),
    bool showSectionLabel = false,
    String? comment = 'Sklep z produktami halal',
  }) async {
    final row = sampleShop(
      'Halal4Poland',
      url: 'https://www.halal4poland.com/pl/',
      comment: comment,
    );
    await tester.pumpWidget(
      localizedHost(
        ShopRow(shop: row, onTap: onTap, showSectionLabel: showSectionLabel),
        locale: locale,
      ),
    );
  }

  testWidgets('shows name, comment and the site it opens (FR-024)',
      (tester) async {
    await pumpRow(tester, onTap: () {});

    expect(find.textContaining('Halal4Poland'), findsOneWidget);
    expect(find.textContaining('Sklep z produktami halal'), findsOneWidget);
    expect(find.textContaining('halal4poland.com'), findsOneWidget);
    expect(find.textContaining('www.'), findsNothing);
    expect(find.byIcon(Icons.open_in_new), findsOneWidget);
  });

  testWidgets('omits the comment when the sheet has none', (tester) async {
    await pumpRow(tester, onTap: () {}, comment: null);

    expect(find.textContaining('Sklep'), findsNothing);
    expect(find.textContaining('Halal4Poland'), findsOneWidget);
  });

  testWidgets('long comments are capped at two lines with an ellipsis',
      (tester) async {
    await pumpRow(tester, onTap: () {}, comment: 'Bardzo długi opis ' * 30);

    final comment = tester.widget<Text>(find.textContaining('Bardzo'));
    expect(comment.maxLines, 2);
    expect(comment.overflow, TextOverflow.ellipsis);
  });

  testWidgets('one button node with name, comment and an "opens outside" hint',
      (tester) async {
    final handle = tester.ensureSemantics();
    await pumpRow(tester, onTap: () {});

    expect(
      tester.getSemantics(find.byType(ShopRow)),
      matchesSemantics(
        label: 'Halal4Poland. Sklep z produktami halal',
        hint: 'Otwiera się poza aplikacją',
        isButton: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('tap target is at least 44 px tall and fires onTap',
      (tester) async {
    var taps = 0;
    await pumpRow(tester, onTap: () => taps++);

    expect(
      tester.getSize(find.byType(InkWell)).height,
      greaterThanOrEqualTo(44),
    );
    await tester.tap(find.byType(ShopRow));
    expect(taps, 1);
  });

  testWidgets('section chip only in search results', (tester) async {
    await pumpRow(tester, onTap: () {}, showSectionLabel: true);
    expect(find.text('Mięso halal'), findsOneWidget);

    await pumpRow(tester, onTap: () {});
    expect(find.text('Mięso halal'), findsNothing);
  });

  testWidgets(
      'Arabic: layout mirrors, shop text keeps its own direction '
      '(FR-035, TC-18)', (tester) async {
    await pumpRow(tester, onTap: () {}, locale: const Locale('ar'));

    // Mirrored: the external-link icon sits on the left in RTL.
    final icon = tester.getCenter(find.byIcon(Icons.open_in_new));
    final name = tester.getCenter(find.textContaining('Halal4Poland'));
    expect(icon.dx, lessThan(name.dx));

    // Name/comment are first-strong isolated, the host is LTR isolated.
    final texts = tester.widgetList<Text>(find.byType(Text)).map((t) => t.data);
    expect(texts, contains('\u2068${shop.name}\u2069'));
    expect(texts, contains('\u2066halal4poland.com\u2069'));
    expect(find.text(ShopSection.meat.name), findsNothing);
  });
}
