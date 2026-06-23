import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'about_components.dart';

// ══════════════════════════════════════════
//  ONGLET 1 — À PROPOS DE L'APPLICATION
// ══════════════════════════════════════════
class AppInfoTab extends StatelessWidget {
  const AppInfoTab({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Logo + Nom
        Center(
          child: Column(
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [scheme.primary, scheme.tertiary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: scheme.primary.withAlpha(60),
                      blurRadius: 24,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(Icons.music_note, size: 44, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Text('ManKas Music', style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('Version 2.0.0', style: textTheme.bodySmall?.copyWith(color: scheme.onPrimaryContainer)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Mission
        SectionCard(
          icon: Icons.rocket_launch_outlined,
          title: 'Notre mission',
          child: Text(
            'ManKas Music est un lecteur musical local conçu pour offrir une expérience '
            'd\'écoute fluide, rapide et entièrement personnalisable. Contrairement aux '
            'streaming platforms, ManKas respecte votre vie privée en ne collectant aucune '
            'donnée personnelle et en fonctionnant intégralement hors ligne.',
            style: textTheme.bodyMedium?.copyWith(height: 1.6),
          ),
        ),

        // Problème résolu
        SectionCard(
          icon: Icons.lightbulb_outline,
          title: 'Le problème que nous résolvons',
          child: Text(
            'Les lecteurs musicaux natifs des smartphones manquent souvent de fonctionnalités '
            'avancées : égaliseur, gestion intelligente des playlists, extraction de paroles, '
            'téléchargement de musique libre. ManKas Music comble ces lacunes tout en restant '
            'léger, gratuit et respectueux de votre vie privée.',
            style: textTheme.bodyMedium?.copyWith(height: 1.6),
          ),
        ),

        // Fonctionnalités
        SectionCard(
          icon: Icons.star_outline,
          title: 'Fonctionnalités principales',
          child: Column(
            children: [
              FeatureItem(icon: Icons.play_circle_outline, text: 'Lecteur audio complet avec arrière-plan et notifications'),
              FeatureItem(icon: Icons.equalizer, text: 'Égaliseur intégré avec presets personnalisables'),
              FeatureItem(icon: Icons.timer, text: 'Minuteur de sommeil intelligent'),
              FeatureItem(icon: Icons.lyrics_outlined, text: 'Extraction de paroles depuis les tags ID3'),
              FeatureItem(icon: Icons.favorite_outline, text: 'Gestion des favoris et playlists avancée'),
              FeatureItem(icon: Icons.download_outlined, text: 'Catalogue musical légal avec téléchargement (iTunes + Internet Archive)'),
              FeatureItem(icon: Icons.search, text: 'Recherche rapide avec debounce dans votre bibliothèque'),
              FeatureItem(icon: Icons.folder_outlined, text: 'Navigation par dossiers, artistes et albums'),
              FeatureItem(icon: Icons.bar_chart, text: 'Statistiques d\'écoute détaillées'),
              FeatureItem(icon: Icons.delete_outline, text: 'Suppression de fichiers directement depuis l\'app'),
            ],
          ),
        ),

        // Technologies
        SectionCard(
          icon: Icons.code_outlined,
          title: 'Technologies utilisées',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              TechChip(label: 'Flutter'),
              TechChip(label: 'Dart'),
              TechChip(label: 'Riverpod'),
              TechChip(label: 'GoRouter'),
              TechChip(label: 'just_audio'),
              TechChip(label: 'on_audio_query'),
              TechChip(label: 'audio_service'),
              TechChip(label: 'Material 3'),
            ],
          ),
        ),

        // Vision
        SectionCard(
          icon: Icons.visibility_outlined,
          title: 'Vision future',
          child: Text(
            'ManKas Music évolue continuellement. Les prochaines mises à jour incluront : '
            'un éditeur de tags MP3, un visualiseur audio, le support multi-appareils '
            '(iOS, desktop), l\'intégration de thèmes communautaires, et un système de '
            'recommandations basé sur vos habitudes d\'écoute — le tout toujours hors ligne '
            'et respectueux de votre vie privée.',
            style: textTheme.bodyMedium?.copyWith(height: 1.6),
          ),
        ),
        const SizedBox(height: 80),
      ],
    );
  }
}

// ══════════════════════════════════════════
//  ONGLET 2 — À PROPOS DU DÉVELOPPEUR
// ══════════════════════════════════════════
class DeveloperTab extends StatelessWidget {
  const DeveloperTab({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Avatar + Nom
        Center(
          child: Column(
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [scheme.primary, scheme.secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: scheme.primary.withAlpha(50),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    'MM',
                    style: textTheme.headlineLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text('Moïse Manda', style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                'Graphiste Designer, Développeur Web et Mobile',
                style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'ManKas Corporation',
                  style: textTheme.bodySmall?.copyWith(color: scheme.onSecondaryContainer, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Présentation
        SectionCard(
          icon: Icons.format_quote_outlined,
          title: 'Présentation',
          child: Text(
            '"Je suis passionné par la création de solutions numériques modernes, '
            'performantes et accessibles. Mon objectif est de développer des applications '
            'et services capables d\'apporter une réelle valeur aux utilisateurs et aux entreprises."',
            style: textTheme.bodyMedium?.copyWith(height: 1.6, fontStyle: FontStyle.italic),
          ),
        ),

        // Compétences
        SectionCard(
          icon: Icons.psychology_outlined,
          title: 'Compétences',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SkillChip(icon: Icons.phone_android, label: 'Développement Flutter'),
              SkillChip(icon: Icons.web, label: 'Développement Web'),
              SkillChip(icon: Icons.brush, label: 'Design Graphique'),
              SkillChip(icon: Icons.smart_toy_outlined, label: 'Intelligence Artificielle'),
              SkillChip(icon: Icons.palette_outlined, label: 'UX/UI Design'),
              SkillChip(icon: Icons.school_outlined, label: 'Formation Informatique'),
            ],
          ),
        ),

        // Slogan
        Container(
          margin: const EdgeInsets.only(top: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [scheme.primaryContainer, scheme.tertiaryContainer],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(Icons.auto_awesome, size: 32, color: scheme.primary),
              const SizedBox(height: 8),
              Text(
                '"L\'innovation créatif, rapide et efficace"',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: scheme.onPrimaryContainer,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                '— ManKas Corporation',
                style: textTheme.bodySmall?.copyWith(color: scheme.onPrimaryContainer.withAlpha(180)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 80),
      ],
    );
  }
}

// ══════════════════════════════════════════
//  ONGLET 3 — CONTACT & RÉSEAUX SOCIAUX
// ══════════════════════════════════════════
class ContactTab extends StatelessWidget {
  const ContactTab({super.key});

  static const _phone = '+243 974 037 169';
  static const _email = 'moisemanda2000@gmail.com';
  static const _whatsappUrl = 'https://wa.me/message/J7SLDL3BFZFGI1';
  static const _telegramUrl = 'https://t.me/MANKAS1';
  static const _linkedinUrl = 'https://www.linkedin.com/in/mo%C3%AFse-manda-499982218';
  static const _instagramUrl = 'https://www.instagram.com/mankascorporation';
  static const _githubUrl = 'https://github.com/Mariekat00';

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _launchEmail() async {
    final uri = Uri(scheme: 'mailto', path: _email, queryParameters: {
      'subject': 'ManKas Music Player - Contact',
    });
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _copyToClipboard(String text, BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Copié dans le presse-papier')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Actions rapides
        Text('Actions rapides', style: textTheme.titleSmall?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.bold,
        )),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: ActionButton(
              icon: Icons.email_outlined,
              label: 'Email',
              color: scheme.primary,
              onTap: _launchEmail,
            )),
            const SizedBox(width: 8),
            Expanded(child: ActionButton(
              icon: Icons.chat_outlined,
              label: 'WhatsApp',
              color: const Color(0xFF25D366),
              onTap: () => _launch(_whatsappUrl),
            )),
            const SizedBox(width: 8),
            Expanded(child: ActionButton(
              icon: Icons.business_center_outlined,
              label: 'LinkedIn',
              color: const Color(0xFF0A66C2),
              onTap: () => _launch(_linkedinUrl),
            )),
          ],
        ),
        const SizedBox(height: 20),

        // Coordonnées
        SectionCard(
          icon: Icons.contact_phone_outlined,
          title: 'Coordonnées',
          child: Column(
            children: [
              ContactRow(
                icon: Icons.phone_outlined,
                label: 'Téléphone',
                value: _phone,
                onTap: () => _launch('tel:$_phone'),
                onLongPress: () => _copyToClipboard(_phone, context),
              ),
              const Divider(height: 1),
              ContactRow(
                icon: Icons.email_outlined,
                label: 'Email',
                value: _email,
                onTap: _launchEmail,
                onLongPress: () => _copyToClipboard(_email, context),
              ),
            ],
          ),
        ),

        // Réseaux sociaux
        SectionCard(
          icon: Icons.share_outlined,
          title: 'Réseaux sociaux',
          child: Column(
            children: [
              SocialRow(
                icon: Icons.chat_bubble_outline,
                label: 'WhatsApp',
                color: const Color(0xFF25D366),
                onTap: () => _launch(_whatsappUrl),
              ),
              const Divider(height: 1),
              SocialRow(
                icon: Icons.send_outlined,
                label: 'Telegram',
                color: const Color(0xFF0088CC),
                onTap: () => _launch(_telegramUrl),
              ),
              const Divider(height: 1),
              SocialRow(
                icon: Icons.work_outline,
                label: 'LinkedIn',
                color: const Color(0xFF0A66C2),
                onTap: () => _launch(_linkedinUrl),
              ),
              const Divider(height: 1),
              SocialRow(
                icon: Icons.camera_alt_outlined,
                label: 'Instagram',
                color: const Color(0xFFE4405F),
                onTap: () => _launch(_instagramUrl),
              ),
              const Divider(height: 1),
              SocialRow(
                icon: Icons.code_outlined,
                label: 'GitHub',
                color: scheme.onSurface,
                onTap: () => _launch(_githubUrl),
              ),
            ],
          ),
        ),
        const SizedBox(height: 80),
      ],
    );
  }
}

// ══════════════════════════════════════════
//  ONGLET 4 — MENTIONS LÉGALES
// ══════════════════════════════════════════
class LegalTab extends StatelessWidget {
  const LegalTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        LegalSection(
          title: 'Informations légales',
          content: 'ManKas Music Player est une application mobile gratuite développée par '
              'ManKas Corporation. Elle est destinée à un usage personnel et non commercial. '
              'L\'utilisation de cette application implique l\'acceptation des conditions '
              'ci-dessous.',
        ),
        LegalSection(
          title: 'Droits d\'auteur',
          content: '© 2025-2026 ManKas Corporation. Tous droits réservés. Le code source, '
              'le design et le contenu de cette application sont la propriété de ManKas '
              'Corporation. Toute reproduction, modification ou distribution non autorisée '
              'est interdite.',
        ),
        LegalSection(
          title: 'Conditions d\'utilisation',
          content: '• Cette application est fournie "en l\'état" sans garantie d\'aucune sorte.\n'
              '• L\'utilisateur est responsable de l\'usage qu\'il fait de l\'application.\n'
              '• L\'application ne doit pas être utilisée à des fins illégales.\n'
              '• ManKas Corporation se réserve le droit de modifier ces conditions à tout moment.\n'
              '• L\'utilisateur peut cesser d\'utiliser l\'application à tout moment.',
        ),
        LegalSection(
          title: 'Politique de confidentialité',
          content: 'ManKas Music Player respecte votre vie privée. Voici nos engagements :',
        ),
        LegalSubSection(
          title: 'Données collectées',
          content: 'ManKas Music Player ne collecte aucune donnée personnelle. '
              'Aucune information n\'est envoyée à des serveurs distants. '
              'Toutes les données (favoris, playlists, statistiques) sont stockées '
              'localement sur votre appareil.',
        ),
        LegalSubSection(
          title: 'Utilisation des données',
          content: 'Les données locales sont utilisées uniquement pour le fonctionnement '
              'de l\'application : gestion des playlists, suivi des écoutes, préférences '
              'thème. Elles ne sont jamais partagées, vendues ou transmises à des tiers.',
        ),
        LegalSubSection(
          title: 'Permissions demandées',
          content: '• Lecture audio : accès aux fichiers musicaux de l\'appareil.\n'
              '• Stockage : enregistrement des téléchargements dans le dossier Downloads.\n'
              '• Notifications : affichage des contrôles de lecture en arrière-plan.\n'
              '• Réseau : accès aux catalogues musicaux légaux (iTunes, Internet Archive).\n'
              '• Suppression : gestion de la suppression de fichiers via MediaStore.',
        ),
        LegalSubSection(
          title: 'Sécurité des données',
          content: 'Toutes les données restent sur votre appareil. Aucune connexion '
              'à des services tiers n\'est établie sans votre consentement explicite. '
              'Les communications réseau utilisent exclusivement le protocole HTTPS, '
              'à l\'exception d\'Internet Archive qui est accessible en HTTP pour la '
              'téléchargement de musique libre.',
        ),
        LegalSection(
          title: 'Clause de non-responsabilité',
          content: 'ManKas Corporation ne saurait être tenu responsable des dommages '
              'directs ou indirects résultant de l\'utilisation de cette application. '
              'L\'utilisateur est seul responsable des fichiers qu\'il consulte, '
              'télécharge ou supprime via l\'application.',
        ),
        LegalSection(
          title: 'Suppression des données utilisateur',
          content: 'Pour supprimer toutes vos données locales, vous pouvez :\n'
              '• Utiliser la fonction de suppression intégrée à l\'application.\n'
              '• Désinstaller l\'application depuis les paramètres de votre appareil.\n'
              '• Les données seront automatiquement supprimées lors de la désinstallation.',
        ),
        LegalSection(
          title: 'Contact',
          content: 'Pour toute question concernant ces mentions légales ou la politique '
              'de confidentialité, contactez-nous à : moisemanda2000@gmail.com',
        ),
        const SizedBox(height: 80),
      ],
    );
  }
}
