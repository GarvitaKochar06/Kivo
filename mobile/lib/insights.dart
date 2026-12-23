import 'dart:math';

import 'weights.dart';

import 'book.dart';

// Hand-labelled examples for a prototype. Never fit on income records.
const examples = <String, List<String>>{
  'Dining': [
    'Coffee House',
    'Cafe Coffee Day',
    'Chai Point',
    'Zomato',
    'Swiggy',
    'The Pizza Kitchen',
    'Urban Bakery',
    'Dosa Cafe',
    'Burger King',
    'Tea Corner',
    'Starbucks',
    'Green Restaurant',
    'Dominos',
    'Barista Espresso',
    'Taco Bell',
    'Blue Tokai',
  ],
  'Groceries': [
    'Blinkit',
    'Zepto',
    'BigBasket',
    'DMart',
    'Fresh Mart',
    'City Grocers',
    'Organic Vegetables',
    'Milk Basket',
    'Reliance Fresh',
    'JioMart',
    'More Supermarket',
    'Fruit Shop',
    'Dairy Farm',
    'Nature Grocery',
    'Kirana Store',
    'Instamart',
  ],
  'Shopping': [
    'Amazon',
    'Flipkart',
    'Myntra',
    'Ajio',
    'Nykaa',
    'Meesho',
    'Max Fashion',
    'Footwear Studio',
    'Westside',
    'Zudio',
    'Fashion Bazaar',
    'Shoe Store',
    'Electronics World',
    'Book Depot',
    'India Clothing',
    'Mobile Accessories',
  ],
  'Transport': [
    'Uber',
    'Ola Cabs',
    'Delhi Metro',
    'Namma Yatri',
    'Rapido',
    'Auto Rickshaw',
    'Railway Ticket',
    'IRCTC',
    'City Bus',
    'Metro Card',
    'Taxi Services',
    'Airport Cab',
    'Indian Oil',
    'Petrol Pump',
    'Parking Fee',
    'FASTag',
  ],
  'Bills': [
    'Airtel Recharge',
    'Jio Fiber',
    'Vi Postpaid',
    'Electricity Board',
    'Water Bill',
    'Broadband Services',
    'Gas Agency',
    'Internet Bill',
    'Power Supply',
    'BSNL',
    'Rent Payment',
    'Mobile Recharge',
    'LPG Gas',
    'DTH Recharge',
    'Energy Utilities',
    'Electric Company',
  ],
};

String normalize(String name) => name
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z]+'), ' ')
    .split(' ')
    .where(
      (w) =>
          w.isNotEmpty &&
          !{
            'upi',
            'pvt',
            'ltd',
            'pay',
            'pos',
            'in',
            'txn',
            'payment',
          }.contains(w),
    )
    .join(' ');

// Multinomial naive Bayes on character trigrams with Laplace smoothing.
class MerchantModel {
  final counts = <String, Map<String, int>>{};
  final totals = <String, int>{};
  final vocab = <String>{};
  Set<String> tokens(String text) {
    final out = <String>{};
    for (final word in normalize(text).split(' ')) {
      if (word.length < 3) continue;
      final w = '^$word~';
      for (int i = 0; i + 3 <= w.length; i++) {
        out.add(w.substring(i, i + 3));
      }
    }
    return out;
  }

  MerchantModel() {
    for (final group in examples.entries) {
      final map = counts[group.key] = <String, int>{};
      int size = 0;
      for (final name in group.value) {
        for (final t in tokens(name)) {
          map[t] = (map[t] ?? 0) + 1;
          vocab.add(t);
          size++;
        }
      }
      totals[group.key] = size;
    }
  }
  String? predict(String text, {bool abstain = true}) {
    final all = tokens(text);
    final known = all.intersection(vocab);
    if (known.isEmpty ||
        abstain && (known.length < 3 || known.length / all.length < .48))
      return null;
    final scores = <String, double>{};
    for (final c in counts.keys) {
      scores[c] = known.fold<double>(
        0,
        (s, t) =>
            s + log(((counts[c]![t] ?? 0) + 1) / (totals[c]! + vocab.length)),
      );
    }
    final ranked = scores.keys.toList()
      ..sort((a, b) => scores[b]!.compareTo(scores[a]!));
    if (abstain && scores[ranked.first]! - scores[ranked[1]]! < 1.35)
      return null;
    return ranked.first;
  }
}

final merchantModel = MerchantModel();

String? suggest(Book book, String name) {
  final label = normalize(name);
  if (label.length < 3) return null;
  final prior = book.items
      .where((e) => e.amount < 0 && normalize(e.name) == label)
      .map((e) => e.category)
      .toSet();
  if (prior.isNotEmpty) return prior.length == 1 ? prior.single : null;
  return merchantModel.predict(name);
}

class SpendingReview {
  final totals = List<int>.filled(28, 0);
  final byMerchant = <String, int>{};
  final frequency = <String, int>{};
  final expenses = <RecordItem>[];
  final unusual = <RecordItem>[];
  int? nextWeek, modelWeek;
  final flagged = <RecordItem>[];
  int get week => totals.skip(21).fold(0, (a, b) => a + b);
  int get previous => totals.skip(14).take(7).fold(0, (a, b) => a + b);
  SpendingReview(Book book, String date) {
    final end = DateTime.parse('${date}T00:00Z');
    final past = <String, List<int>>{};
    final relevant =
        book.items.where((e) => e.day.compareTo(date) <= 0).toList()
          ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    final seen = <String>{};
    final loggedDays = <String>{};
    for (final e in relevant) {
      if (e.amount >= 0) continue;
      final age = end.difference(DateTime.parse('${e.day}T00:00Z')).inDays;
      if (age >= 28) continue;
      loggedDays.add(e.day);
      final n = -e.amount;
      totals[27 - age] += n;
      final fresh = seen.add(e.name.trim().toLowerCase());
      final history = past.putIfAbsent(e.category, () => []);
      if (age < 7) {
        expenses.add(e);
        final k = e.name.trim().toLowerCase();
        byMerchant[k] = (byMerchant[k] ?? 0) + n;
        frequency[k] = (frequency[k] ?? 0) + 1;
        if (history.length >= 12) {
          final prior = history.sublist(history.length - 12)..sort();
          final median = (prior[5] + prior[6]) / 2;
          final score =
              chargeWeights[0] +
              chargeWeights[1] * log(n / median) +
              (fresh ? chargeWeights[2] : 0);
          if (score >= 0) flagged.add(e);
        }
        if (history.length >= 5) {
          final sorted = [...history]..sort();
          final q1 = sorted[sorted.length ~/ 4],
              q3 = sorted[3 * sorted.length ~/ 4];
          if (n > q3 + max(q3, 2 * (q3 - q1))) unusual.add(e);
        }
      }
      history.add(n);
    }
    // Treat gaps as zero only with enough history to show a baseline.
    if (loggedDays.length >= 14 && totals.take(7).any((v) => v > 0)) {
      double estimate = weeklyWeights.first * 1000000;
      for (int i = 0; i < 4; i++) {
        final sum = totals.skip(7 * i).take(7).fold<int>(0, (a, b) => a + b);
        estimate += weeklyWeights[i + 1] * sum;
      }
      modelWeek = max(0, estimate.round());
      nextWeek = (totals.fold<int>(0, (a, b) => a + b) / 4).round();
    }
  }
}
