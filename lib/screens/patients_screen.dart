import '../widgets/offline_animation.dart';
import 'package:flutter/material.dart';
import '../core/app_routes.dart';
import '../l10n/app_strings.dart';
import '../main.dart';
import '../models/patient.dart';
import '../services/patient_service.dart';

class PatientsScreen extends StatefulWidget {
  const PatientsScreen({super.key});

  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final PatientService _service = PatientService();

  String _query = '';
  late Future<List<Patient>> _futurePatients;
  String _user = '';
  String _filter = 'todos';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final user = (args?['user'] as String?) ?? '';
    final filter = (args?['filter'] as String?) ?? 'todos';

    if (_user != user || _filter != filter) {
      _user = user;
      _filter = filter;
      _futurePatients = _service.getPatientsForUser(_user);
    }
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _query = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _titleForFilter(String filter) {
    switch (filter) {
      case 'liberados':
        return AppStrings.t(appState, 'liberados');
      case 'analise':
        return AppStrings.t(appState, 'analise');
      case 'negativos':
        return AppStrings.t(appState, 'negativos');
      case 'cancelados':
        return AppStrings.t(appState, 'cancelados');
      case 'operados':
        return AppStrings.t(appState, 'operados');
      default:
        return AppStrings.t(appState, 'allPatients');
    }
  }

  Color _filterColor(String filter) {
    switch (filter) {
      case 'liberados':
        return Colors.green;
      case 'analise':
        return Colors.amber;
      case 'cancelados':
        return Colors.grey;
      case 'operados':
        return Colors.black;
      case 'negativos':
        return Colors.red;
      default:
        return const Color(0xFF0F6E7A);
    }
  }

  String _normalize(String text) {
    return text.trim().toUpperCase();
  }

  List<Patient> _applyStatusFilter(List<Patient> all, String filter) {
    switch (filter) {
      case 'liberados':
        return all
            .where((p) => _normalize(p.statusDeLiberacao) == 'LIBERADO')
            .toList();
      case 'analise':
        return all
            .where(
              (p) =>
                  _normalize(p.statusDeLiberacao) == 'EM ANÁLISE' ||
                  _normalize(p.statusDeLiberacao) == 'EM ANALISE',
            )
            .toList();
      case 'negativos':
        return all
            .where((p) => _normalize(p.statusDeLiberacao) == 'NEGATIVO')
            .toList();
      case 'cancelados':
        return all
            .where((p) => _normalize(p.statusDeLiberacao) == 'CANCELADO')
            .toList();
      case 'operados':
        return all
            .where((p) => _normalize(p.statusDeLiberacao) == 'OPERADO')
            .toList();
      default:
        return all;
    }
  }

  List<Patient> _applySearch(List<Patient> list) {
    if (_query.isEmpty) return list;

    return list.where((p) {
      return p.paciente.trim().toLowerCase().contains(_query);
    }).toList();
  }

  Color _statusColor(Patient p) {
    final status = _normalize(p.statusDeLiberacao);

    if (status == 'LIBERADO') return Colors.green;
    if (status == 'EM ANÁLISE' || status == 'EM ANALISE') return Colors.amber;
    if (status == 'CANCELADO') return Colors.grey;
    if (status == 'OPERADO') return Colors.black;
    if (status == 'NEGATIVO') return Colors.red;

    return Colors.orange;
  }

  String _countLabel(String filter, int total) {
    final one = total == 1;

    String key;
    switch (filter) {
      case 'liberados':
        key = one ? 'countReleasedOne' : 'countReleasedMany';
        break;
      case 'analise':
        key = one ? 'countAnalysisOne' : 'countAnalysisMany';
        break;
      case 'negativos':
        key = one ? 'countNegativeOne' : 'countNegativeMany';
        break;
      case 'cancelados':
        key = one ? 'countCanceledOne' : 'countCanceledMany';
        break;
      case 'operados':
        key = one ? 'countOperatedOne' : 'countOperatedMany';
        break;
      default:
        key = one ? 'countAllOne' : 'countAllMany';
        break;
    }

    return AppStrings.t(appState, key).replaceAll('{n}', total.toString());
  }

  String _friendlyError(Object error) {
    final message = error.toString();

    if (message.contains('network_error')) {
      return AppStrings.t(appState, 'networkError');
    }

    if (message.contains('invalid_api_response') ||
        message.contains('invalid_json')) {
      return AppStrings.t(appState, 'invalidApiResponse');
    }

    return AppStrings.t(appState, 'patientsLoadError');
  }

  Future<void> _refresh() async {
    setState(() {
      _futurePatients = _service.getPatientsForUser(_user);
    });

    await _futurePatients;
  }

  @override
  Widget build(BuildContext context) {
    final blockColor = _filterColor(_filter);

    return AnimatedBuilder(
      animation: appState,
      builder: (_, __) {
        return Scaffold(
          appBar: AppBar(title: Text(_titleForFilter(_filter))),
          body: FutureBuilder<List<Patient>>(
            future: _futurePatients,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 12),
                      Text(AppStrings.t(appState, 'loading')),
                    ],
                  ),
                );
              }

              if (snapshot.hasError) {
                final errorText = _friendlyError(snapshot.error!);
                final bool noInternet = snapshot.error.toString().contains(
                  'network_error',
                );

                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (noInternet) const OfflineAnimation(),
                        if (noInternet) const SizedBox(height: 20),
                        Text(
                          errorText,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _refresh,
                          child: Text(AppStrings.t(appState, 'retry')),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final all = snapshot.data ?? [];
              final byStatus = _applyStatusFilter(all, _filter);
              final filtered = _applySearch(byStatus);
              final label = _countLabel(_filter, byStatus.length);

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: AppStrings.t(appState, 'searchPatientHint'),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: _searchController.clear,
                              ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: blockColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: blockColor.withOpacity(0.45),
                          ),
                        ),
                        child: Text(
                          label,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: blockColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: Text(AppStrings.t(appState, 'noneFound')),
                          )
                        : RefreshIndicator(
                            onRefresh: _refresh,
                            child: ListView.separated(
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final patient = filtered[index];
                                final color = _statusColor(patient);

                                return ListTile(
                                  title: Text(patient.paciente),
                                  subtitle: Text(
                                    '${patient.hospital} • ${patient.convenio}',
                                  ),
                                  trailing: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: color.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      patient.statusDeLiberacao,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: color,
                                      ),
                                    ),
                                  ),
                                  onTap: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.patientDetail,
                                    arguments: patient,
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
