import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/feedback/repositories/feedback_repository.dart';
import 'package:cookie_bookie/features/feedback/models/feedback_models.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';

class NoteCard extends StatelessWidget {
  final String noteId;
  final String authorId;
  final String text;
  final String authorName;

  const NoteCard({
    super.key, 
    required this.noteId, 
    required this.authorId, 
    required this.text,
    required this.authorName
  });

  @override
  Widget build(BuildContext context) {
    final feedbackRepo = context.read<FeedbackRepository>();
    final userState = context.watch<UserState>();
    final userId = userState.currentUser?.uid;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: ColorTokens.surfaceElevated,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 10, 
                  backgroundColor: ColorTokens.surfaceSecondary,
                  child: Text(authorName.isNotEmpty ? authorName[0] : '?', style: const TextStyle(fontSize: 10)),
                ),
                const SizedBox(width: 8),
                Text(authorName, style: TypeTokens.label),
                const Spacer(),
                // Feedback Stream
                StreamBuilder<List<FeedbackEvent>>(
                  stream: feedbackRepo.getFeedbackForTarget(noteId),
                  builder: (context, snapshot) {
                     final events = snapshot.data ?? [];
                     final isHelpful = userId != null && feedbackRepo.isHelpful(events, userId);
                     final count = feedbackRepo.getHelpfulCount(events);
                     
                     return InkWell(
                      onTap: userId == null ? null : () => feedbackRepo.toggleHelpful(
                        targetType: FeedbackTargetType.note, 
                        targetId: noteId, 
                        actorUserId: userId, 
                        targetAuthorId: authorId
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Row(
                          children: [
                             Icon(
                               isHelpful ? Icons.thumb_up : Icons.thumb_up_outlined,
                               size: 16,
                               color: isHelpful ? ColorTokens.accentWarm : ColorTokens.inkMuted,
                             ),
                             if (count > 0) ...[
                                const SizedBox(width: 4),
                                Text("$count", style: TypeTokens.helper),
                             ]
                          ],
                        ),
                      ),
                    );
                  }
                )
              ],
            ),
            const SizedBox(height: 8),
            Text(text, style: TypeTokens.body),
          ],
        ),
      ),
    );
  }
}
