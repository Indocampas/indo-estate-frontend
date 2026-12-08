import 'dart:html' as html;

import 'package:excel/excel.dart';

void downloadAdminExcel({
  required String filename,
  required List<List<Object?>> rows,
}) {
  final workbook = Excel.createExcel();
  final sheet = workbook['Sheet1'];

  CellValue? convertCell(Object? value) {
    if (value == null) {
      return null;
    }

    if (value is int) {
      return IntCellValue(value);
    }

    if (value is double) {
      return DoubleCellValue(value);
    }

    if (value is bool) {
      return BoolCellValue(value);
    }
    return TextCellValue(value.toString());
  }

  for (final row in rows) {
    sheet.appendRow(
      row.map(convertCell).toList(),
    );
  }

  final bytes = workbook.encode();

  if (bytes == null || bytes.isEmpty) {
    throw Exception('Unable to generate Excel report.');
  }

  final excelFilename =
      '${filename.replaceAll(RegExp(r'\.(csv|xlsx)$', caseSensitive: false), '')}.xlsx';

  final blob = html.Blob(
    [bytes],
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  );

  final url = html.Url.createObjectUrlFromBlob(blob);

  final anchor = html.AnchorElement(href: url)
    ..download = excelFilename
    ..style.display = 'none';

  html.document.body?.children.add(anchor);

  anchor.click();
  anchor.remove();

  html.Url.revokeObjectUrl(url);
}
