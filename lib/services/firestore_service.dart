import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth_service.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;
  String? get _uid => AuthService().currentUser?.uid;

  // create user doc if missing
  Future<void> createUserIfMissing() async {
    if (_uid == null) return;
    final doc = _db.collection('users').doc(_uid);
    final snap = await doc.get();
    if (!snap.exists) {
      await doc.set({
        'upiId': '',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // UPI
  Future<void> setUserUpiId(String upiId) async {
    if (_uid == null) return;
    await _db.collection('users').doc(_uid).set({'upiId': upiId}, SetOptions(merge: true));
  }

  Future<String> getUserUpiId() async {
    if (_uid == null) return '';
    final snap = await _db.collection('users').doc(_uid).get();
    return (snap.data()?['upiId'] as String?) ?? '';
  }

  // Friends
  Future<void> addFriend(String name, String contact) async {
    if (_uid == null) return;
    await _db.collection('users').doc(_uid).collection('friends').add({
      'name': name,
      'contact': contact,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<Map<String, dynamic>>> getFriends() async {
    if (_uid == null) return [];
    final snapshot = await _db.collection('users').doc(_uid).collection('friends').orderBy('createdAt', descending: false).get();
    return snapshot.docs.map((d) => {'id': d.id, ...d.data()}).toList();
  }

  // Create split requests (one doc per friend) and return list of {name, link}
  Future<List<Map<String, String>>> createSplitRequests({
    required double totalAmount,
    required String note,
    required List<Map<String, dynamic>> selectedFriends, // list of friend docs: {id,name,contact}
  }) async {
    if (_uid == null) return [];
    final upiId = await getUserUpiId();
    if (upiId.isEmpty) throw Exception('Set UPI ID first');

    final perHead = double.parse((totalAmount / selectedFriends.length).toStringAsFixed(2));
    final reqCol = _db.collection('users').doc(_uid).collection('requests');
    final batch = _db.batch();
    final List<Map<String, String>> links = [];

    for (final f in selectedFriends) {
      final friendName = (f['name'] as String?) ?? 'Friend';
      final link = _buildUpiLink(pa: upiId, pn: friendName, am: perHead.toStringAsFixed(2), tn: note);
      final doc = reqCol.doc();
      batch.set(doc, {
        'friendId': f['id'],
        'friendName': friendName,
        'friendContact': f['contact'] ?? '',
        'amount': perHead,
        'total': totalAmount,
        'note': note,
        'upiLink': link,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
      links.add({'name': friendName, 'link': link, 'requestId': doc.id});
    }

    await batch.commit();
    return links;
  }

  // stream requests for current user
  Stream<List<Map<String, dynamic>>> streamMyRequests() {
    if (_uid == null) return const Stream.empty();
    return _db
        .collection('users')
        .doc(_uid)
        .collection('requests')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  Future<void> updateRequestStatus(String requestId, String status) async {
    if (_uid == null) return;
    await _db.collection('users').doc(_uid).collection('requests').doc(requestId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  String _buildUpiLink({
    required String pa,
    required String pn,
    required String am,
    required String tn,
  }) {
    final encodedPn = Uri.encodeComponent(pn);
    final encodedTn = Uri.encodeComponent(tn);
    return 'upi://pay?pa=$pa&pn=$encodedPn&am=$am&tn=$encodedTn&cu=INR';
  }
}
