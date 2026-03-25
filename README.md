# LearnAtHome

LearnAtHome est une application de mise en relation entre **tuteurs** et **élèves**, permettant de gérer les cours à domicile de façon centralisée.

## Fonctionnalités

- **Authentification** — inscription (rôle tuteur ou élève), connexion, réinitialisation du mot de passe
- **Tableau de bord** — vue d'ensemble personnalisée selon le rôle
- **Messagerie** — conversations en temps réel entre tuteur et élèves ; envoi, lecture et suppression de messages
- **Tâches** — création, modification, suppression et marquage comme terminées des tâches assignées
- **Calendrier / Événements** — planification de sessions avec participants, affichage mensuel
- **Contacts par invitation** — envoi d'une invitation par e-mail à un contact externe. Validation via un lien unique

## Stack technique

- **Frontend** : Flutter 3.x / Dart 3.x
- **Backend / BDD** : Firebase (Authentication + Firestore)
- **E-mails** : EmailJS (invitations de contact)
- **État** : Provider
- **Polices** : Google Fonts (Poppins)
- **Localisation** : Intl (dates en français)

---

## Installation et démarrage

### Prérequis

- [Flutter SDK](https://flutter.dev) ≥ 3.0
- Un compte [Firebase](https://firebase.google.com/) (gratuit)
- Un compte [EmailJS](https://www.emailjs.com/) (gratuit)

### 1. Cloner le dépôt

```bash
git clone https://github.com/tristan-goncalves/learn_at_home_flutter.git
cd learn_at_home_flutter
flutter pub get
```

### 2. Configurer Firebase

1. Rendez-vous sur [console.firebase.google.com](https://console.firebase.google.com/) et créez un nouveau projet.
2. Dans le projet, activez les deux services suivants :
   - **Authentication** — onglet *Sign-in method* — activer **Email/Mot de passe**
   - **Firestore Database** — créer une base en mode *test* (ou configurez vos règles de sécurité), sélectionner *eur3 (europe-west)*
3. Dans *Paramètres du projet (Général) > Vos applications*, ajoutez une application **Web** et copiez le bloc `firebaseConfig`.

### 3. Configurer EmailJS

EmailJS permet d'envoyer les e-mails d'invitation sans back-end.

1. Créez un compte sur [emailjs.com](https://www.emailjs.com/).
2. Dans *Email Services*, connectez votre fournisseur e-mail (Gmail, Outlook, etc.) et notez le **Service ID**.
3. Dans *Email Templates*, créez un template contenant au minimum les variables suivantes et notez le **Template ID** :
   - `{{from_name}}` — nom de l'expéditeur
   - `{{to_email}}` — adresse du destinataire
   - `{{validation_link}}` — lien de validation du contact
4. Dans *Account > API Keys*, copiez votre **Public Key**.

### 4. Renseigner les variables d'environnement

Copiez le fichier modèle et renseignez vos propres clés :

```bash
cp lib/env.example.dart lib/env.dart
```

Puis éditez `lib/env.dart` :

```dart
class Env {
  // Firebase
  static const String firebaseApiKey = 'VOTRE_API_KEY';
  static const String firebaseAuthDomain = 'VOTRE_PROJECT_ID.firebaseapp.com';
  static const String firebaseProjectId = 'VOTRE_PROJECT_ID';
  static const String firebaseStorageBucket = 'VOTRE_PROJECT_ID.firebasestorage.app';
  static const String firebaseMessagingSenderId = 'VOTRE_MESSAGING_SENDER_ID';
  static const String firebaseAppId = 'VOTRE_APP_ID';

  // EmailJS
  static const String emailjsServiceId = 'VOTRE_SERVICE_ID';
  static const String emailjsTemplateId = 'VOTRE_TEMPLATE_ID';
  static const String emailjsPublicKey = 'VOTRE_PUBLIC_KEY';

  // URL de base de l'application (utilisée dans les liens d'email)
  static const String appBaseUrl = 'https://VOTRE_APP.web.app';
}
```

> `lib/env.dart` est dans `.gitignore` et ne sera jamais commité.

### 5. Lancer l'application

```bash
# Android / iOS (appareil connecté ou émulateur)
flutter run

# Web
flutter run -d chrome

# Lister les appareils disponibles
flutter devices
flutter run -d <device_id>
```

### 6. Build de production

```bash
# Android
flutter build apk

# Web
flutter build web
```