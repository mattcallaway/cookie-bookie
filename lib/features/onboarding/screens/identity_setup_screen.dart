import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/shared/widgets/primary_button.dart';
import 'package:cookie_bookie/shared/widgets/secondary_button.dart';
import 'package:cookie_bookie/shared/widgets/secondary_button.dart';
import 'package:cookie_bookie/app/app_wrapper.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'dart:async';

class IdentitySetupScreen extends StatefulWidget {
  const IdentitySetupScreen({super.key});

  @override
  State<IdentitySetupScreen> createState() => _IdentitySetupScreenState();
}

class _IdentitySetupScreenState extends State<IdentitySetupScreen> {
  final _usernameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
  String? _usernameError;
  Timer? _debounce;
  bool _isCheckingUsername = false;

  // Re-added missing state variables
  String? _selectedPronoun;
  final List<String> _options = [
    "She / Her", "He / Him", "They / Them", "Any pronouns", "No pronouns", "Prefer not to say"
  ];
  bool _isLoading = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _usernameController.dispose();
    super.dispose();
  }

  void _onUsernameChanged(String val) {
     if (_debounce?.isActive ?? false) _debounce!.cancel();
     setState(() { 
       _usernameError = null; 
       if (val.length >= 3) _isCheckingUsername = true;
     });
     
     if (val.length < 3) return;

     _debounce = Timer(const Duration(milliseconds: 500), () async {
        final available = await context.read<UserState>().checkUsernameAvailability(val);
        if (mounted) {
          setState(() {
            _isCheckingUsername = false;
             if (!available) {
               _usernameError = "Username is taken";
             }
          });
        }
     });
  }

  Future<void> _finish() async {
    if (_usernameController.text.length < 3) {
       setState(() => _usernameError = "Username too short");
       return;
    }
    if (_usernameError != null) return;
    
    setState(() => _isLoading = true);
    
    try {
      // 1. Update Identity & Complete Onboarding
      await context.read<UserState>().completeOnboarding(
         username: _usernameController.text.trim().toLowerCase(),
      );
      
      // Also save pronouns if selected
      if (_selectedPronoun != null) {
         await context.read<UserState>().setIdentity(pronouns: _selectedPronoun);
      }
      
      if (!mounted) return;
      
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const AppWrapper()),
        (route) => false,
      ); 
      
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving: $e"))
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
               const Text(
                "Let's get cooking.",
                style: TypeTokens.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              
              // Username Field
              const Text("Pick a Username", style: TypeTokens.label),
              const SizedBox(height: 8),
              TextField(
                controller: _usernameController,
                onChanged: _onUsernameChanged,
                decoration: InputDecoration(
                   hintText: "cookie_monster",
                   errorText: _usernameError,
                   suffixIcon: _isCheckingUsername 
                      ? const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(strokeWidth: 2)) 
                      : (_usernameError == null && _usernameController.text.length >= 3 
                          ? const Icon(Icons.check, color: ColorTokens.feedbackAffirmation) 
                          : null),
                   filled: true,
                   fillColor: ColorTokens.surfaceSecondary,
                   border: OutlineInputBorder(
                     borderRadius: BorderRadius.circular(12),
                     borderSide: BorderSide.none
                   )
                ),
              ),
              
              const SizedBox(height: 32),
              const Text("Pronouns (Optional)", style: TypeTokens.label),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _options.map((p) => ChoiceChip(
                  label: Text(p),
                  selected: _selectedPronoun == p,
                  onSelected: (selected) {
                     setState(() => _selectedPronoun = selected ? p : null);
                  },
                  selectedColor: ColorTokens.brandPrimary,
                  backgroundColor: ColorTokens.surfaceSecondary,
                  labelStyle: TextStyle(
                    color: _selectedPronoun == p ? Colors.white : ColorTokens.inkPrimary
                  ),
                )).toList(),
              ),

              const SizedBox(height: 48),
              PrimaryButton(
                label: _isLoading ? "Setting up..." : "Let's Go",
                onPressed: _isLoading || _usernameError != null || _usernameController.text.length < 3 ? null : _finish,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
