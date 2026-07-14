import 'dart:io';
import 'dart:typed_data';

import 'package:bustimer/data/repositories/appearance_repository_impl.dart';
import 'package:bustimer/data/services/background_image_service.dart';
import 'package:bustimer/domain/models/background_crop_preset.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Directory directory;
  late _FakeBackgroundImageService imageService;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    directory = await Directory.systemTemp.createTemp('bustimer_appearance_');
    imageService = _FakeBackgroundImageService(directory);
  });

  tearDown(() async {
    if (await directory.exists()) await directory.delete(recursive: true);
  });

  test('重啟時恢復仍存在的背景及裁剪比例', () async {
    final image = File('${directory.path}/saved.jpg');
    await image.writeAsBytes([1, 2, 3]);
    SharedPreferences.setMockInitialValues({
      'appearance_background_path': image.path,
      'appearance_crop_preset': 'ratio3x4',
    });
    final repository = AppearanceRepositoryImpl(imageService: imageService);

    final settings = await repository.load();

    expect(settings.backgroundPath, image.path);
    expect(settings.cropPreset, BackgroundCropPreset.ratio3x4);
  });

  test('保存新背景成功後才刪除舊背景', () async {
    final oldImage = File('${directory.path}/old.jpg');
    await oldImage.writeAsBytes([1]);
    SharedPreferences.setMockInitialValues({
      'appearance_background_path': oldImage.path,
      'appearance_crop_preset': 'screen',
    });
    final repository = AppearanceRepositoryImpl(imageService: imageService);

    final next = await repository.saveBackground(
      Uint8List.fromList([9, 8, 7]),
      preset: BackgroundCropPreset.square,
      screenAspectRatio: 9 / 16,
    );
    final prefs = await SharedPreferences.getInstance();

    expect(await File(next).exists(), isTrue);
    expect(await oldImage.exists(), isFalse);
    expect(prefs.getString('appearance_background_path'), next);
    expect(prefs.getString('appearance_crop_preset'), 'square');
  });

  test('移除背景會清除偏好及本機檔案', () async {
    final image = File('${directory.path}/remove.jpg');
    await image.writeAsBytes([1]);
    SharedPreferences.setMockInitialValues({
      'appearance_background_path': image.path,
    });
    final repository = AppearanceRepositoryImpl(imageService: imageService);

    await repository.removeBackground();
    final prefs = await SharedPreferences.getInstance();

    expect(await image.exists(), isFalse);
    expect(prefs.getString('appearance_background_path'), isNull);
  });
}

class _FakeBackgroundImageService extends BackgroundImageService {
  _FakeBackgroundImageService(this.directory);

  final Directory directory;

  @override
  Future<String?> recoverLostImage() async => null;

  @override
  Future<String> saveCroppedImage(
    Uint8List croppedImage, {
    required double screenAspectRatio,
  }) async {
    final target = File('${directory.path}/next.jpg');
    await target.writeAsBytes(croppedImage);
    return target.path;
  }
}
