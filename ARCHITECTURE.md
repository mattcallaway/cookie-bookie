# Architecture & Design Doc

## Overview
Cookie Bookie is built using a **Feature-First** architecture with **Provider** for dependency injection and state management. The app relies on **Firebase** for backend services but maintains abstraction layers (Repositories) to keep business logic testable and decoupled from direct SDK calls where possible.

## Directory Structure
The codebase is organized by **domain feature** rather than by layer. This ensures that all code related to a specific feature (e.g., "Recipes")—including its models, screens, controllers, and widgets—is co-located.

-   **`features/`**: The core of the application.
    -   `recipes/`: Editing, viewing, listing recipes.
    -   `groups/`: Group management and invitations.
    -   `auth/`: Authentication flow.
    -   `me/`: Profile, settings, export.
-   **`shared/`**: Code reused across multiple features.
    -   `state/`: Global application state (e.g., `UserState`).
    -   `widgets/`: Design system components (Buttons, Avatars).
-   **`theme/`**: The "Source of Truth" for design.
    -   `color_tokens.dart`: Semantic color definitions.
    -   `type_tokens.dart`: Semantic typography.

## State Management Principles
1.  **Repositories**: Handle data fetching and persistence. They extend `ChangeNotifier` to allow simple streaming of updates to the UI, or return Futures/Streams directly.
    *   *Example:* `RecipeRepository` listens to Firestore and exposes a Stream of recipes.
2.  **Controllers**: Handle complex UI logic within a screen (e.g., Form state, complex interactions).
    *   *Example:* `RecipeDraftController` manages the in-memory state of a recipe being edited, handling autosave timers and undo history.
3.  **Global State**: stored in `shared/state` and provided via `MultiProvider` at the root.
    *   *Example:* `UserState` holds the current authentication session and profile data.

## Data Model (Firestore Schema)

### Users (`/users/{uid}`)
*   `uid`: Auth ID.
*   `avatarConfig`: Map of avatar customization.
*   `pronouns`: String.
*   `onboardingCompleted`: Boolean.

### Recipes (`/recipes/{id}`)
*   `ownerId`: UID of creator.
*   `title`, `description`, `yield`, `time`: Metadata.
*   `ingredients`: List of Map (name, amount, unit).
*   `steps`: List of Map (text, metadata).
*   `isPublic`: FALSE (There are no public recipes in MVP).

### Groups (`/groups/{id}`)
*   `name`, `description`.
*   `memberIds`: Array of UIDs for permission checks.
*   `members`: Array of UserStubs for display.

### Shares (`/shares/{id}`)
*   `recipeId`: Target recipe.
*   `targetId`: User or Group ID.
*   `role`: `viewer` | `contributor` | `editor`.

### Feedback (`/feedback/{id}`)
*   `targetId`: Recipe or Note ID.
*   `type`: `helpful`, `pinned`, etc.
*   `actorUserId`: Who gave feedback.

### Cred Ledger (`/cred_ledger/{id}`)
*   Immutable log of points awarded.

## Security & Privacy
*   **Ownership**: Enforced by Firestore Security Rules. Users can only edit documents where `ownerId == request.auth.uid`.
*   **Access**: Enforced by checking `shares` collection or group membership.
*   **Export**: The `ExportService` performs a direct query of all user-owned collections and serializes them to JSON, respecting the user's right to portability.

## Offline Strategy
*   **Firestore Persistence**: Enabled by default, caching reads and queuing writes.
*   **Drafts**: The `RecipeDraftController` (future state) will persist drafts to local storage to prevent data loss if the app is killed before autosave syncs to Firestore.
