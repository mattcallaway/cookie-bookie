import 'package:cookie_bookie/features/groups/models/group_models.dart';
import 'package:cookie_bookie/features/groups/repositories/group_repository.dart';
import 'package:cookie_bookie/features/sharing/repositories/share_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Groups System', () {
    test('Can create a group', () {
      final repo = GroupRepository();
      repo.createGroup("Cookie Club", "For cookie lovers");
      
      expect(repo.myGroups.length, 1);
      expect(repo.myGroups.first.name, "Cookie Club");
      expect(repo.myGroups.first.members.length, 1);
    });

    test('Can update a group', () {
      final repo = GroupRepository();
      repo.createGroup("Initial", "");
      final group = repo.myGroups.first;
      
      repo.updateGroup(group.id, "Updated", "Desc");
      expect(repo.getGroup(group.id)!.name, "Updated");
    });
    
    test('Can leave a group', () {
      final repo = GroupRepository();
      repo.createGroup("Club", "");
      final group = repo.myGroups.first;
      
      repo.leaveGroup(group.id);
      expect(repo.myGroups.isEmpty, true);
    });
  });

  group('Sharing System', () {
    test('Can share a recipe to a group', () {
      final shareRepo = ShareRepository();
      
      shareRepo.shareRecipe(
        recipeId: 'recipe-1',
        sharedBy: 'me',
        targetType: ShareTargetType.group,
        targetId: 'group-1',
        role: ShareRole.contributor
      );
      
      final grants = shareRepo.getGrantsForRecipe('recipe-1');
      expect(grants.length, 1);
      expect(grants.first.targetId, 'group-1');
      expect(grants.first.role, ShareRole.contributor);
    });

    test('Can find shared recipes for user', () {
      final shareRepo = ShareRepository();
      shareRepo.shareRecipe(
         recipeId: 'shared-recipe-1',
         sharedBy: 'other',
         targetType: ShareTargetType.group,
         targetId: 'group-A',
         role: ShareRole.viewer
      );
      
      // User is in group-A
      final accessible = shareRepo.getSharedRecipeIdsForUser('me', ['group-A']);
      expect(accessible.contains('shared-recipe-1'), true);
    });

    test('Can revoke access', () {
      final shareRepo = ShareRepository();
      shareRepo.shareRecipe(
         recipeId: 'r1',
         sharedBy: 'me',
         targetType: ShareTargetType.user,
         targetId: 'u2',
         role: ShareRole.viewer
      );
      
      final grant = shareRepo.getGrantsForRecipe('r1').first;
      shareRepo.revokeAccess(grant.id);
      
      expect(shareRepo.getGrantsForRecipe('r1').isEmpty, true);
    });
  });
}
