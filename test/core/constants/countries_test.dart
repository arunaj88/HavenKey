import 'package:flutter_test/flutter_test.dart';
import 'package:havenkey/core/constants/countries.dart';

void main() {
  test('covers the Gulf, has no duplicates and ends with Other', () {
    final names = [for (final country in Countries.all) country.name];
    expect(
      names,
      containsAll([
        'United Arab Emirates',
        'Saudi Arabia',
        'Qatar',
        'Kuwait',
        'Oman',
        'Bahrain',
      ]),
    );
    expect(names.length, greaterThan(190));
    expect(names.toSet().length, names.length);
    expect(
      {for (final country in Countries.all) country.code}.length,
      names.length,
    );
    expect(Countries.all.last, Country.other);
  });

  test('search ignores case and outer spaces, and knows other names', () {
    String find(String query) =>
        Countries.all.firstWhere((country) => country.matches(query)).name;
    expect(find(' qAt '), 'Qatar');
    expect(find('uae'), 'United Arab Emirates');
    expect(find('turkey'), 'Türkiye');
    expect(find('ivory'), 'Côte d’Ivoire');
  });
}
