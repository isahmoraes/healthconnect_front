import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:healthconnect_front/patient/controller/patient_controller.dart';

import 'package:healthconnect_front/patient/model/patient.dart';
import 'package:healthconnect_front/widget_menu.dart';

import 'patient_form.dart';

class PatientsPage extends StatefulWidget {
  const PatientsPage({super.key});

  @override
  State<PatientsPage> createState() => _PatientsPageState();
}

class _PatientsPageState extends State<PatientsPage> {
  final controller = Get.put(PatientController());
  String searchTerm = "";

  @override
  void initState() {
    super.initState();
    controller.loadPatients();
  }

  List<Patient> get filteredPatients {
    return controller.patients.where((p) {
      final name = p.name?.toLowerCase() ?? "";
      final email = p.email?.toLowerCase() ?? "";
      return name.contains(searchTerm.toLowerCase()) ||
          email.contains(searchTerm.toLowerCase());
    }).toList();
  }

  void openNewPatientSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return PatientForm(
          onClose: () => Navigator.pop(context),
          onSave: (patient) async {
            await controller.createPatient(patient);
            Navigator.pop(context);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.error != null) {
            return Center(
              child: Text(
                controller.error!,
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          return Column(
            children: [
          
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Pacientes",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text("Gerenciar pacientes"),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: openNewPatientSheet,
                    icon: const Icon(Icons.add),
                    label: const Text("Novo Paciente"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromARGB(255, 55, 201, 130),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              TextField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: "Buscar paciente por nome ou email...",
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() => searchTerm = value),
              ),

              const SizedBox(height: 16),

              Expanded(
                child: filteredPatients.isEmpty
                    ? Center(
                        child: Text(
                          "Nenhum paciente encontrado",
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredPatients.length,
                        itemBuilder: (context, index) {
                          final p = filteredPatients[index];

                          return Card(
                            elevation: 3,
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: ListTile(
                              title: Text(
                                p.name ?? "",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(p.email ?? ""),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () =>
                                    controller.deletePatient(p.id!),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
