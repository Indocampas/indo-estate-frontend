import 'csv_export_stub.dart'
if (dart.library.html) 'csv_export_web.dart' as platform;

void downloadAdminExcel({
  required String filename,
  required List<List<Object?>> rows,
}) {
  platform.downloadAdminExcel(
    filename: filename,
    rows: rows,
  );
}
