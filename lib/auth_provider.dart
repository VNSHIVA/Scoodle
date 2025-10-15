
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ScoodleUser {
  final String uid;
  final String email;
  final String? username;
  final int puzzlesSolved;
  final Map<String, double> cognitiveProfile;
  final String mindRank;

  ScoodleUser({
    required this.uid,
    required this.email,
    this.username,
    this.puzzlesSolved = 0,
    this.cognitiveProfile = const {
      'pattern': 0.0,
      'speed': 0.0,
      'reasoning': 0.0,
      'attention': 0.0,
    },
    this.mindRank = 'Beginner',
  });

  factory ScoodleUser.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return ScoodleUser(
      uid: doc.id,
      email: data['email'] ?? '',
      username: data['username'],
      puzzlesSolved: data['puzzles_solved'] ?? 0,
      cognitiveProfile: Map<String, double>.from(data['cognitive_profile'] ?? {}),
      mindRank: data['mind_rank'] ?? 'Beginner',
    );
  }
}

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _user;
  ScoodleUser? _scoodleUser;

  User? get user => _user;
  ScoodleUser? get scoodleUser => _scoodleUser;

  AuthProvider() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? user) async {
    _user = user;
    if (user != null) {
      _scoodleUser = await _getOrCreateUserDocument(user);
    } else {
      _scoodleUser = null;
    }
    notifyListeners();
  }

  Future<ScoodleUser> _getOrCreateUserDocument(User user) async {
    final docRef = _firestore.collection('users').doc(user.uid);
    final doc = await docRef.get();

    if (doc.exists) {
      return ScoodleUser.fromFirestore(doc);
    } else {
      final newUser = ScoodleUser(
        uid: user.uid,
        email: user.email!,
        username: user.displayName,
      );
      await docRef.set({
        'email': newUser.email,
        'username': newUser.username,
        'puzzles_solved': newUser.puzzlesSolved,
        'cognitive_profile': newUser.cognitiveProfile,
        'mind_rank': newUser.mindRank,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return newUser;
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return;
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await _auth.signInWithCredential(credential);
    } catch (e) {
      print(e);
    }
  }

  Future<String?> signInWithEmail(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<String?> registerWithEmail(String email, String password, String username) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      await userCredential.user?.updateDisplayName(username);
      // The _onAuthStateChanged listener will handle creating the user document
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
