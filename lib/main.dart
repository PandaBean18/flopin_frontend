import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/failure_provider.dart';
import 'providers/user_provider.dart';
import 'services/api_client.dart';
import 'services/media_service.dart';
import 'screens/auth_screen.dart';
import 'screens/main_navigation.dart';
import 'theme.dart';

void main() {
  runApp(const FlopInApp());
}

class FlopInApp extends StatelessWidget {
  const FlopInApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),

        ProxyProvider<AuthProvider, ApiClient>(
          update: (context, auth, previous) => ApiClient(auth),
        ),

        ProxyProvider<ApiClient, MediaService>(
          update: (context, client, previous) => MediaService(client),
        ),

        // 3. Keep standard resource state machines updated with fresh client contexts
        ChangeNotifierProxyProvider<ApiClient, FailureProvider>(
          create: (_) => FailureProvider(),
          update: (context, client, provider) => provider!..updateClient(client)..fetchFeed(),
        ),
        ChangeNotifierProxyProvider<ApiClient, UserProvider>(
          create: (_) => UserProvider(),
          update: (context, client, provider) => provider!..updateClient(client),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'FLOPIN ENGINE',
        theme: BrutalistTheme.data,
        home: const RootSessionRouter(), // Centralized application route switch
      ),
    );
  }
}

class RootSessionRouter extends StatefulWidget {
  const RootSessionRouter({super.key});

  @override
  State<RootSessionRouter> createState() => _RootSessionRouterState();
}

class _RootSessionRouterState extends State<RootSessionRouter> {
  @override
  void initState() {
    super.initState();
    // Fire the secure storage lookup sequence directly on initialization pass
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).tryAutoLogin();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    // 1. Guard check condition: show a clean dark loader frame while disk bytes are being decrypted
    if (!authProvider.hasCheckedSavedSession) {
      return const Scaffold(
        backgroundColor: BrutalistTheme.darkBg,
        body: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    // 2. Main route evaluation gate
    if (authProvider.isAuthenticated) {
      return const MainLayoutNavigation();
    } else {
      return const AuthScreen();
    }
  }
}