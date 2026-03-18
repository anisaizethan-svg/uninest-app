import 'package:flutter/material.dart';

import '../../app.dart';
import '../../widgets/custom_button.dart';
import '../chats/chat_screen.dart';
import 'edit_roommate_post_screen.dart';

class RoommateDetailsScreen extends StatelessWidget {
  const RoommateDetailsScreen({super.key, required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context) {
    final scope = UniNestScope.of(context);
    final post = scope.roommateProvider.posts.firstWhere(
      (item) => item.id == postId,
    );
    final isFavorite = scope.favoritesProvider.isRoommateFavorite(post.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Roommate profile'),
        actions: [
          IconButton(
            onPressed: () => scope.favoritesProvider.toggleRoommate(post.id),
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.redAccent : null,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 34,
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.secondary.withValues(alpha: 0.25),
                        child: Text(
                          post.name.isEmpty ? '?' : post.name[0],
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              post.name,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(post.university),
                            const SizedBox(height: 6),
                            Text(
                              '${post.budget} KZT budget',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _ChipData(
                    icon: Icons.place_outlined,
                    text: post.preferredArea,
                  ),
                  _ChipData(
                    icon: Icons.people_outline,
                    text: post.genderPreference,
                  ),
                  if (post.isVerified)
                    const _ChipData(
                      icon: Icons.verified_rounded,
                      text: 'Verified user',
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text('Habits', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 10),
              Text(post.habits),
              const SizedBox(height: 24),
              Text('Bio', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 10),
              Text(post.bio),
              const SizedBox(height: 28),
              if (!post.isUserCreated) ...[
                CustomButton(
                  label: 'Start chat',
                  icon: Icons.chat_bubble_outline_rounded,
                  onPressed: () {
                    final conversation = scope.chatProvider
                        .openOrCreateConversation(
                          targetId: post.id,
                          type: 'roommate',
                          participantName: post.name,
                          subtitle: post.university,
                          introMessage:
                              'Hi! I saw your roommate profile and wanted to connect about housing options.',
                        );
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            ChatScreen(conversationId: conversation.id),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],
              if (post.isUserCreated) ...[
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        label: 'Edit post',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  EditRoommatePostScreen(postId: post.id),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomButton(
                        label: 'Delete',
                        isPrimary: false,
                        onPressed: () async {
                          try {
                            await scope.roommateProvider.deletePost(post.id);
                            scope.favoritesProvider.removeRoommate(post.id);
                            if (!context.mounted) return;
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Roommate post deleted from Firestore',
                                ),
                              ),
                            );
                          } catch (_) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Failed to delete roommate post'),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ChipData extends StatelessWidget {
  const _ChipData({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 16), const SizedBox(width: 8), Text(text)],
      ),
    );
  }
}
