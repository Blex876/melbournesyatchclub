import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StorageService {
  final FirebaseStorage _store = FirebaseStorage.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<String> uploadProfilePhoto(String uid, File file) async {
    final ref = _store.ref().child('profiles/$uid/profile.jpg');
    final task = await ref.putFile(file);
    final url = await task.ref.getDownloadURL();
    // update user doc
    await _db.collection('users').doc(uid).update({'photoUrl': url});
    return url;
  }

  Future<String> uploadGalleryImage(String uid, File file, {String? filename}) async {
    final name = filename ?? DateTime.now().millisecondsSinceEpoch.toString() + '.jpg';
    final ref = _store.ref().child('galleries/$uid/$name');
    final task = await ref.putFile(file);
    final url = await task.ref.getDownloadURL();
    return url;
  }
}