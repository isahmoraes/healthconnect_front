import 'package:flutter/material.dart';

import 'package:healthconnect_front/appointments/controllers/appointment_controller.dart';
import 'package:healthconnect_front/appointments/model/appointments.dart';
import 'package:healthconnect_front/appointments/pages/appointments_form.dart';
import 'package:healthconnect_front/appointments/service/appointments_service.dart';

import 'package:healthconnect_front/widget_menu.dart';

class AppointmentsPage extends StatefulWidget {
  const AppointmentsPage({super.key});

  @override
  State<AppointmentsPage> createState() => _AppointmentsPageState();
}

class _AppointmentsPageState extends State<AppointmentsPage> {
  final AppointmentsController controller = AppointmentsController();

  String searchTerm = "";
  String filterStatus = "";
  final AppointmentsService _service = AppointmentsService();
  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    await controller.loadAppointments();
    setState(() {});
  }

  List<Appointments> get filteredAppointments {
    return controller.appointments.where((appt) {
      final matchesSearch =
          (appt.patientId.toString().contains(searchTerm)) ||
          (appt.doctorId.toString().contains(searchTerm));

      final matchesStatus = filterStatus.isEmpty || appt.status == filterStatus;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  Color statusColor(String? status) {
    switch (status) {
      case "confirmado":
        return Colors.green.shade100;
      case "pendente":
        return Colors.yellow.shade100;
      case "cancelado":
        return Colors.red.shade100;
      default:
        return Colors.grey.shade100;
    }
  }

  Color statusTextColor(String? status) {
    switch (status) {
      case "confirmado":
        return Colors.green.shade800;
      case "pendente":
        return Colors.yellow.shade800;
      case "cancelado":
        return Colors.red.shade800;
      default:
        return Colors.grey.shade800;
    }
  }

void openNewAppointmentSheet() async {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );

  final success = await _service.loadDataForm();

  Navigator.pop(context); // fecha loading

  if (!success) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Erro ao carregar dados")),
    );
    return;
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.40,
        builder: (_, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            child: Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: AppointmentForm(
                onClose: () async {
                  Navigator.pop(context);
                  await loadData();
                },
                patients: _service.patients,
                doctors: _service.doctors,

              ),
            ),
          );
        },
      );
    },
  );
}


  Future<void> deleteAppointment(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirmar exclusão"),
        content: const Text("Deseja realmente excluir este agendamento?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Excluir"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await controller.delete(id);
    await loadData();
  }

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Agendamentos',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text('Gerenciar agendamentos de pacientes'),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: openNewAppointmentSheet,
                  icon: const Icon(Icons.add),
                  label: const Text('Novo Agendamento'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color.fromARGB(255, 55, 201, 130),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Buscar por ID de paciente ou médico...',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setState(() => searchTerm = value);
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 1,
                  child: DropdownButtonFormField<String>(
                    value: filterStatus.isEmpty ? null : filterStatus,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: "Status",
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: "",
                        child: Text('Todos os status'),
                      ),
                      DropdownMenuItem(
                        value: "confirmado",
                        child: Text('Confirmado'),
                      ),
                      DropdownMenuItem(
                        value: "pendente",
                        child: Text('Pendente'),
                      ),
                      DropdownMenuItem(
                        value: "cancelado",
                        child: Text('Cancelado'),
                      ),
                    ],
                    onChanged: (value) =>
                        setState(() => filterStatus = value ?? ""),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Expanded(
              child: controller.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredAppointments.isEmpty
                  ? Center(
                      child: Text(
                        'Nenhum agendamento encontrado',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredAppointments.length,
                      itemBuilder: (context, index) {
                        final appt = filteredAppointments[index];

                        return Card(
                          elevation: 3,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            "Paciente ID: ${appt.patientId}",
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: statusColor(appt.status),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              appt.status!,
                                              style: TextStyle(
                                                color: statusTextColor(
                                                  appt.status,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.calendar_today,
                                            size: 16,
                                            color: Colors.grey,
                                          ),
                                          const SizedBox(width: 4),
                                          Text("${appt.date}"),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.access_time,
                                            size: 16,
                                            color: Colors.grey,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(appt.time!),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                Column(
                                  children: [
                                    IconButton(
                                      onPressed: () {},
                                      icon: const Icon(Icons.edit),
                                    ),
                                    IconButton(
                                      onPressed: () =>
                                          deleteAppointment(appt.id!),
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
