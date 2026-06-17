import 'package:flutter/material.dart';
import '../theme.dart';
import '../providers/auth_provider.dart';
import 'package:provider/provider.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLoginTab = true; // Flips between Login and Signup modes

  // Text control pipelines
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _executeAuthAction() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final String email = _emailController.text.trim();
    final String password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) return;

    bool success = false;
    if (_isLoginTab) {
      success = await authProvider.login(email: email, password: password);
    } else {
      final String username = _usernameController.text.trim();
      if (username.isEmpty) return;
      
      success = await authProvider.signUp(
        username: username,
        email: email,
        password: password,
      );
    }

    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: BrutalistTheme.accentRed,
          content: Text('AUTHENTICATION DENIED // VALIDATE CAPTURED INPUT PARAMETERS', 
            style: TextStyle(fontFamily: 'Monospace', color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      );
    }
    // Note: On success, RootSessionRouter rebuilds automatically—no manual routing pushes needed!
  }

  void _executeGoogleOneTap() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    // Trigger the dynamic unified flow method
    final bool success = await authProvider.triggerGoogleAuthenticationFlow();

    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: BrutalistTheme.accentRed,
          content: Text('GOOGLE HANDSHAKE DENIED // IDENTIFICATION ATTEMPT REJECTED BY NODE', 
            style: TextStyle(fontFamily: 'Monospace', color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BrutalistTheme.darkBg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Absolute Brand Logo Header Configuration Frame
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: BrutalistTheme.textPrimary, width: 1.5),
                      color: BrutalistTheme.cardBg,
                    ),
                    child: const Text(
                      '┻━┻',
                      style: TextStyle(fontFamily: 'Monospace', fontSize: 14, fontWeight: FontWeight.bold, color: BrutalistTheme.accentRed),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'FLOPIN',
                    style: TextStyle(fontFamily: 'Serif', color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'CENTRAL CORE AUTHENTICATION CONSOLE // VERIFY IDENTITY',
                style: TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.textSecondary, fontSize: 10, letterSpacing: 0.5),
              ),
              const SizedBox(height: 36),

              // Unified Brutalist Segmented Tab Selector Bar Matrix
              Row(
                children: [
                  Expanded(
                    child: _buildTabButton(label: '01 // SIGN_IN', isActive: _isLoginTab, onTap: () => setState(() => _isLoginTab = true)),
                  ),
                  Expanded(
                    child: _buildTabButton(label: '02 // REGISTER', isActive: !_isLoginTab, onTap: () => setState(() => _isLoginTab = false)),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Dynamic Credential Entry Form System View Block
              if (!_isLoginTab) ...[
                _buildInputLabel('OPERATOR USERNAME'),
                TextField(
                  controller: _usernameController,
                  style: const TextStyle(fontFamily: 'Monospace', color: Colors.white, fontSize: 14),
                  decoration: _buildInputDecoration('e.g., prod_wrecker'),
                ),
                const SizedBox(height: 16),
              ],

              _buildInputLabel('EMAIL ADDRESS'),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(fontFamily: 'Monospace', color: Colors.white, fontSize: 14),
                decoration: _buildInputDecoration('operator@company.com'),
              ),
              const SizedBox(height: 16),

              _buildInputLabel('SECURE PASSWORD'),
              TextField(
                controller: _passwordController,
                obscureText: true,
                style: const TextStyle(fontFamily: 'Monospace', color: Colors.white, fontSize: 14),
                decoration: _buildInputDecoration('••••••••••••'),
              ),
              const SizedBox(height: 28),

              // Execution Action Command Button
              GestureDetector(
                onTap: _executeAuthAction,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 15.0),
                  decoration: BoxDecoration(
                    color: _isLoginTab ? Colors.white : BrutalistTheme.accentRed,
                    border: Border.all(color: Colors.black, width: 1.0),
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                  child: Center(
                    child: Text(
                      _isLoginTab ? 'INITIALIZE TERMINAL SESSION' : 'BUILD NEW OPERATOR CONSOLE',
                      style: TextStyle(
                        fontFamily: 'Monospace',
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: _isLoginTab ? Colors.black : Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Structural Grid Layout Divider Block
              Row(
                children: [
                  Expanded(child: Container(height: 1.0, color: BrutalistTheme.borderColor)),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.0),
                    child: Text('OR INTERCEPT PROVIDER', style: TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.textSecondary, fontSize: 9)),
                  ),
                  Expanded(child: Container(height: 1.0, color: BrutalistTheme.borderColor)),
                ],
              ),
              const SizedBox(height: 20),

              // Google One Tap / Sign In Identity Bridge Shortcut Button
              GestureDetector(
                onTap: _executeGoogleOneTap,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14.0),
                  decoration: BoxDecoration(
                    color: BrutalistTheme.cardBg,
                    border: Border.all(color: BrutalistTheme.borderColor, width: 1.0),
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Integrated retro-themed visual logo box variant
                      Container(
                        width: 16,
                        height: 16,
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: const Center(
                          child: Text('G', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _isLoginTab ? 'GOOGLE ONE TAP SIGN IN' : 'SIGN UP VIA GOOGLE IDENTITY',
                        style: const TextStyle(fontFamily: 'Monospace', color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabButton({required String label, required bool isActive, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        decoration: BoxDecoration(
          color: isActive ? BrutalistTheme.cardBg : Colors.transparent,
          border: Border(
            bottom: BorderSide(
              color: isActive ? BrutalistTheme.accentRed : BrutalistTheme.borderColor, 
              width: isActive ? 2.5 : 1.0
            ),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Monospace',
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isActive ? Colors.white : BrutalistTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputLabel(String labelText) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        labelText,
        style: const TextStyle(
          fontFamily: 'Monospace', 
          color: Colors.white70, 
          fontWeight: FontWeight.bold, 
          fontSize: 11,
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.textSecondary, fontSize: 13),
      filled: true,
      fillColor: BrutalistTheme.cardBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 14.0),
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: BrutalistTheme.borderColor, width: 1.0),
        borderRadius: BorderRadius.zero,
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white, width: 1.5),
        borderRadius: BorderRadius.zero,
      ),
    );
  }
}