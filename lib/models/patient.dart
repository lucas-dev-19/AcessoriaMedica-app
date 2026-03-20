class Patient {
  final String id;
  final String paciente;
  final String convenio;
  final String medico;
  final String responsavelDoPedido;
  final String hospital;
  final String dataDoPedido;
  final String recepcionado;
  final String diasParaCirurgia;
  final String statusDeLiberacao;
  final String statusDeAviso;
  final String dataDaCirurgia;
  final String diasAposCirurgia;
  final String statusCobrarOperado;
  final String observacao;
  final String pdfUrl;

  const Patient({
    required this.id,
    required this.paciente,
    required this.convenio,
    required this.medico,
    required this.responsavelDoPedido,
    required this.hospital,
    required this.dataDoPedido,
    required this.recepcionado,
    required this.diasParaCirurgia,
    required this.statusDeLiberacao,
    required this.statusDeAviso,
    required this.dataDaCirurgia,
    required this.diasAposCirurgia,
    required this.statusCobrarOperado,
    required this.observacao,
    required this.pdfUrl,
  });

  factory Patient.fromMap(Map<String, String> m) {
    final paciente = m['PACIENTE']?.trim() ?? '';
    final medico = m['MÉDICO']?.trim() ?? m['MEDICO']?.trim() ?? '';
    final dataCirurgia = m['DATA DA CIRURGIA']?.trim() ?? '';

    return Patient(
      id: '$paciente|$medico|$dataCirurgia',
      paciente: paciente,
      convenio: m['CONVÊNIO']?.trim() ?? m['CONVENIO']?.trim() ?? '',
      medico: medico,
      responsavelDoPedido:
          m['RESPONSÁVEL DO PEDIDO']?.trim() ??
          m['RESPONSAVEL DO PEDIDO']?.trim() ??
          '',
      hospital: m['HOSPITAL']?.trim() ?? '',
      dataDoPedido: m['DATA DO PEDIDO']?.trim() ?? '',
      recepcionado: m['RECEPCIONADO']?.trim() ?? '',
      diasParaCirurgia: m['DIAS PARA A CIRURGIA']?.trim() ?? '',
      statusDeLiberacao:
          m['STATUS DE LIBERAÇÃO']?.trim() ??
          m['STATUS DE LIBERACAO']?.trim() ??
          '',
      statusDeAviso: m['STATUS DE AVISO']?.trim() ?? '',
      dataDaCirurgia: dataCirurgia,
      diasAposCirurgia:
          m['DIAS APÓS A CIRURGIA']?.trim() ??
          m['DIAS APOS A CIRURGIA']?.trim() ??
          '',
      statusCobrarOperado: m['STATUS COBRAR OPERADO']?.trim() ?? '',
      observacao: m['OBSERVAÇÃO']?.trim() ?? m['OBSERVACAO']?.trim() ?? '',
      pdfUrl: m['PDF']?.trim() ?? '',
    );
  }
}
