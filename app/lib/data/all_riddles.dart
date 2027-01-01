import 'more_riddles_1.dart';
import 'more_riddles_2.dart';
import 'more_riddles_3.dart';
import 'more_riddles_4.dart';
import 'riddles.dart';

/// Every riddle written for this app. Most exist in Nepali only, and show the
/// same text in both languages.
final List<((String, String), (String, String))> newRiddles = [
  ...riddles,
  for (final table in const [moreRiddles1, moreRiddles2, moreRiddles3, moreRiddles4])
    for (final line in table.trim().split('\n'))
      if (line.split('|') case [final riddle, final answer])
        (('$riddle। के हो?', '$riddle। के हो?'), (answer, answer)),
];
