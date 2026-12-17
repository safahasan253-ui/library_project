import 'package:flutter_test/flutter_test.dart';
import 'package:library_app/core/category_art.dart';

void main() {
  test('every default category has a picture', () {
    for (final n in [
      'Mystery', 'Historical Fiction', 'Adventure', 'Fantasy', 'Meditation',
      'Biography', 'Science Fiction', 'Horror', 'Poetry', 'Self Help',
    ]) {
      expect(categoryArtFor(n), isNotNull, reason: n);
    }
  });

  test('names map to the right file', () {
    expect(categoryArtFor('Historical Fiction')!.asset, endsWith('historical_fiction.jpg'));
    expect(categoryArtFor('Science Fiction')!.asset, endsWith('science_fiction.jpg'));
    expect(categoryArtFor('Self-Help')!.asset, endsWith('self_help.jpg'));
  });

  test('unknown category falls back to null', () {
    expect(categoryArtFor('Cooking'), isNull);
  });
}
