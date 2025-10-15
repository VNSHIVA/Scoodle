
# Scoodle App Blueprint

## Overview

Scoodle is a Flutter application designed to provide a complete Firebase authentication system. It supports user registration and login using both email/password and Google Sign-In. User data is securely stored in Firestore, and the app features a modern, dark user interface with cyan/teal accent colors. State management is handled using the Provider package.

## Features & Style

*   **Authentication:**
    *   Email/Password Sign-In & Registration
    *   Google Sign-In
*   **Database:**
    *   Firestore to store user profiles
    *   User data includes: `username`, `email`, `puzzles_solved`, `cognitive_profile` (pattern, speed, reasoning, attention), and `mind_rank`
*   **State Management:**
    *   Provider for managing authentication state
*   **UI/UX:**
    *   Dark, modern theme
    *   Cyan/teal accent colors
    *   Separate screens for login and user profile
*   **Core Files:**
    *   `main.dart`: App entry point, Firebase initialization, and routing
    *   `auth_provider.dart`: Handles all authentication logic
    *   `login_screen.dart`: UI for login and registration
    *   `profile_screen.dart`: Displays user profile information

## Current Plan

### Module 1: Authentication & User Management

1.  **Project Setup:**
    *   [x] Update `pubspec.yaml` with dependencies: `firebase_core`, `firebase_auth`, `cloud_firestore`, `google_sign_in`, `provider`.
    *   [x] Configure Android project for Firebase.
    *   [ ] Create a placeholder `firebase_options.dart` file.
    *   [ ] Create `auth_provider.dart` to manage authentication and user data.
    *   [ ] Create `login_screen.dart` for user login and registration.
    *   [ ] Create `profile_screen.dart` to display user data.
    *   [ ] Update `main.dart` to initialize Firebase, set up Provider, and define routes.
    *   [ ] Configure `.idx/mcp.json` for Firebase MCP server.

