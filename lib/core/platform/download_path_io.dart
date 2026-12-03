import 'dart:io';

import 'package:path_provider/path_provider.dart';

Future<String> fadStoreDownloadDirectory() async {
  final root = await getTemporaryDirectory();
  final directory = Directory('${root.path}/fadstore_downloads');
  if (!await directory.exists()) {
    await directory.create(recursive: true);
  }
  return directory.path;
}
