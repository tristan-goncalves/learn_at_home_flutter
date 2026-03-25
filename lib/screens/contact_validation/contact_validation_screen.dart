import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/contact_request_service.dart';
import '../../shared/theme/app_theme.dart';

class ContactValidationScreen extends StatefulWidget {
  final String token;
  const ContactValidationScreen({super.key, required this.token});

  @override
  State<ContactValidationScreen> createState() => _ContactValidationScreenState();
}

class _ContactValidationScreenState extends State<ContactValidationScreen> {
  String _state = 'loading'; // loading | success | error
  String _errorMsg = '';

  @override
  void initState() {
    super.initState();
    _validate();
  }

  Future<void> _validate() async {
    if (widget.token.isEmpty) {
      setState(() { _state = 'error'; _errorMsg = 'Aucun token fourni.'; });
      return;
    }

    final auth = context.read<AuthService>();
    if (!auth.isAuthenticated) {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/connexion');
      }
      return;
    }

    try {
      final uid = auth.currentUser?.uid ?? '';
      await context.read<ContactRequestService>().acceptRequest(widget.token, uid);
      await auth.refreshCurrentUser();
      if (mounted) setState(() => _state = 'success');
    } catch (e) {
      if (mounted) {
        setState(() {
          _state = 'error';
          _errorMsg = e.toString().contains('REQUEST_INVALID')
              ? 'Ce lien a déjà été utilisé ou est invalide.'
              : 'Une erreur est survenue. Veuillez réessayer.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          margin: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_state == 'loading') ...[
                    const CircularProgressIndicator(color: AppTheme.primary),
                    const SizedBox(height: 16),
                    const Text('Validation en cours...',
                        style: TextStyle(color: AppTheme.textSecondary)),
                  ],
                  if (_state == 'success') ...[
                    const Icon(Icons.check_circle, size: 64, color: AppTheme.accent),
                    const SizedBox(height: 16),
                    const Text('Contact ajouté !',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                    const SizedBox(height: 8),
                    const Text('Vous pouvez maintenant démarrer une conversation.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.textSecondary)),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pushReplacementNamed('/messagerie'),
                        child: const Text('Aller à la messagerie'),
                      ),
                    ),
                  ],
                  if (_state == 'error') ...[
                    const Icon(Icons.error, size: 64, color: AppTheme.danger),
                    const SizedBox(height: 16),
                    const Text('Lien invalide ou expiré',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                    const SizedBox(height: 8),
                    Text(_errorMsg,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppTheme.textSecondary)),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pushReplacementNamed('/dashboard'),
                        child: const Text('Retour au tableau de bord'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
