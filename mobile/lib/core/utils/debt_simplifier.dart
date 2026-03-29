import 'dart:math';
import '../../features/balances/data/models/balance_member_model.dart';
import '../../features/balances/data/models/settlement_model.dart';

/// Reduces a list of member net-balances into the minimum number of
/// transactions needed to settle the group.
///
/// Algorithm: greedy net-flow matching — O(n²).
///   Repeatedly pair the member who owes the most with the member who is
///   owed the most, transfer the lesser of the two amounts, and repeat
///   until everyone's net is ~zero.
///
/// Example — 5 people, 8 naive transactions → 3 simplified transactions.
List<SettlementModel> simplifyDebts(List<BalanceMemberModel> balances) {
  // Build mutable working list, skip anyone already at zero
  final people = balances
      .where((b) => b.net.abs() > 0.01)
      .map((b) => _Node(b.userId, b.name, b.net))
      .toList();

  final result = <SettlementModel>[];

  while (true) {
    if (people.length < 2) break;

    // Sort ascending: index 0 = biggest debtor (most negative net)
    //                 last  = biggest creditor (most positive net)
    people.sort((a, b) => a.net.compareTo(b.net));

    final debtor   = people.first;
    final creditor = people.last;

    // Both sides effectively zero → done
    if (debtor.net >= -0.01 || creditor.net <= 0.01) break;

    final transfer = min(-debtor.net, creditor.net);

    result.add(SettlementModel(
      fromUserId: debtor.userId,
      fromName:   debtor.name,
      toUserId:   creditor.userId,
      toName:     creditor.name,
      amount:     double.parse(transfer.toStringAsFixed(2)),
    ));

    debtor.net   += transfer;
    creditor.net -= transfer;

    // Drop anyone now settled
    people.removeWhere((p) => p.net.abs() <= 0.01);
  }

  return result;
}

class _Node {
  final String userId;
  final String name;
  double net;
  _Node(this.userId, this.name, this.net);
}
