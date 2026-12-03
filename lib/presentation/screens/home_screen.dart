import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models/vuelo_model.dart';
import '../providers/auth_provider.dart';
import '../providers/users_provider.dart';
import '../providers/vuelos_provider.dart';
import 'profile_tab.dart';
import 'user_form_screen.dart';
import 'users_tab.dart';
import 'vuelo_form_screen.dart';
import 'vuelos_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitialData());
  }

  Future<void> _loadInitialData() async {
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    final vuelosProvider = context.read<VuelosProvider>();
    final usersProvider = context.read<UsersProvider>();

    await vuelosProvider.loadVuelos();
    if (mounted && auth.session?.canReadUsers == true) {
      await usersProvider.loadUsers();
    }
  }

  Future<void> _handleFabPressed() async {
    if (_currentIndex == 0) {
      final created = await Navigator.of(context).push<VueloModel>(
        MaterialPageRoute(builder: (_) => const VueloFormScreen()),
      );
      if (created != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Vuelo ${created.numero} creado.')),
        );
      }
    } else if (_currentIndex == 1) {
      final created = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const UserFormScreen()),
      );
      if (created == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Usuario creado correctamente.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final canManageUsers = auth.session?.canManageUsers == true;

    final title = switch (_currentIndex) {
      0 => 'Gestión de Vuelos',
      1 => 'Directorio de Usuarios',
      _ => 'Mi Cuenta y Sistema',
    };

    final showFab =
        _currentIndex == 0 || (_currentIndex == 1 && canManageUsers);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: () {
              if (_currentIndex == 0) {
                final vuelos = context.read<VuelosProvider>();
                vuelos.loadVuelos(
                  usuarioId: vuelos.onlyMine ? auth.session?.userId : null,
                );
              } else if (_currentIndex == 1 &&
                  auth.session?.canReadUsers == true) {
                context.read<UsersProvider>().loadUsers();
              } else if (_currentIndex == 2) {
                auth.checkHealth();
              }
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          VuelosTab(),
          UsersTab(),
          ProfileTab(),
        ],
      ),
      floatingActionButton: showFab
          ? FloatingActionButton.extended(
              onPressed: _handleFabPressed,
              icon: const Icon(Icons.add),
              label: Text(_currentIndex == 0 ? 'Nuevo vuelo' : 'Nuevo usuario'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.flight_outlined),
            selectedIcon: Icon(Icons.flight),
            label: 'Vuelos',
          ),
          NavigationDestination(
            icon: Icon(Icons.group_outlined),
            selectedIcon: Icon(Icons.group),
            label: 'Usuarios',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
