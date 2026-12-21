import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

class UploadedMediaResult {
  const UploadedMediaResult({
    required this.fileName,
    required this.downloadUrl,
    required this.sizeBytes,
    this.isMock = false,
  });

  final String fileName;
  final String downloadUrl;
  final int sizeBytes;
  final bool isMock;
}

/// Cross-platform media picker and Firebase Storage upload helper.
///
/// In Demo Mode, returns a synthetic preview reference after reading the file
/// metadata so the report form can be exercised before Firebase Storage is configured.
class MediaUploadHelper {
  MediaUploadHelper({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<XFile?> pickIssuePhoto() async {
    try {
      return await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 82,
        maxWidth: 1600,
      );
    } catch (e) {
      debugPrint('Image picker cancelled or unavailable: $e');
      return null;
    }
  }

  Future<UploadedMediaResult> uploadIssueMedia({
    required XFile file,
    required String orgId,
    required String vin,
    required bool isDemoMode,
  }) async {
    final Uint8List bytes = await file.readAsBytes();
    final safeName =
        '${DateTime.now().millisecondsSinceEpoch}_${file.name.replaceAll(' ', '_')}';

    if (isDemoMode) {
      return UploadedMediaResult(
        fileName: file.name,
        downloadUrl: 'demo-storage://$orgId/$vin/$safeName',
        sizeBytes: bytes.length,
        isMock: true,
      );
    }

    final ref = FirebaseStorage.instance
        .ref()
        .child('issue_media')
        .child(orgId)
        .child(vin)
        .child(safeName);

    final metadata = SettableMetadata(
      contentType: file.mimeType ?? 'image/jpeg',
      customMetadata: {
        'orgId': orgId,
        'vin': vin,
      },
    );

    final snapshot = await ref.putData(bytes, metadata);
    final url = await snapshot.ref.getDownloadURL();
    return UploadedMediaResult(
      fileName: file.name,
      downloadUrl: url,
      sizeBytes: bytes.length,
    );
  }
}
