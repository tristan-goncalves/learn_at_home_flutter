import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/app_scaffold.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final List<_FaqItem> _faqs = [
    _FaqItem("Comment m'inscrire sur LearnAtHome ?",
        "Cliquez sur \"Inscription\" en haut de la page. L'inscription est gratuite et ouverte à tous."),
    _FaqItem("L'application est-elle gratuite ?",
        "Oui, LearnAtHome est entièrement gratuit, pour les élèves comme pour les tuteurs bénévoles."),
    _FaqItem("Comment fonctionne l'assignation tuteur/élève ?",
        "Notre équipe s'occupe de vous mettre en relation avec un partenaire compatible selon vos disponibilités et matières."),
    _FaqItem("Puis-je changer de tuteur ?",
        "Oui, écrivez-nous à contact@learnathome.fr et nous ferons notre possible pour trouver un tuteur mieux adapté."),
    _FaqItem("Les échanges sont-ils privés ?",
        "Oui. Les messages entre élèves et tuteurs sont privés. Seuls les participants à une conversation peuvent la lire."),
  ];

  @override
  Widget build(BuildContext context) {
    return PublicScaffold(
      showBack: true,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Hero
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              color: AppTheme.bgSidebar,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Nous contacter',
                      style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700)),
                  SizedBox(height: 8),
                  Text('Notre équipe est disponible pour répondre à toutes vos questions.',
                      style: TextStyle(color: AppTheme.textLight, fontSize: 14)),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info cards
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.1,
                    children: [
                      _InfoCard(
                        emoji: '📧',
                        title: 'Email',
                        subtitle: 'contact@learnathome.fr',
                        onTap: () => launchUrl(Uri.parse('mailto:contact@learnathome.fr')),
                      ),
                      const _InfoCard(
                        emoji: '📞',
                        title: 'Téléphone',
                        subtitle: '01 23 45 67 89\nLun–Ven · 9h–18h',
                      ),
                      const _InfoCard(
                        emoji: '📍',
                        title: 'Adresse',
                        subtitle: '12 Rue de l\'Éducation\n75001 Paris, France',
                      ),
                      const _InfoCard(
                        emoji: '💬',
                        title: 'Réseaux',
                        subtitle: 'Twitter · LinkedIn · Facebook',
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // FAQ
                  const Text('Questions fréquentes',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                  const SizedBox(height: 12),

                  ...(_faqs.map((faq) => _FaqCard(faq: faq,
                      onToggle: () => setState(() => faq.open = !faq.open)))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _InfoCard({required this.emoji, required this.title, required this.subtitle, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(height: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppTheme.textPrimary)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}

class _FaqItem {
  final String q;
  final String a;
  bool open = false;
  _FaqItem(this.q, this.a);
}

class _FaqCard extends StatelessWidget {
  final _FaqItem faq;
  final VoidCallback onToggle;

  const _FaqCard({required this.faq, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(faq.q,
                        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14, color: AppTheme.textPrimary)),
                  ),
                  Icon(faq.open ? Icons.expand_less : Icons.expand_more, color: AppTheme.textSecondary),
                ],
              ),
              if (faq.open) ...[
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),
                Text(faq.a, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary, height: 1.5)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
