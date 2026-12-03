import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'data/services/auth_service.dart';
import 'data/services/health_service.dart';
import 'data/services/session_storage.dart';
import 'data/services/user_service.dart';
import 'data/services/vuelo_service.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/users_provider.dart';
import 'presentation/providers/vuelos_provider.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/login_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ViajesApp());
}

class ViajesApp extends StatefulWidget {
  const ViajesApp({
    super.key,
    this.httpClient,
    this.sessionStorage,
  });

  final http.Client? httpClient;
  final SessionStorage? sessionStorage;

  @override
  State<ViajesApp> createState() => _ViajesAppState();
}

class _ViajesAppState extends State<ViajesApp> {
  late final AuthProvider _authProvider;
  late final UserService _userService;
  late final VueloService _vueloService;

  @override
  void initState() {
    super.initState();

    String? currentToken;
    final apiClient = ApiClient(
      httpClient: widget.httpClient,
      tokenProvider: () => currentToken,
    );

    _userService = UserService(apiClient);
    _vueloService = VueloService(apiClient);

    _authProvider = AuthProvider(
      authService: AuthService(apiClient),
      userService: _userService,
      healthService: HealthService(apiClient),
      sessionStorage: widget.sessionStorage ?? SessionStorage(),
    );

    _authProvider.addListener(() {
      currentToken = _authProvider.token;
    });
    currentToken = _authProvider.token;
    _authProvider.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: _authProvider),
        ChangeNotifierProvider<VuelosProvider>(
          create: (_) => VuelosProvider(_vueloService),
        ),
        ChangeNotifierProvider<UsersProvider>(
          create: (_) => UsersProvider(_userService),
        ),
      ],
      child: MaterialApp(
        title: 'AeroViajes',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (auth.canEnterApp) {
      return const HomeScreen();
    }

    return const LoginScreen();
  }
}
