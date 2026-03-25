import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/widgets.dart';
import '../../shared/widgets/app_scaffold.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _tutorEmailCtrl = TextEditingController();

  String _role = 'student';
  bool _loading = false;
  bool _showPassword = false;
  String _error = '';
  bool _emailError = false;
  bool _passwordError = false;
  bool _confirmError = false;
  bool _tutorEmailError = false;

  bool _isValidEmail(String email) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email);

  Future<void> _register() async {
    setState(() {
      _error = '';
      _emailError = false;
      _passwordError = false;
      _confirmError = false;
      _tutorEmailError = false;
    });

    if (!_isValidEmail(_emailCtrl.text.trim())) {
      setState(() => _emailError = true);
      return;
    }
    if (_passwordCtrl.text.length < 8) {
      setState(() => _passwordError = true);
      return;
    }
    if (_passwordCtrl.text != _confirmCtrl.text) {
      setState(() => _confirmError = true);
      return;
    }
    if (_firstNameCtrl.text.trim().isEmpty || _lastNameCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Veuillez renseigner votre prénom et nom.');
      return;
    }
    if (_role == 'student' && !_isValidEmail(_tutorEmailCtrl.text.trim())) {
      setState(() => _tutorEmailError = true);
      return;
    }

    setState(() => _loading = true);
    try {
      final auth = context.read<AuthService>();
      await auth.register(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
        firstName: _firstNameCtrl.text.trim(),
        lastName: _lastNameCtrl.text.trim(),
        role: _role,
        tutorEmail: _role == 'student' ? _tutorEmailCtrl.text.trim() : null,
      );
      if (mounted) Navigator.of(context).pushReplacementNamed('/dashboard');
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('TUTOR_NOT_FOUND')) {
        setState(() {
          _tutorEmailError = true;
          _error = 'Aucun tuteur trouvé avec cet email.';
        });
      } else if (msg.contains('email-already-in-use')) {
        setState(() => _error = 'Cette adresse email est déjà utilisée.');
      } else if (msg.contains('weak-password')) {
        setState(() => _error = 'Mot de passe trop faible (minimum 6 caractères).');
      } else {
        setState(() => _error = 'Une erreur est survenue. Veuillez réessayer.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PublicScaffold(
      showBack: true,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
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
                          Image.asset('assets/icons/dragonball_4_etoiles.png',
                              height: 48,
                              errorBuilder: (_, __, ___) =>
                                  const Text('⭐', style: TextStyle(fontSize: 36))),
                          const SizedBox(height: 8),
                          RichText(
                            text: const TextSpan(
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                              children: [
                                TextSpan(text: 'Learn', style: TextStyle(color: AppTheme.textPrimary)),
                                TextSpan(text: 'At', style: TextStyle(color: AppTheme.primary)),
                                TextSpan(text: 'Home', style: TextStyle(color: AppTheme.textPrimary)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),
                    const Text('Créer un compte',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                    const Text("Rejoignez la communauté LearnAtHome. C'est gratuit !",
                        style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),

                    if (_error.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      ErrorBanner(message: _error),
                    ],

                    const SizedBox(height: 20),

                    // Role selector
                    Row(
                      children: [
                        Expanded(child: _RoleButton(
                          label: 'Je suis élève',
                          image: 'assets/icons/gohan_student.png',
                          emoji: '🎓',
                          isActive: _role == 'student',
                          onTap: () => setState(() => _role = 'student'),
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _RoleButton(
                          label: 'Je suis tuteur',
                          image: 'assets/icons/piccolo_teacher.png',
                          emoji: '👨‍🏫',
                          isActive: _role == 'tutor',
                          onTap: () => setState(() => _role = 'tutor'),
                        )),
                      ],
                    ),

                    // Tutor email (students only)
                    if (_role == 'student') ...[
                      const SizedBox(height: 16),
                      const Text('Email du tuteur *',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _tutorEmailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: 'tuteur@email.com',
                          errorText: _tutorEmailError ? 'Email du tuteur invalide ou introuvable' : null,
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Prénom *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
                            const SizedBox(height: 6),
                            TextField(controller: _firstNameCtrl, decoration: const InputDecoration(hintText: 'Marie')),
                          ],
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Nom *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
                            const SizedBox(height: 6),
                            TextField(controller: _lastNameCtrl, decoration: const InputDecoration(hintText: 'Dupont')),
                          ],
                        )),
                      ],
                    ),

                    const SizedBox(height: 16),
                    const Text('Adresse email *',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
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
                    const Text('Mot de passe *',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _passwordCtrl,
                      obscureText: !_showPassword,
                      decoration: InputDecoration(
                        hintText: '8 caractères minimum',
                        errorText: _passwordError ? 'Minimum 8 caractères' : null,
                        suffixIcon: IconButton(
                          icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility,
                              color: AppTheme.textSecondary),
                          onPressed: () => setState(() => _showPassword = !_showPassword),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
                    const Text('Confirmer le mot de passe *',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _confirmCtrl,
                      obscureText: true,
                      decoration: InputDecoration(
                        hintText: '••••••••',
                        errorText: _confirmError ? 'Les mots de passe ne correspondent pas' : null,
                      ),
                      onSubmitted: (_) => _register(),
                    ),

                    const SizedBox(height: 20),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _register,
                        child: _loading
                            ? const SizedBox(height: 20, width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation(Colors.white)))
                            : const Text('Créer mon compte', style: TextStyle(fontSize: 15)),
                      ),
                    ),

                    const SizedBox(height: 16),
                    Center(
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).pushReplacementNamed('/connexion'),
                        child: RichText(
                          text: const TextSpan(
                            style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                            children: [
                              TextSpan(text: 'Déjà un compte ? '),
                              TextSpan(text: 'Se connecter',
                                  style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w600)),
                            ],
                          ),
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
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _tutorEmailCtrl.dispose();
    super.dispose();
  }
}

class _RoleButton extends StatelessWidget {
  final String label;
  final String image;
  final String emoji;
  final bool isActive;
  final VoidCallback onTap;

  const _RoleButton({
    required this.label,
    required this.image,
    required this.emoji,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.primary.withValues(alpha: 0.08) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? AppTheme.primary : AppTheme.border,
            width: isActive ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Image.asset(image,
                height: 56,
                errorBuilder: (_, __, ___) =>
                    Text(emoji, style: const TextStyle(fontSize: 36))),
            const SizedBox(height: 8),
            Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                    color: isActive ? AppTheme.primary : AppTheme.textSecondary)),
          ],
        ),
      ),
    );
  }
}
