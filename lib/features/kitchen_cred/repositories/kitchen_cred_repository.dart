import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart'; 
import 'package:uuid/uuid.dart';
import 'package:cookie_bookie/features/kitchen_cred/models/cred_models.dart';

class KitchenCredRepository extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<KitchenCredLedgerEntry> _ledger = [];
  List<Milestone> _milestones = []; // Local cache of milestones
  final Set<String> _unlockedRewardIds = {};
  String? _equippedApronId;
  
  // Stub Inventory (static)
  final List<RewardItem> allRewards = [
    RewardItem(id: 'apron_basic', type: RewardType.apron, name: 'Basic Canvas', unlockCost: 0),
    RewardItem(id: 'apron_chef', type: RewardType.apron, name: 'Head Chef', unlockCost: 100),
    RewardItem(id: 'badge_first_cook', type: RewardType.badge, name: 'First Cook', unlockedByMilestoneCode: 'FIRST_COOK'),
  ];
  
  KitchenCredRepository() {
      // Default unlock logic handled in listen
  }

  int get totalScore => _ledger.fold(0, (sum, item) => sum + item.amount);
  List<Milestone> get myMilestones => List.unmodifiable(_milestones);
  String? get equippedApronId => _equippedApronId;
  
  bool isRewardUnlocked(String id) => _unlockedRewardIds.contains(id);

  // Init listener
  void listenToUser(String userId) {
    // Ledger
    _firestore.collection('cred_ledger')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .listen((snapshot) {
           _ledger = snapshot.docs.map((d) {
             final data = d.data();
             return KitchenCredLedgerEntry(
               id: d.id,
               userId: data['userId'],
               reason: KitchenCredReason.values[data['reason'] ?? 0],
               amount: data['amount'] ?? 0,
               createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now()
             );
           }).toList().cast<KitchenCredLedgerEntry>();
           
           _checkUnlockables();
           notifyListeners();
        });

     // Milestones
     _firestore.collection('users').doc(userId).collection('milestones')
        .snapshots()
        .listen((snapshot) {
           _milestones = snapshot.docs.map((d) {
              final data = d.data();
              return Milestone(
                id: d.id,
                code: data['code'],
                title: data['title'],
                description: data['description'],
                achievedAt: (data['achievedAt'] as Timestamp?)?.toDate() ?? DateTime.now()
              );
           }).toList();
           _checkUnlockables();
           notifyListeners();
        });
        
     // Profile for equipped
     _firestore.collection('users').doc(userId).snapshots().listen((doc) {
        if(doc.exists) {
           _equippedApronId = doc.data()?['equippedApronId'] ?? 'apron_basic';
           notifyListeners();
        }
     });
  }

  void _checkUnlockables() {
      // Recalc locally from ledger/milestones which rewards are open
      _unlockedRewardIds.clear();
      _unlockedRewardIds.add('apron_basic'); // Default
      
      for(var r in allRewards) {
         if (r.unlockedByMilestoneCode != null && _milestones.any((m) => m.code == r.unlockedByMilestoneCode)) {
             _unlockedRewardIds.add(r.id);
         }
         // Cost logic?
         // If we implemented spending, we'd check ledger for 'purchase' events.
         // If "unlock at X points" (lifetime), we check total score.
         // Current logic: simple cost check against current total.
         if (r.unlockCost > 0 && totalScore >= r.unlockCost) {
            _unlockedRewardIds.add(r.id);
         }
      }
  }

  Future<void> addEntry({required String userId, required KitchenCredReason reason}) async {
     final amount = KitchenCredLedgerEntry.getAmountFor(reason);
     await _firestore.collection('cred_ledger').add({
       'userId': userId,
       'reason': reason.index,
       'amount': amount,
       'createdAt': FieldValue.serverTimestamp()
     });
     
     // Milestone logic usually server-side, but MVP client-side:
     _checkMilestonesForAction(userId, reason);
  }
  
  Future<void> _checkMilestonesForAction(String userId, KitchenCredReason reason) async {
     // Stub: First Note
     if (reason == KitchenCredReason.addNote && !_hasMilestone('FIRST_NOTE')) {
        await _grantMilestone(userId, 'FIRST_NOTE', 'Noter', 'Added a helpful note.');
     }
  }
  
  bool _hasMilestone(String code) => _milestones.any((m) => m.code == code);

  Future<void> _grantMilestone(String userId, String code, String title, String desc) async {
      final id = Uuid().v4();
      await _firestore.collection('users').doc(userId).collection('milestones').doc(code).set({
         'code': code,
         'title': title,
         'description': desc,
         'achievedAt': FieldValue.serverTimestamp()
      });
  }

  Future<void> equipApron(String userId, String apronId) async {
    if (_unlockedRewardIds.contains(apronId)) {
      await _firestore.collection('users').doc(userId).update({
        'equippedApronId': apronId
      });
    }
  }
  
  // Note: Unlock reward 'spending' logic removed for simplicity in this migration step
  // to avoid complex transaction logic. Moving to "Unlock at X Total Score".
  void unlockReward(String rewardId) { 
     // No-op, auto calculated.
     // If implementing purchase, would write negative ledger entry.
  }
}
