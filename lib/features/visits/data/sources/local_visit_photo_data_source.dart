import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/repositories/visit_photo_repository.dart';

class LocalVisitPhotoDataSource implements VisitPhotoRepository {
  LocalVisitPhotoDataSource(this.imagePicker);

  final ImagePicker imagePicker;

  @override
  Future<String?> captureShopFrontPhoto() async {
    final photo = await imagePicker.pickImage(
      source: ImageSource.camera,
      imageQuality: 82,
      maxWidth: 1920,
    );
    if (photo == null) return null;

    final documents = await getApplicationDocumentsDirectory();
    final photoDirectory = Directory('${documents.path}/visit_photos');
    await photoDirectory.create(recursive: true);

    final extension = photo.name.contains('.')
        ? photo.name.split('.').last
        : 'jpg';
    final savedPhoto = File(
      '${photoDirectory.path}/visit_${DateTime.now().microsecondsSinceEpoch}.$extension',
    );
    await File(photo.path).copy(savedPhoto.path);
    return savedPhoto.path;
  }
}
