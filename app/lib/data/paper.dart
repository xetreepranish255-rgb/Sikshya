import 'dart:math';

import 'models.dart';

/// Picks questions worth exactly [target] marks, or as close below it as the
/// questions allow. Goes round the units so that each gets a turn first.
/// Short questions come first in the paper, as in the final exams.
List<BankQuestion> makePaper(List<BankQuestion> bank, int target, Random random) {
  final byUnit = <int, List<BankQuestion>>{};
  for (final q in [...bank]..shuffle(random)) {
    (byUnit[q.unit] ??= []).add(q);
  }
  final units = byUnit.values.toList()..shuffle(random);
  final longest = units.fold(0, (most, u) => max(most, u.length));
  final queue = [
    for (var i = 0; i < longest; i++)
      for (final u in units)
        if (i < u.length) u[i],
  ];

  // reach[i] holds the totals that questions i and later can make.
  final reach = List.generate(queue.length + 1, (_) => <int>{0});
  for (var i = queue.length - 1; i >= 0; i--) {
    reach[i] = {
      ...reach[i + 1],
      for (final t in reach[i + 1])
        if (t + queue[i].marks <= target) t + queue[i].marks,
    };
  }
  var left = reach[0].reduce(max);
  final paper = <BankQuestion>[];
  for (final (i, q) in queue.indexed) {
    if (reach[i + 1].contains(left - q.marks)) {
      paper.add(q);
      left -= q.marks;
    }
  }
  return paper
    ..sort((a, b) => a.marks != b.marks ? a.marks - b.marks : a.unit - b.unit);
}

int totalMarks(Iterable<BankQuestion> paper) => paper.fold(0, (sum, q) => sum + q.marks);

/// Questions that could take the place of [old] without changing the total.
List<BankQuestion> swapsFor(BankQuestion old, List<BankQuestion> paper, List<BankQuestion> bank) =>
    [for (final q in bank) if (q.marks == old.marks && !paper.contains(q)) q];
