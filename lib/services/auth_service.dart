import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'dart:async';

enum AppUserRole { customer, rider }

// UI-level role used by auth screen flow
enum UserRole { customer, rider }

class AuthScreenArgs {
  const AuthScreenArgs({required this.role});
  final UserRole role;
}

class AuthService {
  AuthService._();

  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const Duration _networkTimeout = Duration(seconds: 15);

  static User? get currentUser => _auth.currentUser;

  static Future<void> signOut() async {
    try {
      print('AuthService: Starting sign out...');
      await _auth.signOut();
      print('AuthService: Sign out completed successfully');
    } catch (e) {
      print('AuthService: Error during sign out: $e');
      rethrow;
    }
  }

  static Future<String?> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    required AppUserRole role,
  }) async {
    try {
      final UserCredential cred = await _auth
          .createUserWithEmailAndPassword(email: email, password: password)
          .timeout(_networkTimeout);
      await cred.user?.updateDisplayName(name);

      final String uid = cred.user!.uid;
      try {
        await _db
            .collection('users')
            .doc(uid)
            .set(<String, dynamic>{
              'uid': uid,
              'name': name,
              'email': email,
              'role': role.name,
              'createdAt': FieldValue.serverTimestamp(),
            })
            .timeout(_networkTimeout);
      } on FirebaseException catch (e) {
        try {
          await cred.user?.delete();
        } catch (_) {}
        final String code = e.code;
        if (code == 'permission-denied') {
          return 'Permission denied creating user profile. Update Firestore rules to allow authenticated users to write their own document (users/{uid}).';
        }
        if (code == 'unavailable') {
          return 'Firestore service unavailable. Please try again.';
        }
        return 'Failed to save profile: ${e.message ?? code}';
      } catch (e) {
        try {
          await cred.user?.delete();
        } catch (_) {}
        return 'Failed to save profile: $e';
      }
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e);
    } on TimeoutException {
      return 'Network timeout. Please try again.';
    } catch (e) {
      return 'Unexpected error: $e';
    }
  }

  static Future<(String? error, AppUserRole? role)> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential cred = await _auth
          .signInWithEmailAndPassword(email: email, password: password)
          .timeout(_networkTimeout);
      final String uid = cred.user!.uid;
      final DocumentSnapshot<Map<String, dynamic>> doc = await _db
          .collection('users')
          .doc(uid)
          .get()
          .timeout(_networkTimeout);
      final String roleStr =
          (doc.data() ?? <String, dynamic>{})['role'] ?? 'customer';
      final AppUserRole role = roleStr == 'rider'
          ? AppUserRole.rider
          : AppUserRole.customer;
      return (null, role);
    } on FirebaseAuthException catch (e) {
      return (_mapAuthError(e), null);
    } on TimeoutException {
      return ('Network timeout. Please try again.', null);
    } catch (e) {
      return ('Unexpected error: $e', null);
    }
  }

  static String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'too-many-requests':
        return 'Too many requests. Try again later.';
      default:
        return 'Authentication error: ${e.message}';
    }
  }
}

// Combined AuthScreen UI moved here to keep auth in one place
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.args});
  final AuthScreenArgs args;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_isSubmitting) return;
    final bool isSignup = _tabController.index == 1;
    final String roleLabel = widget.args.role == UserRole.customer
        ? 'Customer'
        : 'Rider';
    if (isSignup) {
      _handleSignup(roleLabel);
    } else {
      _handleLogin();
    }
  }

  Future<void> _handleSignup(String roleLabel) async {
    final String name = _nameController.text.trim();
    final String email = _emailController.text.trim();
    final String password = _passwordController.text.trim();
    setState(() => _isSubmitting = true);
    final AppUserRole role = widget.args.role == UserRole.rider
        ? AppUserRole.rider
        : AppUserRole.customer;
    final String? error = await AuthService.signUpWithEmail(
      name: name,
      email: email,
      password: password,
      role: role,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    // After signup, sign the user out and switch to Login tab
    await FirebaseAuth.instance.signOut();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Account created for $roleLabel. Please log in.')),
    );
    if (!mounted) return;
    setState(() {
      _tabController.index = 0; // Switch to Login tab
      _passwordController.clear();
    });
  }

  Future<void> _handleLogin() async {
    final String email = _emailController.text.trim();
    final String password = _passwordController.text.trim();
    setState(() => _isSubmitting = true);
    final (String? error, AppUserRole? actualRole) =
        await AuthService.signInWithEmail(email: email, password: password);
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    // Enforce role: prevent logging in as a different role
    final bool wantsRider = widget.args.role == UserRole.rider;
    final AppUserRole expectedRole = wantsRider
        ? AppUserRole.rider
        : AppUserRole.customer;
    if (actualRole != null && actualRole != expectedRole) {
      await FirebaseAuth.instance.signOut();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Role mismatch. Please log in with the correct role.'),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Logged in successfully')));
    if (widget.args.role == UserRole.rider) {
      Navigator.of(context).pushReplacementNamed('/rider');
    } else {
      Navigator.of(context).pushReplacementNamed('/customer');
    }
  }

  @override
  Widget build(BuildContext context) {
    final String title = widget.args.role == UserRole.customer
        ? 'Customer'
        : 'Rider';
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[Color(0xFFFF4B3E), Color(0xFFFFC529)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.ramen_dining,
                                color: Colors.orange,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  const Text(
                                    'FarooqFood',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Welcome $title',
                                    style: const TextStyle(
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Chip(
                              label: Text(title),
                              avatar: Icon(
                                widget.args.role == UserRole.customer
                                    ? Icons.person_outline
                                    : Icons.delivery_dining,
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: TabBar(
                            controller: _tabController,
                            labelColor: Colors.white,
                            unselectedLabelColor: Colors.black87,
                            indicator: BoxDecoration(
                              color: const Color(0xFFFF4B3E),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            tabs: const <Tab>[
                              Tab(text: 'Login'),
                              Tab(text: 'Sign Up'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Form(
                          key: _formKey,
                          child: SizedBox(
                            height: 360,
                            child: TabBarView(
                              controller: _tabController,
                              children: <Widget>[
                                _buildLoginForm(),
                                _buildSignupForm(),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Divider(color: Colors.grey.shade300),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: Text('or continue with'),
                            ),
                            Expanded(
                              child: Divider(color: Colors.grey.shade300),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const <Widget>[
                            _SocialButton(
                              icon: Icons.g_mobiledata,
                              label: 'Google',
                            ),
                            SizedBox(width: 12),
                            _SocialButton(
                              icon: Icons.facebook,
                              label: 'Facebook',
                            ),
                            SizedBox(width: 12),
                            _SocialButton(icon: Icons.apple, label: 'Apple'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'By continuing you agree to our Terms and Privacy Policy',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black54, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return SingleChildScrollView(
      child: Column(
        children: <Widget>[
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: (String? v) =>
                (v == null || v.isEmpty) ? 'Enter email' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword ? Icons.visibility : Icons.visibility_off,
                ),
              ),
            ),
            validator: (String? v) =>
                (v == null || v.length < 6) ? 'Min 6 chars' : null,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              child: _isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Login'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignupForm() {
    return SingleChildScrollView(
      child: Column(
        children: <Widget>[
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (String? v) =>
                (v == null || v.isEmpty) ? 'Enter name' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: (String? v) =>
                (v == null || v.isEmpty) ? 'Enter email' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword ? Icons.visibility : Icons.visibility_off,
                ),
              ),
            ),
            validator: (String? v) =>
                (v == null || v.length < 6) ? 'Min 6 chars' : null,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              child: _isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Sign Up'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: () {},
        icon: Icon(icon),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.black87,
          padding: const EdgeInsets.symmetric(vertical: 12),
          side: BorderSide(color: Colors.grey.shade300),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: Colors.white,
        ),
      ),
    );
  }
}
