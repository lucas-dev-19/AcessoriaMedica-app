import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_strings.dart';
import '../main.dart';
import '../models/patient.dart';

class PatientDetailScreen extends StatelessWidget {
  const PatientDetailScreen({super.key});

  Future<void> _openPdf(BuildContext context, String url) async {
    if (url.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.t(appState, 'pdfUnavailable'))),
      );
      return;
    }

    final uri = Uri.parse(url);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.t(appState, 'cantOpenPdf'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final patient = ModalRoute.of(context)!.settings.arguments as Patient;

    return Scaffold(
      appBar: AppBar(title: Text(patient.paciente)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _line(AppStrings.t(appState, 'patient'), patient.paciente),
            _line(AppStrings.t(appState, 'convenio'), patient.convenio),
            _line(AppStrings.t(appState, 'doctor'), patient.medico),
            _line(
              AppStrings.t(appState, 'responsibleRequest'),
              patient.responsavelDoPedido,
            ),
            _line(AppStrings.t(appState, 'hospital'), patient.hospital),
            _line(AppStrings.t(appState, 'requestDate'), patient.dataDoPedido),
            _line(AppStrings.t(appState, 'received'), patient.recepcionado),
            _line(
              AppStrings.t(appState, 'daysToSurgery'),
              patient.diasParaCirurgia,
            ),
            _line(
              AppStrings.t(appState, 'releaseStatus'),
              patient.statusDeLiberacao,
            ),
            _line(
              AppStrings.t(appState, 'warningStatus'),
              patient.statusDeAviso,
            ),
            _line(
              AppStrings.t(appState, 'surgeryDate'),
              patient.dataDaCirurgia,
            ),
            _line(
              AppStrings.t(appState, 'daysAfterSurgery'),
              patient.diasAposCirurgia,
            ),
            _line(
              AppStrings.t(appState, 'chargeOperatedStatus'),
              patient.statusCobrarOperado,
            ),
            _line(AppStrings.t(appState, 'observation'), patient.observacao),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openPdf(context, patient.pdfUrl),
                icon: const Icon(Icons.picture_as_pdf),
                label: Text(AppStrings.t(appState, 'openPdf')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(value.isEmpty ? '-' : value),
        ],
      ),
    );
  }
}
