import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';

Future<XFile> createShareFile(Uint8List bytes, String name) async =>
    XFile.fromData(bytes, name: name, mimeType: 'image/png');
