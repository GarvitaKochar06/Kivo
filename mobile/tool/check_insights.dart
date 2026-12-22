import '../lib/insights.dart';
import '../lib/book.dart';

const holdout = {
  'Dining': [
    'Bean Cafe',
    'Pizza Express',
    'Sunrise Bakery',
    'Tandoori Restaurant',
    'Biryani Blues',
    'Keventers',
    'Chai Junction',
    'Roast Coffee',
  ],
  'Groceries': [
    'Happy Grocers',
    'Local Supermarket',
    'Country Dairy',
    'Farm Fresh',
    'Spencer',
    'Veggie Market',
    'Milk Union',
    'Daily Needs',
  ],
  'Shopping': [
    'Style Fashion',
    'Bata',
    'Campus Shoes',
    'Readers Books',
    'Urban Clothing',
    'Tata Cliq',
    'Smart Electronics',
    'Lifestyle',
  ],
  'Transport': [
    'Kochi Metro',
    'Purple Taxi',
    'National Bus',
    'IndiGo',
    'Bharat Petroleum',
    'RedBus',
    'Meru Cabs',
    'Parking Zone',
  ],
  'Bills': [
    'Municipal Water',
    'Prepaid Recharge',
    'Tata Power',
    'Indane Gas',
    'ACT Internet',
    'Hathway Broadband',
    'Phone Bill',
    'MSEB',
  ],
};
void ensure(bool ok) {
  if (!ok) throw StateError('Check failed');
}

void main() {
  int n = 0, correct = 0, count = 0, forced = 0;
  for (final group in holdout.entries) {
    int hits = 0, shown = 0;
    for (final name in group.value) {
      ensure(
        !examples.values
            .expand((x) => x)
            .map(normalize)
            .contains(normalize(name)),
      );
      n++;
      final label = merchantModel.predict(name);
      if (merchantModel.predict(name, abstain: false) == group.key) forced++;
      if (label != null) {
        count++;
        shown++;
      }
      if (label == group.key) {
        correct++;
        hits++;
      }
    }
    print('${group.key} $hits correct, $shown shown / 8');
  }
  print(
    '$correct correct among $count suggestions from $n examples. Unfiltered correct $forced/$n.',
  );
  ensure(suggest(Book.empty(), 'UPI 12345') == null);
  ensure(suggest(Book.empty(), 'Blinkit') == 'Groceries');
  ensure(suggest(Book.empty(), 'Amazon') == 'Shopping');
  final b = Book.empty();
  for (int i = 1; i <= 28; i++) {
    b.items.add(
      RecordItem(
        '$i',
        'Cafe',
        'Dining',
        i == 28 ? -100000 : -10000,
        istInstant(
          '2026-04-${i.toString().padLeft(2, '0')}',
          12,
          0,
        ).millisecondsSinceEpoch,
      ),
    );
  }
  final review = SpendingReview(b, '2026-04-28');
  ensure(
    review.week == 160000 &&
        review.previous == 70000 &&
        review.nextWeek == 92500,
  );
  ensure(review.unusual.single.amount == -100000);
  ensure(SpendingReview(b, '2026-04-07').nextWeek == null);
  ensure(SpendingReview(b, '2026-04-27').week == 70000);
  b.items.add(
    RecordItem(
      'override',
      'Amazon',
      'Groceries',
      -500,
      istInstant('2026-05-01', 0, 0).millisecondsSinceEpoch,
    ),
  );
  ensure(suggest(b, 'Amazon') == 'Groceries');
  print(
    'Classification, history, outlier, date window and cold start checks passed.',
  );
}
