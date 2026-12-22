import '../lib/ledger.dart';

void main() {
  final day = Day();
  for (int i = 0; i < 4; i++) {
    day.stage = i;
    if (day.balance != [10000000, 9975000, 9910000, 9790000][i])
      throw StateError('Stage $i');
  }
  if (day.remaining != -60000 || inr(day.balance) != '₹97,900')
    throw StateError('Recap');
  day.manual.add(Entry('Metro', 'Transport', 'Manual', -parseMoney('32.25')!));
  if (day.categories['Transport'] != 3225 || inr(day.balance) != '₹97,867.75')
    throw StateError('Manual');
  if (parseMoney('0') != null || parseMoney('1.002') != null)
    throw StateError('Invalid input');
  print('All sample-day checks passed.');
}
