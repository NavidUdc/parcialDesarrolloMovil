import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/vuelo_model.dart';
import 'status_badge.dart';

class VueloCard extends StatelessWidget {
  const VueloCard({
    super.key,
    required this.vuelo,
    required this.onTap,
  });

  final VueloModel vuelo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusColor = AppTheme.flightStatusColor(vuelo.estado);
    final originCode = AppFormatters.airportCode(vuelo.aereopuertoSalida);
    final destCode = AppFormatters.airportCode(vuelo.aereopuertoLlegada);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.navyPrimary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.flight_takeoff,
                          size: 16,
                          color: AppTheme.navyPrimary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${vuelo.aerolinea} • ${vuelo.numero}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: AppTheme.navyPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  StatusBadge(
                    label: vuelo.estado.toUpperCase(),
                    color: statusColor,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _AirportColumn(
                      code: originCode,
                      name: vuelo.aereopuertoSalida,
                      date: vuelo.fechaSalida,
                      alignEnd: false,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.airplanemode_active,
                          color: AppTheme.skyAccent,
                          size: 22,
                        ),
                        const SizedBox(height: 2),
                        Container(
                          width: 48,
                          height: 1.5,
                          color: const Color(0xFFCBD5E1),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          vuelo.avion,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: AppTheme.slateMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _AirportColumn(
                      code: destCode,
                      name: vuelo.aereopuertoLlegada,
                      date: vuelo.fechaLlegada,
                      alignEnd: true,
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1, color: Color(0xFFE2E8F0)),
              ),
              Row(
                children: [
                  const Icon(Icons.person_outline,
                      size: 15, color: AppTheme.slateMuted),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${vuelo.cliente} • Asiento ${vuelo.puesto}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.slateMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AppFormatters.formatCurrency(vuelo.valor),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.navyPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AirportColumn extends StatelessWidget {
  const _AirportColumn({
    required this.code,
    required this.name,
    required this.date,
    required this.alignEnd,
  });

  final String code;
  final String name;
  final String date;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final alignment =
        alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final textAlign = alignEnd ? TextAlign.end : TextAlign.start;

    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          code,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppTheme.navyPrimary,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: textAlign,
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.slateMuted,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          date,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: textAlign,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppTheme.navyPrimary,
          ),
        ),
      ],
    );
  }
}
