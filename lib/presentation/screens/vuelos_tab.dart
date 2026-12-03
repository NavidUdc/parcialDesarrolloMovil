import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/vuelo_model.dart';
import '../providers/auth_provider.dart';
import '../providers/vuelos_provider.dart';
import '../widgets/empty_error_state.dart';
import '../widgets/vuelo_card.dart';
import 'vuelo_detail_screen.dart';
import 'vuelo_form_screen.dart';

class VuelosTab extends StatelessWidget {
  const VuelosTab({super.key});

  Future<void> _openCreateVuelo(BuildContext context) async {
    final created = await Navigator.of(context).push<VueloModel>(
      MaterialPageRoute(builder: (_) => const VueloFormScreen()),
    );
    if (created != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vuelo ${created.numero} creado.')),
      );
    }
  }

  Future<void> _openDetail(BuildContext context, VueloModel vuelo) async {
    final deleted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => VueloDetailScreen(vuelo: vuelo)),
    );
    if (deleted == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vuelo ${vuelo.numero} eliminado.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final vuelosProvider = context.watch<VuelosProvider>();
    final vuelos = vuelosProvider.filteredVuelos;
    final statuses = vuelosProvider.availableStatuses;

    return RefreshIndicator(
      onRefresh: () => vuelosProvider.loadVuelos(
        usuarioId: vuelosProvider.onlyMine ? auth.session?.userId : null,
      ),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _KpiTile(
                          label: 'Vuelos',
                          value: '${vuelosProvider.allVuelos.length}',
                          icon: Icons.flight,
                          color: AppTheme.navyPrimary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _KpiTile(
                          label: 'Confirmados',
                          value: '${vuelosProvider.confirmedCount}',
                          icon: Icons.check_circle_outline,
                          color: AppTheme.emerald,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _KpiTile(
                          label: 'Total',
                          value: AppFormatters.formatCurrency(
                            vuelosProvider.totalRevenue,
                          ),
                          icon: Icons.payments_outlined,
                          color: AppTheme.skyAccent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    onChanged: vuelosProvider.setSearchQuery,
                    decoration: const InputDecoration(
                      hintText: 'Buscar por número, aerolínea, cliente o ruta...',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        if (auth.isAuthenticated) ...[
                          FilterChip(
                            selected: vuelosProvider.onlyMine,
                            label: const Text('Mis vuelos'),
                            avatar: const Icon(Icons.person_outline, size: 16),
                            onSelected: (selected) =>
                                vuelosProvider.setOnlyMine(
                              selected,
                              usuarioId: auth.session?.userId,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        ...statuses.map(
                          (status) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              selected: vuelosProvider.selectedStatus == status,
                              label: Text(status),
                              onSelected: (_) =>
                                  vuelosProvider.setSelectedStatus(status),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (vuelosProvider.isLoading && vuelosProvider.allVuelos.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (vuelosProvider.errorMessage != null &&
              vuelosProvider.allVuelos.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyErrorState(
                icon: Icons.cloud_off_outlined,
                title: 'Error al cargar vuelos',
                subtitle: vuelosProvider.errorMessage!,
                actionLabel: 'Reintentar',
                isError: true,
                onAction: () => vuelosProvider.loadVuelos(
                  usuarioId:
                      vuelosProvider.onlyMine ? auth.session?.userId : null,
                ),
              ),
            )
          else if (vuelos.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyErrorState(
                icon: Icons.airplanemode_inactive_outlined,
                title: 'No hay vuelos registrados',
                subtitle: vuelosProvider.searchQuery.isNotEmpty ||
                        vuelosProvider.selectedStatus != 'TODOS' ||
                        vuelosProvider.onlyMine
                    ? 'Prueba limpiando los filtros de búsqueda.'
                    : 'Crea el primer vuelo para comenzar.',
                actionLabel: 'Nuevo vuelo',
                onAction: () => _openCreateVuelo(context),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
              sliver: SliverList.builder(
                itemCount: vuelos.length,
                itemBuilder: (context, index) {
                  final vuelo = vuelos[index];
                  return VueloCard(
                    vuelo: vuelo,
                    onTap: () => _openDetail(context, vuelo),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 6),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppTheme.navyPrimary,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppTheme.slateMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
