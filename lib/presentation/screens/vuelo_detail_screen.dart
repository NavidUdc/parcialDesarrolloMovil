import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/vuelo_model.dart';
import '../providers/vuelos_provider.dart';
import '../widgets/status_badge.dart';
import 'vuelo_form_screen.dart';

class VueloDetailScreen extends StatefulWidget {
  const VueloDetailScreen({super.key, required this.vuelo});

  final VueloModel vuelo;

  @override
  State<VueloDetailScreen> createState() => _VueloDetailScreenState();
}

class _VueloDetailScreenState extends State<VueloDetailScreen> {
  late VueloModel _vuelo;

  @override
  void initState() {
    super.initState();
    _vuelo = widget.vuelo;
  }

  Future<void> _editVuelo() async {
    final updated = await Navigator.of(context).push<VueloModel>(
      MaterialPageRoute(
        builder: (_) => VueloFormScreen(existingVuelo: _vuelo),
      ),
    );
    if (updated != null && mounted) {
      setState(() => _vuelo = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vuelo actualizado correctamente.')),
      );
    }
  }

  Future<void> _deleteVuelo() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar vuelo'),
        content: Text(
          '¿Seguro que deseas eliminar el vuelo ${_vuelo.aerolinea} ${_vuelo.numero}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.coral),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final provider = context.read<VuelosProvider>();
    final ok = await provider.deleteVuelo(_vuelo.id);
    if (!mounted) return;

    if (ok) {
      Navigator.of(context).pop(true);
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage!),
          backgroundColor: AppTheme.coral,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.watch<VuelosProvider>().isSubmitting;
    final statusColor = AppTheme.flightStatusColor(_vuelo.estado);

    return Scaffold(
      appBar: AppBar(
        title: Text('Vuelo ${_vuelo.numero}'),
        actions: [
          IconButton(
            tooltip: 'Editar vuelo',
            onPressed: isSubmitting ? null : _editVuelo,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Eliminar vuelo',
            onPressed: isSubmitting ? null : _deleteVuelo,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Boarding pass header card
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.navyPrimary, Color(0xFF1A4373)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            _vuelo.aerolinea.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                              fontSize: 12,
                            ),
                          ),
                          const Spacer(),
                          StatusBadge(
                            label: _vuelo.estado.toUpperCase(),
                            color: statusColor,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppFormatters.airportCode(
                                    _vuelo.aereopuertoSalida,
                                  ),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 30,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  _vuelo.aereopuertoSalida,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Icon(
                              Icons.flight_takeoff,
                              color: AppTheme.skyAccent,
                              size: 28,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  AppFormatters.airportCode(
                                    _vuelo.aereopuertoLlegada,
                                  ),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 30,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  _vuelo.aereopuertoLlegada,
                                  textAlign: TextAlign.end,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _MiniHeaderStat(
                              label: 'Vuelo',
                              value: _vuelo.numero,
                            ),
                            _MiniHeaderStat(
                              label: 'Asiento',
                              value: _vuelo.puesto,
                            ),
                            _MiniHeaderStat(
                              label: 'Valor',
                              value: AppFormatters.formatCurrency(_vuelo.valor),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  title: 'Horarios',
                  icon: Icons.schedule_outlined,
                  rows: [
                    _DetailRow('Salida', _vuelo.fechaSalida),
                    _DetailRow('Llegada', _vuelo.fechaLlegada),
                    _DetailRow('Fecha de compra', _vuelo.fechaCompra),
                  ],
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: 'Pasajero y reserva',
                  icon: Icons.confirmation_number_outlined,
                  rows: [
                    _DetailRow('Cliente', _vuelo.cliente),
                    _DetailRow('Agencia de viajes', _vuelo.agenciaViajes),
                    _DetailRow('Asiento', _vuelo.puesto),
                    _DetailRow(
                      'Valor',
                      AppFormatters.formatCurrency(_vuelo.valor),
                    ),
                    _DetailRow('ID de usuario', _vuelo.usuarioId),
                  ],
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: 'Operación aérea',
                  icon: Icons.airlines_outlined,
                  rows: [
                    _DetailRow('Aerolínea', _vuelo.aerolinea),
                    _DetailRow('Avión', _vuelo.avion),
                    _DetailRow('Piloto', _vuelo.piloto),
                    _DetailRow('ID del vuelo', _vuelo.id),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: isSubmitting ? null : _editVuelo,
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Editar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.coral,
                        ),
                        onPressed: isSubmitting ? null : _deleteVuelo,
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Eliminar'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniHeaderStat extends StatelessWidget {
  const _MiniHeaderStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 11),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.rows,
  });

  final String title;
  final IconData icon;
  final List<_DetailRow> rows;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: AppTheme.navyPrimary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.navyPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...rows.map(
              (row) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 130,
                      child: Text(
                        row.label,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.slateMuted,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        row.value,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.navyPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow {
  const _DetailRow(this.label, this.value);
  final String label;
  final String value;
}
