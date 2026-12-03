class VueloModel {
  const VueloModel({
    required this.id,
    required this.fechaCompra,
    required this.fechaSalida,
    required this.fechaLlegada,
    required this.agenciaViajes,
    required this.aerolinea,
    required this.numero,
    required this.estado,
    required this.valor,
    required this.cliente,
    required this.puesto,
    required this.avion,
    required this.aereopuertoSalida,
    required this.aereopuertoLlegada,
    required this.piloto,
    required this.usuarioId,
  });

  final String id;
  final String fechaCompra;
  final String fechaSalida;
  final String fechaLlegada;
  final String agenciaViajes;
  final String aerolinea;
  final String numero;
  final String estado;
  final double valor;
  final String cliente;
  final String puesto;
  final String avion;
  final String aereopuertoSalida;
  final String aereopuertoLlegada;
  final String piloto;
  final String usuarioId;

  factory VueloModel.fromJson(Map<String, dynamic> json) {
    return VueloModel(
      id: json['id']?.toString() ?? '',
      fechaCompra: json['fechaCompra']?.toString() ?? '',
      fechaSalida: json['fechaSalida']?.toString() ?? '',
      fechaLlegada: json['fechaLlegada']?.toString() ?? '',
      agenciaViajes: json['agenciaViajes']?.toString() ?? '',
      aerolinea: json['aerolinea']?.toString() ?? '',
      numero: json['numero']?.toString() ?? '',
      estado: json['estado']?.toString() ?? '',
      valor: (json['valor'] as num?)?.toDouble() ?? 0.0,
      cliente: json['cliente']?.toString() ?? '',
      puesto: json['puesto']?.toString() ?? '',
      avion: json['avion']?.toString() ?? '',
      aereopuertoSalida: json['aereopuertoSalida']?.toString() ?? '',
      aereopuertoLlegada: json['aereopuertoLlegada']?.toString() ?? '',
      piloto: json['piloto']?.toString() ?? '',
      usuarioId: json['usuarioId']?.toString() ?? '',
    );
  }
}

class VueloPayload {
  const VueloPayload({
    this.id,
    required this.fechaCompra,
    required this.fechaSalida,
    required this.fechaLlegada,
    required this.agenciaViajes,
    required this.aerolinea,
    required this.numero,
    required this.estado,
    required this.valor,
    required this.cliente,
    required this.puesto,
    required this.avion,
    required this.aereopuertoSalida,
    required this.aereopuertoLlegada,
    required this.piloto,
    required this.usuarioId,
  });

  final String? id;
  final String fechaCompra;
  final String fechaSalida;
  final String fechaLlegada;
  final String agenciaViajes;
  final String aerolinea;
  final String numero;
  final String estado;
  final double valor;
  final String cliente;
  final String puesto;
  final String avion;
  final String aereopuertoSalida;
  final String aereopuertoLlegada;
  final String piloto;
  final String usuarioId;

  Map<String, dynamic> toJson({bool includeId = false}) {
    final map = <String, dynamic>{
      'fechaCompra': fechaCompra.trim(),
      'fechaSalida': fechaSalida.trim(),
      'fechaLlegada': fechaLlegada.trim(),
      'agenciaViajes': agenciaViajes.trim(),
      'aerolinea': aerolinea.trim(),
      'numero': numero.trim(),
      'estado': estado.trim(),
      'valor': valor,
      'cliente': cliente.trim(),
      'puesto': puesto.trim(),
      'avion': avion.trim(),
      'aereopuertoSalida': aereopuertoSalida.trim(),
      'aereopuertoLlegada': aereopuertoLlegada.trim(),
      'piloto': piloto.trim(),
      'usuarioId': usuarioId.trim(),
    };
    if (includeId && id != null && id!.trim().isNotEmpty) {
      map['id'] = id!.trim();
    }
    return map;
  }
}
