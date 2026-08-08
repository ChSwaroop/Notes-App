import 'dart:io';
import 'package:cloudinary_api/src/response/upload_result.dart';
import 'package:cloudinary_api/uploader/cloudinary_uploader.dart';
import 'package:cloudinary_api/uploader/uploader_response.dart';
import 'package:cloudinary_url_gen/cloudinary.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloudinary_api/src/request/model/uploader_params.dart';
import 'package:notes/constants.dart';

class CloudinaryService {
  Cloudinary cloudinary = Cloudinary.fromCloudName(cloudName: cloudName)
    ..config.apiConfig.chunkSize = 100 * 1024 * 1024;

  // Pick and upload multiple images
  Future<List<String>> uploadMultipleImages(List<XFile> images) async {
    if (images.isEmpty) {
      return [];
    }

    try {
      final uploadFutures = <Future<UploaderResponse<UploadResult>>>[];
      for (final image in images) {
        final future = cloudinary.uploader().upload(
              File(image.path),
              params: UploadParams(
                folder: 'userUploads',
                uploadPreset: 'something',
                unsigned: true,
              ),
            );
        if (future != null) uploadFutures.add(future);
      }

      final responses = await Future.wait(uploadFutures);

      final urls = <String>[];
      for (var i = 0; i < responses.length; i++) {
        final r = responses[i];
        final url = r.data?.secureUrl;
        debugPrint(
          'Cloudinary[$i] status=${r.responseCode} '
          'error=${r.error?.message} secureUrl=$url '
          'raw=${r.rawResponse}',
        );
        if (url != null) urls.add(url);
      }
      return urls;
    } catch (e, st) {
      debugPrint('Bulk upload failed: $e\n$st');
      rethrow;
    }
  }
}
