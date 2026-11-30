import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';

import 'share_file_provider_stub.dart'
    if (dart.library.io) 'share_file_provider_io.dart'
    as platform;

Future<XFile> createShareFile(Uint8List bytes, String name) =>
    platform.createShareFile(bytes, name);
