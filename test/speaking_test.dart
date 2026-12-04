import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_kilidi/logic/speaking.dart';

void main() {
  test('tam ve cümle içi eşleşme', () {
    expect(spokenMatches('apple', ['Apple']), true);
    expect(spokenMatches('apple', ['an apple please']), true);
    expect(spokenMatches('give up', ['I give up']), true);
    expect(spokenMatches('to acknowledge', ['acknowledge']), true);
  });

  test('küçük tanıma hataları kabul, farklı kelime ret', () {
    expect(spokenMatches('opportunity', ['oportunity']), true);
    expect(spokenMatches('water', ['waiter']), true);
    expect(spokenMatches('water', ['banana']), false);
    expect(spokenMatches('cat', ['cut']), false);
    expect(spokenMatches('apple', []), false);
  });

  test('alternatiflerden biri yeterli', () {
    expect(spokenMatches('book', ['look', 'book']), true);
  });
}
