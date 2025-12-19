# Cookie Bookie 🍪

> **"Game Night at Home."**
> A dedicated, distraction-free space for your recipes, your cooking groups, and your kitchen triumphs.

Cookie Bookie is a Flutter application designed to bring the warmth, trust, and fun of a board game night to recipe management. It is built on a philosophy of **calm technology**, privacy-first design, and additive collaboration.

---

## 🌟 Core Philosophy

-   **Users Own Their Data:** Your recipes are yours. Export them anytime in open formats (JSON).
-   **Calm by Default:** No push notifications, no "engagement loops", no urgency.
-   **Safe Sharing:** Sharing is explicit, revocable, and granular.
-   **Additive Collaboration:** People you trust can add notes and photos to your recipes, but only *you* can change the recipe itself.
-   **Kitchen Cred:** A gentle, private implementation of gamification to celebrate your cooking milestones without competitive pressure.

---

## ✨ Features

### 👩‍🍳 Recipe Assembly
-   **Tactile Editor:** Drag-and-drop ingredients and steps.
-   **Drafts & Publishing:** Start a draft, save it for later, and publish when ready to cook.
-   **Smart Inputs:** 
    -   **Wet Heat:** "Low / Medium / High" options for boiling and simmering.
    -   **Auto-Outputs:** Steps intelligently track what they produce (e.g., "Chopped Onions").
-   **Cook Mode:** Distraction-free view for when your hands are covered in flour.
-   **Draft Autosave:** Never lose your work, even if you go offline.

### 🏠 Groups & Sharing
-   **Private Groups:** Create "Cookie Clubs" or family groups.
-   **Granular Permissions:** Share as "Viewer" or "Contributor".
-   **Revocable Access:** You control who sees your recipes. Revocation is instant.

### 🏆 Kitchen Cred & Feedback
-   **Structured Reviews:** Rate recipes on specific criteria like "Technique" or "Taste".
-   **Helpful Notes:** Leave tips on shared recipes.
-   **Milestones:** Unlock gentle achievements like "First Bake" or "Recipe Sharer".
-   **Rewards:** Earn cosmetic rewards (aprons, badges) for your avatar.
-   **Privacy:** Points and milestones are for you, not for a leaderboard.

### 🛡️ Data & Privacy
-   **Export:** Full JSON export of your profile, recipes, and contributions available at any time.
-   **Offline First:** Works without an internet connection (synced when back online).

---

## 🛠️ Technology Stack

-   **Framework:** Flutter (Dart)
-   **Backend:** Firebase (Auth, Firestore, Storage)
-   **State Management:** `Provider` + Repository Pattern
-   **Design System:** Custom token-based design system (no external UI libraries like Material 3 or Cupertino defaults used directly for layout/typography, ensuring a unique brand feel).

### Key Dependencies
-   `firebase_core`, `firebase_auth`, `cloud_firestore`: Backend Services.
-   `provider`: State Injection.
-   `uuid`: Identity generation.
-   `path_provider`, `share_plus`: Data export.

---

## 🚀 Getting Started

### Prerequisites
-   Flutter SDK (Latest Stable)
-   Firebase CLI (`npm install -g firebase-tools`)
-   FlutterFire CLI (`dart pub global activate flutterfire_cli`)

### Setup

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/yourusername/cookie-bookie.git
    cd cookie-bookie
    ```

2.  **Install Dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Firebase Configuration:**
    The project uses Firebase. You must configure your own Firebase project:
    ```bash
    flutterfire configure
    ```
    This will generate `lib/firebase_options.dart`.

4.  **Run the App:**
    ```bash
    flutter run
    ```

---

## 📂 Project Structure

We follow a **Feature-First** architecture:

```
lib/
├── app/                  # App Shell, Routing, Global Wrappers
├── features/             # Feature modules
│   ├── auth/             # Login, Signup
│   ├── recipes/          # Recipe management, Editor
│   ├── groups/           # Group management
│   ├── me/               # Profile, Export, Rewards
│   └── ...
├── shared/               # Shared widgets and state
│   ├── state/            # Global UserState
│   └── widgets/          # Buttons, Avatars, etc.
├── theme/                # Design System Tokens (Color, Type)
└── main.dart             # Entry point
```

---

## 🔒 Security Rules

Firestore security rules enforce strict ownership:
-   **Recipes:** Only the `ownerId` can update/delete.
-   **Sharing:** Read access requires either ownership OR a valid `ShareGrant`.
-   **Ledger:** Kitchen Cred entries are append-only.

See `firestore.rules` for the full definition.

---

## 🤝 Contributing

We welcome contributions that align with our **Calm Tech** philosophy.
1.  Fork the repo.
2.  Create a feature branch.
3.  Ensure no new "urgency" patterns (red dots, push notifs) are introduced.
4.  Submit a PR.

---

_Baked with ❤️ by the Cookie Bookie Team._
