import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/features/recipes/screens/recipe_assembly_screen.dart';
import 'package:cookie_bookie/features/recipes/controllers/recipe_draft_controller.dart';
import 'package:cookie_bookie/features/recipes/widgets/quick_add_bar.dart';
import 'package:cookie_bookie/features/recipes/models/recipe_draft.dart';

void main() {
  Widget createScreen() {
    return MaterialApp(
      home: ChangeNotifierProvider(
        create: (_) => RecipeDraftController(),
        child: const RecipeAssemblyScreen(),
      ),
    );
  }

  testWidgets('Renders Recipe Assembly Screen with default empty state', (WidgetTester tester) async {
    await tester.pumpWidget(createScreen());

    expect(find.text('Draft'), findsOneWidget); // Default title status
    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('Steps'), findsOneWidget);
    
    // Should have 2 ingredients and 2 steps by default
    expect(find.text('e.g., 2 cups flour'), findsNWidgets(2));
    expect(find.text('Describe this step...'), findsNWidgets(2));
  });

  testWidgets('Can add an ingredient using Quick Add', (WidgetTester tester) async {
    await tester.pumpWidget(createScreen());
    
    // Find the text field inside QuickAddBar
    final quickAddFinder = find.descendant(
      of: find.byType(TextField),
      matching: find.text('Add ingredient (paste list OK)'),
    );
    
    // Wait for finder if needed, though pumpWidget matches immediately usually.
    // Actually the hint text is inside InputDecoration, so find.text might not match directly if it's hint.
    // Use find.widgetWithText or find specific TextField.
    final textField = find.byType(TextField).first; // Ingredient title is first, then quick add is second?
    // Let's be more specific. Title is first TextField. Ingredient card has TextFields.
    // Quick Add is below ingredients.
    
    // Simplest: Enter text into the field that has the hint.
    // We can find the TextField directly by its hint text if input decoration works that way, 
    // or finding the uniquely identified widget.
    
    // Correct finder using descendant
    final quickAddTextField = find.descendant(
      of: find.byType(QuickAddBar),
      matching: find.byType(TextField),
    ).first; // The first one found (Ingredients section)

    await tester.enterText(quickAddTextField, "Sugar");
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    
    expect(find.text('Sugar'), findsOneWidget);

    // Wait for autosave timer to clear
    await tester.pump(const Duration(milliseconds: 2000));
  });

  testWidgets('Can edit title and trigger autosave', (WidgetTester tester) async {
    await tester.pumpWidget(createScreen());
    
    await tester.enterText(find.widgetWithText(TextField, 'Recipe Title'), 'My Cookies');
    await tester.pump();
    
    // Status should change to Saving...
    // Note: This relies on immediate notifyListeners which might be async in some setups, but here it's sync.
    // However, the text field might need a pump.
    await tester.pump(); 
    expect(find.text('Saving...'), findsOneWidget);
    
    // Controller debounce changed to 600ms in update.
    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pumpAndSettle();

    expect(find.text("We've got it."), findsOneWidget);
  });
}
