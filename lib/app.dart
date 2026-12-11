import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/auth/presentation/auth_controller.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/catalog/presentation/catalog_controller.dart';
import 'features/catalog/presentation/pages/discover_page.dart';
import 'features/catalog/presentation/pages/sync_page.dart';
import 'features/favorites/presentation/favorites_controller.dart';
import 'features/favorites/presentation/favorites_page.dart';
import 'injection.dart';

class ComicFinderApp extends StatelessWidget {
  final AppDependencies dependencies;

  const ComicFinderApp({super.key, required this.dependencies});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthController>.value(value: dependencies.auth),
        ChangeNotifierProvider<CatalogController>.value(value: dependencies.catalog),
        ChangeNotifierProvider<FavoritesController>.value(value: dependencies.favorites),
      ],
      child: MaterialApp(
        title: 'Cómic Finder',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.dark,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepOrange,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        home: const _RootGate(),
      ),
    );
  }
}

class _RootGate extends StatelessWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final catalog = context.watch<CatalogController>();

    if (!auth.isLoggedIn) return const LoginPage();
    if (!catalog.hasData) return const SyncPage();
    return const HomeShell();
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [DiscoverPage(), FavoritesPage()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() {
          _index = i;
        }),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Descubrir',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favoritos',
          ),
        ],
      ),
    );
  }
}
