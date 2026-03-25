import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/widgets.dart';
import '../../shared/widgets/app_scaffold.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _loading = false;
  bool _showPassword = false;
  String _error = '';
  bool _emailError = false;

  bool _isValidEmail(String email) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email);

  Future<void> _login() async {
    setState(() {
      _error = '';
      _emailError = false;
    });

    if (!_isValidEmail(_emailCtrl.text.trim())) {
      setState(() => _emailError = true);
      return;
    }

    setState(() => _loading = true);
    try {
      final auth = context.read<AuthService>();
      await auth.login(_emailCtrl.text.trim(), _passwordCtrl.text);
      if (mounted) Navigator.of(context).pushReplacementNamed('/dashboard');
    } catch (e) {
      final code = e.toString();
      String msg = 'Une erreur est survenue. Veuillez réessayer.';
      if (code.contains('user-not-found') ||
          code.contains('wrong-password') ||
          code.contains('invalid-credential')) {
        msg = 'Email ou mot de passe incorrect.';
      } else if (code.contains('too-many-requests')) {
        msg = 'Trop de tentatives. Réessayez plus tard.';
      }
      setState(() => _error = msg);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PublicScaffold(
      showBack: false,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Logo
                    Center(
                      child: Column(
                        children: [
                          Image.asset(
                            'assets/icons/dragonball_4_etoiles.png',
                            height: 52,
                            errorBuilder: (_, __, ___) =>
                                const Text('⭐', style: TextStyle(fontSize: 40)),
                          ),
                          const SizedBox(height: 8),
                          RichText(
                            text: const TextSpan(
                              style: TextStyle(
                                  fontSize: 22, fontWeight: FontWeight.w700),
                              children: [
                                TextSpan(
                                    text: 'Learn',
                                    style: TextStyle(color: AppTheme.textPrimary)),
                                TextSpan(
                                    text: 'At',
                                    style: TextStyle(color: AppTheme.primary)),
                                TextSpan(
                                    text: 'Home',
                                    style: TextStyle(color: AppTheme.textPrimary)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                    const Text('Connexion',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary)),
                    const SizedBox(height: 4),
                    const Text(
                      'Bienvenue ! Connectez-vous pour accéder à votre espace.',
                      style: TextStyle(
                          fontSize: 13, color: AppTheme.textSecondary),
                    ),

                    if (_error.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      ErrorBanner(message: _error),
                    ],

                    const SizedBox(height: 20),

                    // Email
                    const Text('Adresse email',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textSecondary)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: 'votre@email.com',
                        errorText: _emailError ? 'Email invalide' : null,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Password
                    const Text('Mot de passe',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textSecondary)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _passwordCtrl,
                      obscureText: !_showPassword,
                      decoration: InputDecoration(
                        hintText: '••••••••',
                        suffixIcon: IconButton(
                          icon: Icon(
                            _showPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: AppTheme.textSecondary,
                          ),
                          onPressed: () =>
                              setState(() => _showPassword = !_showPassword),
                        ),
                      ),
                      onSubmitted: (_) => _login(),
                    ),

                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.of(context)
                            .pushNamed('/mot-de-passe-oublie'),
                        child: const Text('Mot de passe oublié ?',
                            style: TextStyle(
                                color: AppTheme.primary, fontSize: 13)),
                      ),
                    ),

                    const SizedBox(height: 8),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _login,
                        child: _loading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation(Colors.white)),
                              )
                            : const Text('Se connecter',
                                style: TextStyle(fontSize: 15)),
                      ),
                    ),

                    const SizedBox(height: 16),
                    Center(
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(
                              fontSize: 13, color: AppTheme.textSecondary),
                          children: [
                            const TextSpan(text: 'Pas encore de compte ? '),
                            WidgetSpan(
                              child: GestureDetector(
                                onTap: () => Navigator.of(context)
                                    .pushReplacementNamed('/inscription'),
                                child: const Text("S'inscrire",
                                    style: TextStyle(
                                        color: AppTheme.primary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }
}
