class CookingConstants {
  static const List<String> dryHeatMethods = [
    "Roast", "Bake", "Broil", "Grill", "Sear", "Sauté", "Pan-fry", 
    "Deep-fry", "Stir-fry", "Toast", "Smoke", "Air-fry", 
    "Convection bake", "Convection roast", "Reverse sear", 
    "Char / Blacken", "Warm / Hold heat", "Low & slow", 
    "Reduce (dry)"
  ];

  static const List<String> wetHeatMethods = [
    "Boil", "Simmer", "Poach", "Parboil", "Blanch", "Steam", 
    "Braise", "Stew", "Sous vide", "Pressure cook", "Slow cook", 
    "Scald", "Infuse", "Water bath", "Melt", "Hot soak"
  ];

  static const List<String> timeConditions = [
    // Color
    "Until golden", "Until lightly golden", "Until deeply browned", 
    "Until caramelized", "Until blistered", "Until charred", "Until toasted",
    
    // Texture
    "Until tender", "Until fork-tender", "Until knife-tender", "Until soft",
    "Until crisp", "Until crispy", "Until crunchy", "Until al dente",
    "Until just set", "Until thickened", "Until reduced by half",
    "Until jammy", "Until glossy", "Until emulsified", "Until melted",
    
    // Sensory
    "Until fragrant", "Until aromatic", "Until it smells nutty",
    "Until spices bloom",
    
    // Temp/Safety
    "Until 165°F (Safe)", "Until simmering", "Until boiling", "Until steaming",
    
    // Baking
    "Until doubled in size", "Until puffed", "Until springs back",
    "Until toothpick clean",
    
    // Veg/Other
    "Until translucent", "Until wilted", "Until bright green",
    "Until mushy", "Until liquid absorbed"
  ];
  static const Map<String, List<String>> prepActionCategories = {
    "Cut & Shape": [
      "Butterfly", "Chop", "Core", "Cube", "Debone", "Devein", "Dice", 
      "Grate", "Halve", "Julienne", "Mince", "Peel", "Pit", "Quarter", 
      "Score", "Shred", "Slice", "Trim", "Wedge"
    ],
    "Wash & Dry": [
      "Drain", "Pat dry", "Rehydrate", "Rinse", "Soak", "Spin dry", 
      "Thaw", "Wash"
    ],
    "Mix & Combine": [
      "Beat", "Blend", "Fold", "Mash", "Mix", "Puree", "Stir", "Toss", "Whisk"
    ],
    "Season & Coat": [
      "Bread", "Brine", "Coat", "Dust", "Glaze", "Marinate", "Pepper", 
      "Rub", "Salt", "Season"
    ],
    "Prepare & Arrange": [
      "Arrange on tray", "Bring to room temp", "Chill", "Divide evenly", 
      "Grease pan", "Line pan", "Measure", "Portion", "Preheat", "Rest"
    ],
  };

  static const Map<String, List<String>> prepDetails = {
    "sizes": [
      "1 inch", "1/2 inch", "1/4 inch", "1/8 inch", 
      "Coarse", "Fine", "Medium", "Very fine"
    ],
    "shapes": [
      "Half-moons", "Matchsticks", "Rough", "Rounds", "Uniform"
    ],
    "washEndpoints": [
      "Until drained", "Until dry", "Until pliable", "Until softened", 
      "Until thawed", "Until water runs clear"
    ],
    "mixEndpoints": [
      "Chunky", "Creamy", "Emulsified", "Frothy", "Smooth", 
      "Soft peaks", "Stiff peaks", "Thickened", "Until combined"
    ],
    "coverage": ["Even", "Heavy", "Light"],
  };

  static const Map<String, String> verbToPastTense = {
    // Cut
    "Butterfly": "Butterflied", "Chop": "Chopped", "Core": "Cored", "Cube": "Cubed", 
    "Debone": "Deboned", "Devein": "Deveined", "Dice": "Diced", "Grate": "Grated", 
    "Halve": "Halved", "Julienne": "Julienned", "Mince": "Minced", "Peel": "Peeled", 
    "Pit": "Pitted", "Quarter": "Quartered", "Score": "Scored", "Shred": "Shredded", 
    "Slice": "Sliced", "Trim": "Trimmed", "Wedge": "Wedged",
    // Wash
    "Drain": "Drained", "Pat dry": "Dried", "Rehydrate": "Rehydrated", "Rinse": "Rinsed", 
    "Soak": "Soaked", "Spin dry": "Dried", "Thaw": "Thawed", "Wash": "Washed",
    // Mix
    "Beat": "Beaten", "Blend": "Blended", "Combine": "Combined", "Fold": "Folded", 
    "Mash": "Mashed", "Mix": "Mixed", "Puree": "Pureed", "Stir": "Stirred", 
    "Toss": "Tossed", "Whisk": "Whisked",
    // Season
    "Bread": "Breaded", "Brine": "Brined", "Coat": "Coated", "Dust": "Dusted", 
    "Glaze": "Glazed", "Marinate": "Marinated", "Pepper": "Peppered", "Rub": "Rubbed", 
    "Salt": "Salted", "Season": "Seasoned",
    // Cook
    "Roast": "Roasted", "Bake": "Baked", "Broil": "Broiled", "Grill": "Grilled", 
    "Sear": "Seared", "Sauté": "Sautéed", "Pan-fry": "Pan-fried", "Deep-fry": "Deep-fried", 
    "Stir-fry": "Stir-fried", "Toast": "Toasted", "Smoke": "Smoked", "Air-fry": "Air-fried", 
    "Boil": "Boiled", "Simmer": "Simmered", "Poach": "Poached", "Parboil": "Parboiled", 
    "Blanch": "Blanched", "Steam": "Steamed", "Braise": "Braised", "Stew": "Stewed", 
    "Melt": "Melted",
  };
}
