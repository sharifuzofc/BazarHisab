import 'dart:convert';
import 'package:googleapis/drive/v3.dart' as drive;
import '../utils/auth_http_client.dart';

class DriveBackupService {
  static const String folderName = 'BazarHisabApp';
  static const String fileName = 'backup_expenses.json';

  /// Ensure folder exists and return its id.
  Future<String?> _getOrCreateFolderId(drive.DriveApi api) async {
    final list = await api.files.list(
      q: "mimeType='application/vnd.google-apps.folder' and name='$folderName' and trashed=false",
      $fields: 'files(id, name)',
    );
    if (list.files != null && list.files!.isNotEmpty) {
      return list.files!.first.id;
    }
    final folder = drive.File()
      ..name = folderName
      ..mimeType = 'application/vnd.google-apps.folder';
    final created = await api.files.create(folder);
    return created.id;
  }

  /// Find file id of expenses_backup.json in the given folder.
  Future<String?> _getFileId(drive.DriveApi api, String folderId) async {
    final list = await api.files.list(
      q: "'$folderId' in parents and name='$fileName' and trashed=false",
      $fields: 'files(id, name)',
    );
    if (list.files != null && list.files!.isNotEmpty) {
      return list.files!.first.id;
    }
    return null;
  }

  /// Upload or update backup file. [data] should be the full backup JSON map.
  Future<void> uploadBackup(String accessToken, Map<String, dynamic> data) async {
    final client = AuthHttpClient(accessToken);
    try {
      final api = drive.DriveApi(client);
      final folderId = await _getOrCreateFolderId(api);
      if (folderId == null) return;
      final content = const JsonEncoder().convert(data);
      final bytes = utf8.encode(content);
      final fileId = await _getFileId(api, folderId);
      if (fileId != null) {
        await api.files.update(
          drive.File(),
          fileId,
          uploadMedia: drive.Media(
            Stream.value(bytes),
            bytes.length,
          ),
        );
      } else {
        final file = drive.File()
          ..name = fileName
          ..parents = [folderId];
        await api.files.create(
          file,
          uploadMedia: drive.Media(
            Stream.value(bytes),
            bytes.length,
          ),
        );
      }
    } finally {
      client.close();
    }
  }

  /// Download and parse backup file. Returns null if not found or error.
  Future<Map<String, dynamic>?> restoreBackup(String accessToken) async {
    final client = AuthHttpClient(accessToken);
    try {
      final api = drive.DriveApi(client);
      final folderId = await _getOrCreateFolderId(api);
      if (folderId == null) return null;
      final fileId = await _getFileId(api, folderId);
      if (fileId == null) return null;
      final url = Uri.parse('https://www.googleapis.com/drive/v3/files/$fileId?alt=media');
      final resp = await client.get(url);
      if (resp.statusCode != 200) return null;
      return jsonDecode(resp.body) as Map<String, dynamic>?;
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
  }
}
