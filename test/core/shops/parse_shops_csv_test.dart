import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/core/shops/data/shop_repository.dart';
import 'package:halal_map_polskie/core/shops/domain/shop_section.dart';

const _header = 'Name,Contact info,Comments\n';

List<String> _names(String csv) =>
    parseShopsCsv(csv, ShopSection.meat).map((s) => s.name).toList();

void main() {
  group('parseShopsCsv (contracts/shop_repository.md)', () {
    test('keeps sheet order and positions', () {
      final shops = parseShopsCsv(
        '${_header}B shop,https://b.pl,\nA shop,https://a.pl,\n',
        ShopSection.clothing,
      );
      expect(shops.map((s) => s.name), ['B shop', 'A shop']);
      expect(shops.map((s) => s.position), [0, 1]);
      expect(shops.every((s) => s.section == ShopSection.clothing), isTrue);
    });

    test('maps columns by header name, not position', () {
      final shops = parseShopsCsv(
        'Comments,Contact info,Name\nnice,https://x.pl,X\n',
        ShopSection.meat,
      );
      expect(shops.single.name, 'X');
      expect(shops.single.comment, 'nice');
      expect(shops.single.uri.toString(), 'https://x.pl');
    });

    test('skips rows with a blank name or a missing/unusable link', () {
      const csv = '$_header'
          ' ,https://noname.pl,\n'
          'No link,,\n'
          'Ftp,ftp://files.pl,\n'
          'Mail,mailto:shop@x.pl,\n'
          'Phone,tel:+48123456789,\n'
          'Script,javascript:alert(1),\n'
          'Disguised,https://bank.pl@evil.example,\n'
          'Garbage,not a url,\n'
          'No dot,https://localhost,\n'
          'Good,https://good.pl,\n';
      expect(_names(csv), ['Good']);
    });

    test('adds https:// when the scheme is missing', () {
      final shop = parseShopsCsv(
        '${_header}Shop,www.shop.pl,\n',
        ShopSection.meat,
      ).single;
      expect(shop.uri.toString(), 'https://www.shop.pl');
      expect(shop.displayHost, 'shop.pl');
    });

    test('keeps query parameters verbatim (FR-026)', () {
      const url = 'https://bizim.pl/?srsltid=AfmBOoq8izS37CHlvBsK';
      final shop =
          parseShopsCsv('${_header}Bizim,$url,\n', ShopSection.meat).single;
      expect(shop.uri.toString(), url);
    });

    test('blank comment is null; comments are trimmed but otherwise verbatim',
        () {
      final shops = parseShopsCsv(
        '${_header}A,https://a.pl,   \nB,https://b.pl,"  ""Quoted"" text "\n',
        ShopSection.meat,
      );
      expect(shops[0].comment, isNull);
      expect(shops[1].comment, '"Quoted" text');
    });

    test('a missing Comments column is allowed', () {
      final shop = parseShopsCsv(
        'Name,Contact info\nA,https://a.pl\n',
        ShopSection.meat,
      ).single;
      expect(shop.comment, isNull);
    });

    test('a missing Name or Contact info header is a format error', () {
      expect(
        () => parseShopsCsv('Title,Link\nA,https://a.pl\n', ShopSection.meat),
        throwsA(isA<ShopFormatException>()),
      );
    });

    test('an empty response is a format error', () {
      expect(
        () => parseShopsCsv('  \n', ShopSection.meat),
        throwsA(isA<ShopFormatException>()),
      );
    });

    test('an HTML page (unpublished sheet) is a format error', () {
      expect(
        () => parseShopsCsv(
          '<!DOCTYPE html><html><body>Sign in</body></html>',
          ShopSection.meat,
        ),
        throwsA(isA<ShopFormatException>()),
      );
    });
  });

  group('real client sheets (fixtures downloaded 2026-10-17)', () {
    String fixture(String name) =>
        File('test/fixtures/$name').readAsStringSync();

    test('meat sheet: 10 shops in sheet order', () {
      final shops = parseShopsCsv(fixture('shops_meat.csv'), ShopSection.meat);
      expect(shops, hasLength(10));
      expect(shops.first.name, 'Halal4Poland');
      expect(shops.last.name, 'Asian Bazar');
      expect(shops.map((s) => s.position), List.generate(10, (i) => i));
      final mustafa = shops.firstWhere((s) => s.name.startsWith('Mustafa'));
      expect(mustafa.uri.query, startsWith('srsltid='));
      expect(shops.where((s) => s.comment == null), hasLength(3));
    });

    test('clothing sheet: 2 shops; stylised Unicode comment kept', () {
      final shops = parseShopsCsv(
        fixture('shops_clothing.csv'),
        ShopSection.clothing,
      );
      expect(shops.map((s) => s.name), ['Sofi Collections', 'Al-Istabraq']);
      expect(shops[1].displayHost, 'instagram.com');
      expect(shops[1].comment, startsWith('𝘗𝘙𝘌𝘔𝘐𝘜𝘔'));
    });
  });
}
