import 'package:flutter/foundation.dart';

import '../../core/network/api_exception.dart';
import '../../data/models/vuelo_model.dart';
import '../../data/services/vuelo_service.dart';

class VuelosProvider extends ChangeNotifier {
  VuelosProvider(this._vueloService);

  final VueloService _vueloService;

  List<VueloModel> _vuelos = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _selectedStatus = 'TODOS';
  bool _onlyMine = false;

  List<VueloModel> get allVuelos => _vuelos;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedStatus => _selectedStatus;
  bool get onlyMine => _onlyMine;

  List<String> get availableStatuses {
    final statuses = <String>{'TODOS'};
    for (final v in _vuelos) {
      final s = v.estado.trim().toUpperCase();
      if (s.isNotEmpty) statuses.add(s);
    }
    return statuses.toList();
  }

  List<VueloModel> get filteredVuelos {
    final query = _searchQuery.trim().toLowerCase();
    return _vuelos.where((vuelo) {
      if (_selectedStatus != 'TODOS' &&
          vuelo.estado.trim().toUpperCase() != _selectedStatus) {
        return false;
      }
      if (query.isEmpty) return true;
      return vuelo.numero.toLowerCase().contains(query) ||
          vuelo.aerolinea.toLowerCase().contains(query) ||
          vuelo.cliente.toLowerCase().contains(query) ||
          vuelo.aereopuertoSalida.toLowerCase().contains(query) ||
          vuelo.aereopuertoLlegada.toLowerCase().contains(query) ||
          vuelo.agenciaViajes.toLowerCase().contains(query);
    }).toList();
  }

  int get confirmedCount => _vuelos
      .where((v) => v.estado.trim().toUpperCase().contains('CONFIRM'))
      .length;

  double get totalRevenue =>
      _vuelos.fold(0.0, (sum, item) => sum + item.valor);

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setSelectedStatus(String status) {
    _selectedStatus = status;
    notifyListeners();
  }

  Future<void> setOnlyMine(bool value, {String? usuarioId}) async {
    _onlyMine = value;
    await loadVuelos(usuarioId: value ? usuarioId : null);
  }

  Future<void> loadVuelos({String? usuarioId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_onlyMine && usuarioId != null && usuarioId.isNotEmpty) {
        _vuelos = await _vueloService.getByUsuarioId(usuarioId);
      } else {
        _vuelos = await _vueloService.getAll();
      }
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'No se pudieron cargar los vuelos.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<VueloModel?> createVuelo(VueloPayload payload) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _vueloService.create(payload);
      _vuelos = [created, ..._vuelos];
      return created;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'No se pudo crear el vuelo.';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<VueloModel?> updateVuelo(String id, VueloPayload payload) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _vueloService.update(id, payload);
      _vuelos = [
        for (final v in _vuelos)
          if (v.id == id) updated else v,
      ];
      return updated;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'No se pudo actualizar el vuelo.';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> deleteVuelo(String id) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _vueloService.delete(id);
      _vuelos = _vuelos.where((v) => v.id != id).toList();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo eliminar el vuelo.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void reset() {
    _vuelos = [];
    _searchQuery = '';
    _selectedStatus = 'TODOS';
    _onlyMine = false;
    _errorMessage = null;
    notifyListeners();
  }
}
