import 'dart:io';

import 'package:camera/camera.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class LocalPhotoStorageService {
  Future<XFile> save({
    required XFile source,
    required String directory,
    required String fileName,
  }) async {
    final appDirectory = await getApplicationDocumentsDirectory();

    final targetDirectory = Directory(path.join(appDirectory.path, directory));

    await targetDirectory.create(recursive: true);

    final extension = path.extension(source.path);

    final targetPath = path.join(targetDirectory.path, '$fileName$extension');

    final savedFile = await File(source.path).copy(targetPath);

    return XFile(savedFile.path);
  }

  Future<void> delete(String path) async {
    final file = File(path);

    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> deleteAll(List<String> paths) async {
    for (final path in paths) {
      await delete(path);
    }
  }
}
