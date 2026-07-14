import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image/image.dart' as image_lib;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class BackgroundImageException implements Exception {
  const BackgroundImageException(this.message);

  final String message;

  @override
  String toString() => message;
}

class BackgroundImageService {
  BackgroundImageService({
    ImagePicker? picker,
    Future<Directory> Function()? temporaryDirectory,
    Future<Directory> Function()? supportDirectory,
  }) : _picker = picker ?? ImagePicker(),
       _temporaryDirectory = temporaryDirectory ?? getTemporaryDirectory,
       _supportDirectory = supportDirectory ?? getApplicationSupportDirectory;

  final ImagePicker _picker;
  final Future<Directory> Function() _temporaryDirectory;
  final Future<Directory> Function() _supportDirectory;

  Future<String?> pickFromGallery() async {
    try {
      final selected = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 4096,
        maxHeight: 4096,
        imageQuality: 95,
        requestFullMetadata: false,
      );
      if (selected == null) return null;
      return _preparePickedFile(selected);
    } on BackgroundImageException {
      rethrow;
    } on Object {
      throw const BackgroundImageException('未能開啟相片圖庫，請檢查相片權限後再試。');
    }
  }

  Future<String?> recoverLostImage() async {
    try {
      final response = await _picker.retrieveLostData();
      if (response.isEmpty) return null;
      if (response.exception != null) {
        throw const BackgroundImageException('系統未能恢復剛才選擇的相片，請重新選擇。');
      }
      final files = response.files;
      if (files == null || files.isEmpty) return null;
      return _preparePickedFile(files.first);
    } on BackgroundImageException {
      rethrow;
    } on Object {
      throw const BackgroundImageException('系統未能恢復剛才選擇的相片，請重新選擇。');
    }
  }

  Future<String> copyForRecrop(String sourcePath) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw const BackgroundImageException('原有背景圖片已不存在，請重新選擇相片。');
    }
    final directory = await _pendingDirectory();
    final target = File(
      path.join(
        directory.path,
        'background_pending_${DateTime.now().microsecondsSinceEpoch}.jpg',
      ),
    );
    await source.copy(target.path);
    return target.path;
  }

  Future<String> saveCroppedImage(
    Uint8List croppedImage, {
    required double screenAspectRatio,
  }) async {
    final normalized = await normalizeCroppedImage(
      croppedImage,
      screenAspectRatio: screenAspectRatio,
    );
    final directory = Directory(
      path.join((await _supportDirectory()).path, 'appearance'),
    );
    await directory.create(recursive: true);
    final target = File(
      path.join(
        directory.path,
        'background_${DateTime.now().microsecondsSinceEpoch}.jpg',
      ),
    );
    try {
      await target.writeAsBytes(normalized, flush: true);
      return target.path;
    } on Object {
      if (await target.exists()) await target.delete();
      throw const BackgroundImageException('未能保存背景圖片，原有背景沒有變更。');
    }
  }

  Future<void> deleteFile(String? filePath) async {
    if (filePath == null || filePath.isEmpty) return;
    try {
      final file = File(filePath);
      if (await file.exists()) await file.delete();
    } on Object {
      // 清理失敗不應阻止使用者繼續操作。
    }
  }

  Future<String> _preparePickedFile(XFile selected) async {
    final directory = await _pendingDirectory();
    final target = path.join(
      directory.path,
      'background_pending_${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    try {
      final converted = await FlutterImageCompress.compressAndGetFile(
        selected.path,
        target,
        minWidth: 4096,
        minHeight: 4096,
        quality: 92,
        autoCorrectionAngle: true,
        format: CompressFormat.jpeg,
        keepExif: false,
      );
      if (converted == null) {
        throw const BackgroundImageException(
          '相片格式不受支援，請選擇 JPEG、PNG、HEIC 或 WebP。',
        );
      }
      final prepared = File(converted.path);
      final bytes = await prepared.readAsBytes();
      final valid = await Isolate.run(
        () => image_lib.decodeImage(bytes) != null,
      );
      if (!valid) {
        await deleteFile(prepared.path);
        throw const BackgroundImageException('相片檔案已損壞或無法解碼，請選擇另一張相片。');
      }
      return prepared.path;
    } on BackgroundImageException {
      rethrow;
    } on Object {
      await deleteFile(target);
      throw const BackgroundImageException('未能處理這張相片，請選擇另一張相片。');
    }
  }

  Future<Directory> _pendingDirectory() async {
    final directory = Directory(
      path.join((await _temporaryDirectory()).path, 'bustimer_background'),
    );
    await directory.create(recursive: true);
    return directory;
  }

  static Future<Uint8List> normalizeCroppedImage(
    Uint8List bytes, {
    required double screenAspectRatio,
  }) {
    return Isolate.run(() => _normalizeCroppedImage(bytes, screenAspectRatio));
  }

  static ({int width, int height}) targetPixelSize(double aspectRatio) =>
      _targetPixelSize(aspectRatio);
}

Uint8List _normalizeCroppedImage(Uint8List bytes, double screenAspectRatio) {
  image_lib.Image? decoded;
  try {
    decoded = image_lib.decodeImage(bytes);
  } on Object {
    throw const BackgroundImageException('裁剪結果無法解碼，請重新裁剪。');
  }
  if (decoded == null || decoded.width <= 0 || decoded.height <= 0) {
    throw const BackgroundImageException('裁剪結果無法解碼，請重新裁剪。');
  }
  final decodedRatio = decoded.width / decoded.height;
  final safeScreenRatio = screenAspectRatio.isFinite && screenAspectRatio > 0
      ? screenAspectRatio
      : decodedRatio;
  final ratio = decodedRatio.isFinite && decodedRatio > 0
      ? decodedRatio
      : safeScreenRatio;

  final targetSize = _targetPixelSize(ratio);
  final width = targetSize.width;
  final height = targetSize.height;

  final resized = image_lib.copyResize(
    decoded,
    width: width,
    height: height,
    interpolation: image_lib.Interpolation.cubic,
  );
  resized.exif.clear();
  return Uint8List.fromList(image_lib.encodeJpg(resized, quality: 88));
}

({int width, int height}) _targetPixelSize(double aspectRatio) {
  final ratio = aspectRatio.isFinite && aspectRatio > 0 ? aspectRatio : 9 / 16;
  late int width;
  late int height;
  if (ratio >= 1) {
    height = 1440;
    width = (height * ratio).round();
    if (width > 2560) {
      width = 2560;
      height = (width / ratio).round();
    }
  } else {
    width = 1440;
    height = (width / ratio).round();
    if (height > 2560) {
      height = 2560;
      width = (height * ratio).round();
    }
  }
  return (width: width.clamp(1, 2560), height: height.clamp(1, 2560));
}
