import 'dart:typed_data';

class PetRepository {
  Future<String> uploadPetImage({
    required String ownerId,
    required String petId,
    required Uint8List bytes,
    String? fileName,
  }) async {
    // Real Firebase Storage upload should be added here with real project config.
    return '';
  }
}
