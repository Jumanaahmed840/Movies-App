import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:movie_app/models/user_model.dart';

class UserDatabase {
  final FirebaseFirestore _firestore;

  UserDatabase({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<UserModel> getCollectionReference() {
    return _firestore.collection('users').withConverter<UserModel>(
      fromFirestore: UserModel.fromFirestore,
      toFirestore: (user, _) => user.toFirestore(),
    );
  }

  Future<void> saveUser(UserModel user) async {
    await getCollectionReference().doc(user.uid).set(user);
  }

  Future<UserModel?> getUser(String uid) async {
    final snapshot = await getCollectionReference().doc(uid).get();
    return snapshot.data();
  }

  Future<UserModel> saveUserIfAbsent(UserModel user) async {
    final existing = await getUser(user.uid);
    if (existing != null) {return existing;}
    await saveUser(user);
    return user;
  }

  Future<void> updateUser(UserModel user) async {
    await getCollectionReference()
        .doc(user.uid)
        .set(user, SetOptions(merge: true));
  }

  Future<void> deleteUser(String uid) async {
    await getCollectionReference().doc(uid).delete();
  }
}
