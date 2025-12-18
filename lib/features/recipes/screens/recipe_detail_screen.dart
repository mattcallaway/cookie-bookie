import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/sharing/repositories/share_repository.dart';
import 'package:cookie_bookie/features/sharing/widgets/share_sheet.dart';
import 'package:cookie_bookie/features/groups/models/group_models.dart'; // ShareGrant
import 'package:cookie_bookie/features/feedback/widgets/note_card.dart';
import 'package:cookie_bookie/shared/widgets/primary_button.dart';

class RecipeDetailScreen extends StatelessWidget {
  final String recipeId;
  final String title;

  const RecipeDetailScreen({super.key, required this.recipeId, required this.title});

  @override
  Widget build(BuildContext context) {
    // Watch grants for this recipe
    final shareRepo = context.watch<ShareRepository>();
    // final grants = shareRepo.getGrantsForRecipe(recipeId); // Moved to StreamBuilder

    return Scaffold(
      backgroundColor: ColorTokens.surfacePrimary,
      appBar: AppBar(
        title: Text(title),
        elevation: 0,
        backgroundColor: ColorTokens.surfacePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => _showShareSheet(context),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Placeholder Recipe Content
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: ColorTokens.surfaceSecondary,
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.broken_image_outlined, size: 48, color: ColorTokens.inkMuted),
            ),
            const SizedBox(height: 24),
            const Text("Ingredients", style: TypeTokens.heading),
            const SizedBox(height: 8),
            const Text("• 2 cups Flour\n• 1 cup Sugar...", style: TypeTokens.body),
            
            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 16),
            
            // "Shared with" Panel
            StreamBuilder<List<ShareGrant>>(
              stream: shareRepo.getGrantsForRecipe(recipeId),
              builder: (context, snapshot) {
                 final grants = snapshot.data ?? [];
                 return Column(
                   children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Shared with", style: TypeTokens.heading),
                        if (grants.isNotEmpty)
                          TextButton(onPressed: () => _showShareSheet(context), child: const Text("Add"))
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (grants.isEmpty)
                      const Text("Private to you.", style: TypeTokens.helper)
                    else
                      ...grants.map((grant) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: ColorTokens.surfaceSecondary,
                          child: Icon(grant.targetType.index == 1 ? Icons.group : Icons.person, size: 16),
                        ),
                        title: Text(grant.targetId), 
                        subtitle: Text(grant.role.toString().split('.').last),
                        trailing: TextButton(
                          onPressed: () {
                             shareRepo.revokeAccess(grant.id);
                             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Access removed.")));
                          },
                          child: const Text("Remove", style: TextStyle(color: ColorTokens.feedbackError)),
                        ),
                      )),
                   ],
                 );
              }
            ),
              
            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 16),
            const Text("Notes", style: TypeTokens.heading),
            const SizedBox(height: 8),
            // Stub notes with Feedback
            const NoteCard(
              noteId: 'note1', 
              authorId: 'user2', 
              text: 'Using brown sugar makes it chewier!', 
              authorName: 'Alex'
            ),
            const NoteCard(
              noteId: 'note2', 
              authorId: 'user3', 
              text: 'Cook for 2 mins less if using a dark pan.', 
              authorName: 'Sam'
            ),
          ],
        ),
      ),
    );
  }

  void _showShareSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ShareSheet(recipeId: recipeId),
    );
  }
}
