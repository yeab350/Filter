import 'package:csv/csv.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../models/user.dart';

class CsvService {
  Future<List<User>> loadUsersFromAssets(String assetPath) async {
    final csvString = await rootBundle.loadString(assetPath);
    final rows = const CsvToListConverter(
      shouldParseNumbers: false,
      eol: '\n',
    ).convert(csvString);

    if (rows.isEmpty) {
      return [];
    }

    final headers = rows.first
        .map((cell) => cell.toString().replaceAll('\ufeff', '').trim())
        .toList();

    final users = <User>[];

    for (final row in rows.skip(1)) {
      if (row.isEmpty) {
        continue;
      }

      final normalizedRow = List<String>.generate(
        headers.length,
        (index) => index < row.length ? row[index].toString() : '',
      );

      final rowMap = <String, String>{
        for (var i = 0; i < headers.length; i++) headers[i]: normalizedRow[i],
      };

      users.add(User.fromCsvMap(rowMap));
    }

    return users;
  }
}
