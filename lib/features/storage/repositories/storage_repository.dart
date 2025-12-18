import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class StorageRepository {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadRecipePhoto({
    required String userId,
    required String recipeId,
    required File photoFile,
  }) async {
    final photoId = const Uuid().v4();
    final ref = _storage.ref().child('users/$userId/recipes/$recipeId/photos/$photoId.jpg');
    
    await ref.putFile(photoFile);
    return await ref.getDownloadURL();
  }
  
  Future<void> deletePhoto(String pathOrUrl) async {
     // If URL, refFromURL. If path, ref.child.
     // Assuming we store full URL in Firestore for display.
     try {
       await _storage.refFromURL(pathOrUrl).delete();
     } catch (e) {
       // Calm failure
     }
  }
}
