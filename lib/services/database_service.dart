import 'package:hive_flutter/hive_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/goat_model.dart';

class DatabaseService {
  static const String goatsBox = 'goats_box';
  late Box<GoatModel> _goatsBox;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  Future<void> initHive() async {
    await Hive.initFlutter();
    Hive.registerAdapter(GoatModelAdapter());
    _goatsBox = await Hive.openBox<GoatModel>(goatsBox);
  }
  
  Future<User?> signInAnonymously() async {
    try {
      UserCredential userCredential = await _auth.signInAnonymously();
      return userCredential.user;
    } catch (e) {
      print('Error signing in: $e');
      return null;
    }
  }
  
  String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }
  
  List<GoatModel> getLocalGoats() {
    return _goatsBox.values.toList();
  }
  
  Future<void> addLocalGoat(GoatModel goat) async {
    await _goatsBox.put(goat.id, goat);
    await syncToFirebase(goat);
  }
  
  Future<void> updateLocalGoat(GoatModel goat) async {
    goat.updatedAt = DateTime.now();
    await _goatsBox.put(goat.id, goat);
    await syncToFirebase(goat);
  }
  
  Future<void> deleteLocalGoat(String id) async {
    await _goatsBox.delete(id);
    await deleteFromFirebase(id);
  }
  
  Future<void> syncToFirebase(GoatModel goat) async {
    if (_auth.currentUser == null) return;
    
    try {
      goat.userId = _auth.currentUser!.uid;
      goat.updatedAt = DateTime.now();
      await _firestore
          .collection('users')
          .doc(_auth.currentUser!.uid)
          .collection('goats')
          .doc(goat.id)
          .set(goat.toMap());
    } catch (e) {
      print('Error syncing to Firebase: $e');
    }
  }
  
  Future<void> deleteFromFirebase(String id) async {
    if (_auth.currentUser == null) return;
    
    try {
      await _firestore
          .collection('users')
          .doc(_auth.currentUser!.uid)
          .collection('goats')
          .doc(id)
          .delete();
    } catch (e) {
      print('Error deleting from Firebase: $e');
    }
  }
  
  Future<List<GoatModel>> loadFromFirebase() async {
    if (_auth.currentUser == null) return [];
    
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(_auth.currentUser!.uid)
          .collection('goats')
          .get();
      
      List<GoatModel> goats = [];
      for (var doc in snapshot.docs) {
        goats.add(GoatModel.fromMap(doc.data() as Map<String, dynamic>));
      }
      
      for (var goat in goats) {
        await _goatsBox.put(goat.id, goat);
      }
      
      return goats;
    } catch (e) {
      print('Error loading from Firebase: $e');
      return [];
    }
  }
  
  Future<void> syncAllToFirebase() async {
    if (_auth.currentUser == null) return;
    
    for (var goat in _goatsBox.values) {
      await syncToFirebase(goat);
    }
  }
  
  Future<void> close() async {
    await _goatsBox.close();
    await Hive.close();
  }
}