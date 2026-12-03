import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../data/models/vuelo_model.dart';
import '../providers/auth_provider.dart';
import '../providers/users_provider.dart';
import '../providers/vuelos_provider.dart';

class VueloFormScreen extends StatefulWidget {
  const VueloFormScreen({super.key, this.existingVuelo});

  final VueloModel? existingVuelo;

  bool get isEditing => existingVuelo != null;

  @override
  State<VueloFormScreen> createState() => _VueloFormScreenState();
}

class _VueloFormScreenState extends State<VueloFormScreen> {
  static const List<String> _presetEstados = [
    'CONFIRMADO',
    'PROGRAMADO',
    'EN_VUELO',
    'RETRASADO',
    'CANCELADO',
  ];

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _aerolineaCtrl;
  late final TextEditingController _numeroCtrl;
  late final TextEditingController _estadoCtrl;
  late final TextEditingController _avionCtrl;
  late final TextEditingController _pilotoCtrl;
  late final TextEditingController _agenciaCtrl;
  late final TextEditingController _origenCtrl;
  late final TextEditingController _destinoCtrl;
  late final TextEditingController _fechaCompraCtrl;
  late final TextEditingController _fechaSalidaCtrl;
  late final TextEditingController _fechaLlegadaCtrl;
  late final TextEditingController _clienteCtrl;
  late final TextEditingController _puestoCtrl;
  late final TextEditingController _valorCtrl;
  late final TextEditingController _usuarioIdCtrl;

  @override
  void initState() {
    super.initState();
    final v = widget.existingVuelo;
    final auth = context.read<AuthProvider>();
    final nowFormatted = AppFormatters.formatDateTimeForApi(DateTime.now());

    _aerolineaCtrl = TextEditingController(text: v?.aerolinea ?? '');
    _numeroCtrl = TextEditingController(text: v?.numero ?? '');
    _estadoCtrl = TextEditingController(text: v?.estado ?? 'CONFIRMADO');
    _avionCtrl = TextEditingController(text: v?.avion ?? '');
    _pilotoCtrl = TextEditingController(text: v?.piloto ?? '');
    _agenciaCtrl = TextEditingController(text: v?.agenciaViajes ?? '');
    _origenCtrl = TextEditingController(text: v?.aereopuertoSalida ?? '');
    _destinoCtrl = TextEditingController(text: v?.aereopuertoLlegada ?? '');
    _fechaCompraCtrl =
        TextEditingController(text: v?.fechaCompra ?? nowFormatted);
    _fechaSalidaCtrl = TextEditingController(text: v?.fechaSalida ?? '');
    _fechaLlegadaCtrl = TextEditingController(text: v?.fechaLlegada ?? '');
    _clienteCtrl =
        TextEditingController(text: v?.cliente ?? auth.session?.name ?? '');
    _puestoCtrl = TextEditingController(text: v?.puesto ?? '');
    _valorCtrl = TextEditingController(
      text: v != null ? v.valor.toStringAsFixed(0) : '',
    );
    _usuarioIdCtrl = TextEditingController(
      text: v?.usuarioId ?? auth.session?.userId ?? '',
    );
  }

  @override
  void dispose() {
    _aerolineaCtrl.dispose();
    _numeroCtrl.dispose();
    _estadoCtrl.dispose();
    _avionCtrl.dispose();
    _pilotoCtrl.dispose();
    _agenciaCtrl.dispose();
    _origenCtrl.dispose();
    _destinoCtrl.dispose();
    _fechaCompraCtrl.dispose();
    _fechaSalidaCtrl.dispose();
    _fechaLlegadaCtrl.dispose();
    _clienteCtrl.dispose();
    _puestoCtrl.dispose();
    _valorCtrl.dispose();
    _usuarioIdCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime(TextEditingController controller) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (!mounted) return;

    final combined = DateTime(
      date.year,
      date.month,
      date.day,
      time?.hour ?? 0,
      time?.minute ?? 0,
    );
    controller.text = AppFormatters.formatDateTimeForApi(combined);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final valor = double.parse(_valorCtrl.text.trim().replaceAll(',', '.'));
    final payload = VueloPayload(
      fechaCompra: _fechaCompraCtrl.text,
      fechaSalida: _fechaSalidaCtrl.text,
      fechaLlegada: _fechaLlegadaCtrl.text,
      agenciaViajes: _agenciaCtrl.text,
      aerolinea: _aerolineaCtrl.text,
      numero: _numeroCtrl.text,
      estado: _estadoCtrl.text,
      valor: valor,
      cliente: _clienteCtrl.text,
      puesto: _puestoCtrl.text,
      avion: _avionCtrl.text,
      aereopuertoSalida: _origenCtrl.text,
      aereopuertoLlegada: _destinoCtrl.text,
      piloto: _pilotoCtrl.text,
      usuarioId: _usuarioIdCtrl.text,
    );

    final provider = context.read<VuelosProvider>();
    final VueloModel? saved = widget.isEditing
        ? await provider.updateVuelo(widget.existingVuelo!.id, payload)
        : await provider.createVuelo(payload);

    if (!mounted) return;
    if (saved != null) {
      Navigator.of(context).pop(saved);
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
    final users = context.watch<UsersProvider>().allUsers;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Editar vuelo' : 'Nuevo vuelo'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _FormSection(
                    title: 'Información de vuelo',
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _aerolineaCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Aerolínea',
                                hintText: 'Ej. Avianca',
                              ),
                              validator: (v) => AppValidators.requiredField(
                                v,
                                'La aerolínea',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _numeroCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Número de vuelo',
                                hintText: 'Ej. AV8520',
                              ),
                              validator: (v) => AppValidators.requiredField(
                                v,
                                'El número',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue:
                            _presetEstados.contains(_estadoCtrl.text.trim())
                                ? _estadoCtrl.text.trim()
                                : null,
                        decoration: const InputDecoration(
                          labelText: 'Estado del vuelo',
                        ),
                        items: _presetEstados
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) _estadoCtrl.text = val;
                        },
                        validator: (_) => AppValidators.requiredField(
                          _estadoCtrl.text,
                          'El estado',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _avionCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Avión',
                                hintText: 'Ej. Airbus A320',
                              ),
                              validator: (v) =>
                                  AppValidators.requiredField(v, 'El avión'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _pilotoCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Piloto',
                                hintText: 'Ej. Cap. Carlos Ramírez',
                              ),
                              validator: (v) =>
                                  AppValidators.requiredField(v, 'El piloto'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _agenciaCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Agencia de viajes',
                          hintText: 'Ej. Despegar',
                        ),
                        validator: (v) =>
                            AppValidators.requiredField(v, 'La agencia'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _FormSection(
                    title: 'Ruta y horarios',
                    children: [
                      TextFormField(
                        controller: _origenCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Aeropuerto de salida',
                          hintText: 'Ej. El Dorado (BOG)',
                          prefixIcon: Icon(Icons.flight_takeoff),
                        ),
                        validator: (v) => AppValidators.requiredField(
                          v,
                          'El aeropuerto de salida',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _destinoCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Aeropuerto de llegada',
                          hintText: 'Ej. Rafael Núñez (CTG)',
                          prefixIcon: Icon(Icons.flight_land),
                        ),
                        validator: (v) => AppValidators.requiredField(
                          v,
                          'El aeropuerto de llegada',
                        ),
                      ),
                      const SizedBox(height: 12),
                      _DateTimeField(
                        controller: _fechaSalidaCtrl,
                        label: 'Fecha y hora de salida',
                        onPick: () => _pickDateTime(_fechaSalidaCtrl),
                      ),
                      const SizedBox(height: 12),
                      _DateTimeField(
                        controller: _fechaLlegadaCtrl,
                        label: 'Fecha y hora de llegada',
                        onPick: () => _pickDateTime(_fechaLlegadaCtrl),
                      ),
                      const SizedBox(height: 12),
                      _DateTimeField(
                        controller: _fechaCompraCtrl,
                        label: 'Fecha de compra',
                        onPick: () => _pickDateTime(_fechaCompraCtrl),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _FormSection(
                    title: 'Pasajero, tarifa y usuario asociado',
                    children: [
                      TextFormField(
                        controller: _clienteCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del cliente / pasajero',
                        ),
                        validator: (v) =>
                            AppValidators.requiredField(v, 'El cliente'),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _puestoCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Asiento / Puesto',
                                hintText: 'Ej. 12A',
                              ),
                              validator: (v) =>
                                  AppValidators.requiredField(v, 'El puesto'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _valorCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Valor (\$)',
                                hintText: '450000',
                              ),
                              validator: (v) =>
                                  AppValidators.nonNegativeDouble(
                                v,
                                'El valor',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (users.isNotEmpty)
                        DropdownButtonFormField<String>(
                          initialValue: users.any(
                            (u) => u.id == _usuarioIdCtrl.text.trim(),
                          )
                              ? _usuarioIdCtrl.text.trim()
                              : null,
                          decoration: const InputDecoration(
                            labelText: 'Seleccionar usuario registrado',
                            prefixIcon: Icon(Icons.person_search_outlined),
                          ),
                          items: users
                              .map(
                                (u) => DropdownMenuItem(
                                  value: u.id,
                                  child: Text('${u.name} (${u.email})'),
                                ),
                              )
                              .toList(),
                          onChanged: (id) {
                            if (id != null) {
                              setState(() => _usuarioIdCtrl.text = id);
                            }
                          },
                        ),
                      if (users.isNotEmpty) const SizedBox(height: 12),
                      TextFormField(
                        controller: _usuarioIdCtrl,
                        decoration: const InputDecoration(
                          labelText: 'ID del usuario (usuarioId)',
                          hintText: 'UUID del usuario existente en la API',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        validator: (v) => AppValidators.requiredField(
                          v,
                          'El ID de usuario',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: isSubmitting ? null : _submit,
                    child: isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            widget.isEditing
                                ? 'Guardar cambios'
                                : 'Crear vuelo',
                          ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FormSection extends StatelessWidget {
  const _FormSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppTheme.navyPrimary,
              ),
            ),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _DateTimeField extends StatelessWidget {
  const _DateTimeField({
    required this.controller,
    required this.label,
    required this.onPick,
  });

  final TextEditingController controller;
  final String label;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: 'yyyy-MM-dd HH:mm:ss',
        suffixIcon: IconButton(
          tooltip: 'Elegir fecha y hora',
          onPressed: onPick,
          icon: const Icon(Icons.calendar_today_outlined),
        ),
      ),
      validator: (v) => AppValidators.requiredField(v, label),
    );
  }
}
