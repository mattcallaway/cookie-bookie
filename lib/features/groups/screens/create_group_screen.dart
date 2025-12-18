import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/groups/repositories/group_repository.dart';
import 'package:cookie_bookie/shared/widgets/primary_button.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();

  void _create() {
    if (_nameController.text.trim().isEmpty) return;
    
    final userState = context.read<UserState>();
    if (userState.currentUser == null) return;

    context.read<GroupRepository>().createGroup(
      _nameController.text.trim(),
      _descController.text.trim(),
      userState.currentUser!.uid,
      userState.displayName ?? 'Chef',
    );
    Navigator.pop(context); // Go back to list, ideally go to detail
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorTokens.surfacePrimary,
      appBar: AppBar(title: const Text("Create a Group"), elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
             const Text("Name your group", style: TypeTokens.label),
             const SizedBox(height: 8),
             TextField(
               controller: _nameController,
               decoration: const InputDecoration(
                 hintText: "e.g. Sunday Brunch Crew",
                 filled: true,
                 fillColor: ColorTokens.surfaceElevated,
                 border: OutlineInputBorder(borderSide: BorderSide.none),
               ),
             ),
             
             const SizedBox(height: 24),
             const Text("Description (Optional)", style: TypeTokens.label),
             const SizedBox(height: 8),
             TextField(
               controller: _descController,
               decoration: const InputDecoration(
                 hintText: "What's this group about?",
                 filled: true,
                 fillColor: ColorTokens.surfaceElevated,
                 border: OutlineInputBorder(borderSide: BorderSide.none),
               ),
               maxLines: 3,
             ),
             
             const SizedBox(height: 16),
             const Text("You can change this later.", style: TypeTokens.helper),
             
             const Spacer(),
             PrimaryButton(
               label: "Create Check-in",
               onPressed: _create,
             )
          ],
        ),
      ),
    );
  }
}
