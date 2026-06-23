import 'package:flutter/material.dart';

import 'widgets/about_tabs.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('À propos'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(icon: Icon(Icons.info_outline), text: 'Application'),
              Tab(icon: Icon(Icons.person_outline), text: 'Développeur'),
              Tab(icon: Icon(Icons.contact_mail_outlined), text: 'Contact'),
              Tab(icon: Icon(Icons.gavel_outlined), text: 'Mentions légales'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            AppInfoTab(),
            DeveloperTab(),
            ContactTab(),
            LegalTab(),
          ],
        ),
      ),
    );
  }
}
