import 'package:flutter/foundation.dart';
import 'package:cookie_bookie/features/groups/models/group_models.dart';

class GroupRepository extends ChangeNotifier {
  // In-memory storage
  final List<Group> _groups = [];
  
  // Current user stub (mock)
  final UserStub currentUser = UserStub(id: 'me', displayName: 'You');

  List<Group> get myGroups => _groups.where((g) => g.members.any((m) => m.id == currentUser.id)).toList();

  void createGroup(String name, String description) {
    final group = Group(
      name: name,
      description: description,
      createdBy: currentUser.id,
      members: [currentUser],
    );
    _groups.add(group);
    notifyListeners();
  }

  void joinGroup(String code) {
    // Stub logic: If code is "COOKIE", join a sample group.
    // Otherwise join a generic one if not already created logic.
    // For now, let's just make a "Joined Group"
    if (code.toUpperCase() == 'FAIL') return; 

    final group = Group(
      name: "Joined Group ($code)",
      createdBy: "other",
      members: [currentUser, UserStub(id: 'friend', displayName: 'Friend')],
    );
    _groups.add(group);
    notifyListeners();
  }
  
  void leaveGroup(String groupId) {
    _groups.removeWhere((g) => g.id == groupId);
    notifyListeners();
  }

  void updateGroup(String groupId, String name, String description) {
    final index = _groups.indexWhere((g) => g.id == groupId);
    if (index != -1) {
      final old = _groups[index];
      _groups[index] = Group(
        id: old.id,
        name: name,
        description: description,
        createdBy: old.createdBy,
        members: old.members,
        createdAt: old.createdAt,
      );
      notifyListeners();
    }
  }

  Group? getGroup(String id) {
    try {
      return _groups.firstWhere((g) => g.id == id);
    } catch (e) {
      return null;
    }
  }
}
