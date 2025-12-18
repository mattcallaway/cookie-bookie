import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:cookie_bookie/features/groups/models/group_models.dart';

class GroupRepository extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<Group> _myGroups = [];
  List<Group> get myGroups => _myGroups;
  
  // Subscription management
  // In a real app we'd manage this subscription more carefully (e.g. init on auth state)
  // For MVP we can expose a method to init listening or use a StreamProvider.
  // Using ChangeNotifier for compatibility with existing UI code.

  void listenToGroups(String userId) {
    _firestore.collection('groups')
      .where('members', arrayContains: {'userId': userId}) // This complex query might need index or simpler structure.
      // Firestore structure check: memberIds array is better for query.
      // Let's assume schema changed to have 'memberIds' array.
      .where('memberIds', arrayContains: userId)
      .snapshots()
      .listen((snapshot) {
        _myGroups = snapshot.docs.map((doc) {
           final data = doc.data();
           return Group(
             id: doc.id,
             name: data['name'] ?? '',
             description: data['description'] ?? '',
             createdBy: data['createdBy'] ?? '',
             members: (data['members'] as List<dynamic>? ?? []).map((m) => 
               UserStub(id: m['userId'], displayName: m['displayName'])
             ).toList(),
             createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
           );
        }).toList();
        notifyListeners();
    });
  }

  Future<void> createGroup(String name, String description, String userId, String userName) async {
    final memberStub = {'userId': userId, 'displayName': userName};
    await _firestore.collection('groups').add({
      'name': name,
      'description': description,
      'createdBy': userId,
      'createdAt': FieldValue.serverTimestamp(),
      'memberIds': [userId],
      'members': [memberStub]
    });
  }

  Future<void> joinGroup(String groupId, String userId, String userName) async {
    // Stub logic from before used ID as code.
    // For Firestore, we need real ID.
    // If we want "Join Code", we'd query by code field.
    // Assuming groupId IS the code for MVP simplicity but in Firestore ID is UUID.
    // Let's assume we query by a 'inviteCode' field if implemented, or just ID.
    // Simplifying: User enters ID (or we simulate ID lookup).
    
    // Proper Firebase way: transactional update to array.
    final memberStub = {'userId': userId, 'displayName': userName};
    final groupRef = _firestore.collection('groups').doc(groupId);
    
    await groupRef.update({
      'memberIds': FieldValue.arrayUnion([userId]),
      'members': FieldValue.arrayUnion([memberStub])
    });
  }

  Future<void> leaveGroup(String groupId, String userId) async {
     // Need to remove from 'members' array which is object list?
     // FieldValue.arrayRemove works only if exact element match.
     // This is tricky with object arrays if displayName changes.
     // Better schema: 'members' subcollection OR just 'memberIds' array + separate user lookups.
     // MVP: just remove from memberIds so queries stop showing it?
     // No, UI needs member list.
     // Detailed solution: Read, modify, Write.
     
     await _firestore.runTransaction((transaction) async {
        final doc = await transaction.get(_firestore.collection('groups').doc(groupId));
        if (!doc.exists) return;
        
        final List<dynamic> members = List.from(doc.data()!['members'] ?? []);
        members.removeWhere((m) => m['userId'] == userId);
        
        transaction.update(doc.reference, {
          'members': members,
          'memberIds': FieldValue.arrayRemove([userId])
        });
     });
  }

  Future<void> updateGroup(String groupId, String name, String description) async {
    await _firestore.collection('groups').doc(groupId).update({
      'name': name,
      'description': description
    });
  }
  
  Group? getGroup(String id) {
    try {
      return _myGroups.firstWhere((g) => g.id == id);
    } catch (e) {
      return null;
    }
  }
}
