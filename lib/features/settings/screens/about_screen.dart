import '../../../core/env.dart';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late Future<PackageInfo> _packageInfo;

  @override
  void initState() {
    super.initState();

    _packageInfo = PackageInfo.fromPlatform();
  }

  void _retry() {
    setState(() {
      _packageInfo = PackageInfo.fromPlatform();
    });
  }

  Widget _featureTile({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(description),
    );
  }

  List<Widget> _appInformation(ThemeData theme) {
    return [
      const SizedBox(height: 20),
      Center(
        child: CircleAvatar(
          radius: 52,
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(
            Icons.auto_stories_outlined,
            size: 54,
            color: theme.colorScheme.primary,
          ),
        ),
      ),
      const SizedBox(height: 20),
      Text(
        'LitBook',
        textAlign: TextAlign.center,
        style: theme.textTheme.headlineMedium,
      ),
      const SizedBox(height: 8),
      FutureBuilder<PackageInfo>(
        future: _packageInfo,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          final info = snapshot.data;

          if (snapshot.hasError || info == null) {
            return Column(
              children: [
                const Text('Version information unavailable.'),
                TextButton(onPressed: _retry, child: const Text('Retry')),
              ],
            );
          }

          return Text(
            'Version ${info.version} '
            '(Build ${info.buildNumber})',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          );
        },
      ),
      const SizedBox(height: 24),
      const Text(
        'Discover, manage and read books '
        'in one mobile application.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 16, height: 1.5),
      ),
      const SizedBox(height: 24),
      const Divider(),
      const SizedBox(height: 16),
    ];
  }

  List<Widget> _applicationFeatures(ThemeData theme) {
    return [
      Text('Application Features', style: theme.textTheme.titleLarge),
      const SizedBox(height: 12),
      Card(
        child: Column(
          children: [
            _featureTile(
              icon: Icons.search,
              title: 'Book Catalogue',
              description: 'Discover books using Open Library.',
            ),
            const Divider(height: 1),
            _featureTile(
              icon: Icons.bookmarks_outlined,
              title: 'Personal Library',
              description: 'Manage books and reading progress.',
            ),
            const Divider(height: 1),
            _featureTile(
              icon: Icons.picture_as_pdf_outlined,
              title: 'PDF Reader',
              description: 'Read local PDF documents.',
            ),
            const Divider(height: 1),
            _featureTile(
              icon: Icons.menu_book_outlined,
              title: 'EPUB Reader',
              description: 'Read local EPUB books.',
            ),
            const Divider(height: 1),
            _featureTile(
              icon: Icons.person_outline,
              title: 'User Profile',
              description: 'Manage your personal profile photo.',
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
    ];
  }

  List<Widget> _projectInformation(BuildContext context, ThemeData theme) {
    return [
      Text('Project Information', style: theme.textTheme.titleLarge),
      const SizedBox(height: 12),
      const Card(
        child: Column(
          children: [
            ListTile(
              leading: Icon(Icons.school_outlined),
              title: Text('Course'),
              subtitle: Text('Mobile Development'),
            ),
            Divider(height: 1),
            ListTile(
              leading: Icon(Icons.assignment_outlined),
              title: Text('Project'),
              subtitle: Text('Mobile Development Final Project'),
            ),
            Divider(height: 1),
            ListTile(
              leading: Icon(Icons.groups_outlined),
              title: Text('Development Team'),
              subtitle: Text('Developer A and Developer B'),
            ),
            Divider(height: 1),
            ListTile(
              leading: Icon(Icons.code),
              title: Text('Technology'),
              subtitle: Text('Flutter and Dart'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      OutlinedButton.icon(
        onPressed: () {
          showLicensePage(context: context, applicationName: 'LitBook');
        },
        icon: const Icon(Icons.description_outlined),
        label: const Text('Open Source Licenses'),
      ),
    ];
  }

  List<Widget> _environmentInformation(ThemeData theme) {
    return [
      Text('Runtime Information', style: theme.textTheme.titleLarge),
      const SizedBox(height: 12),
      Card(
        child: Column(
          children: [
            const ListTile(
              title: Text('Environment'),
              subtitle: Text(Env.name),
            ),
            const Divider(height: 1),
            ListTile(
              title: const Text('Mode'),
              subtitle: Text(Env.useFakes ? 'Fake' : 'Real'),
            ),
            const Divider(height: 1),
            const ListTile(
              title: Text('Catalogue API Host'),
              subtitle: Text(Env.catalogueHost),
            ),
            const Divider(height: 1),
            const ListTile(
              title: Text('Backend API Host'),
              subtitle: Text(Env.host),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('About LitBook')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            ..._appInformation(theme),
            ..._applicationFeatures(theme),
            ..._environmentInformation(theme),
            ..._projectInformation(context, theme),
          ],
        ),
      ),
    );
  }
}
