import 'package:flutter/material.dart';
import 'package:healthconnect_front/doctors/controller/doctor_controller.dart';
import 'package:healthconnect_front/doctors/pages/doctors_form.dart';
import 'package:healthconnect_front/widget_menu.dart';
import 'package:healthconnect_front/doctors/model/doctor.dart';
import 'package:healthconnect_front/specialty/model/specialty.dart';

import 'package:get/get.dart';

class DoctorsPage extends StatefulWidget {
  const DoctorsPage({super.key});

  @override
  State<DoctorsPage> createState() => _DoctorsPageState();
}

class _DoctorsPageState extends State<DoctorsPage> {
  final DoctorsController controller = Get.put(DoctorsController());

  String searchTerm = "";
  String filterSpecialty = "";
  @override
  void initState() {
    super.initState();
    controller.fetchDoctors();
    controller.loadSpecialties();
  }

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.errorMessage.value != null) {
            return Center(
              child: Text(
                controller.errorMessage.value!,
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          final filteredDoctors = controller.doctors.where((doc) {
            final matchesSearch =
                doc.name?.toLowerCase().contains(searchTerm.toLowerCase()) ==
                true;

            final matchesSpec =
                filterSpecialty.isEmpty ||
                doc.specialty?.name == filterSpecialty;

            return matchesSearch && matchesSpec;
          }).toList();

          return Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Médicos',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text('Gerenciar médicos cadastrados no sistema'),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: openNewDoctorSheet,
                    icon: const Icon(Icons.add),
                    label: const Text('Novo Médico'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromARGB(255, 55, 201, 130),
                      foregroundColor: Colors.white,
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
                        hintText: 'Buscar médico por nome...',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) => setState(() => searchTerm = value),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 1,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: filterSpecialty.isEmpty
                              ? null
                              : filterSpecialty,
                          hint: const Text("Especialidade"),
                          isExpanded: true,
                          items: [
                            const DropdownMenuItem(
                              value: "",
                              child: Text('Todas'),
                            ),
                            ...controller.doctors
                                .map((d) => d.specialty)
                                .where((s) => s != null)
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s!.name,
                                    child: Text(s.name ?? ""),
                                  ),
                                ),
                          ],
                          onChanged: (value) =>
                              setState(() => filterSpecialty = value ?? ""),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Expanded(
                child: filteredDoctors.isEmpty
                    ? Center(
                        child: Text(
                          'Nenhum médico encontrado',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredDoctors.length,
                        itemBuilder: (context, index) {
                          final doc = filteredDoctors[index];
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
                                              doc.name ?? "",
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            if (doc.specialty != null)
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: Colors.blue.shade100,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  doc.specialty!.name!,
                                                  style: TextStyle(
                                                    color: Colors.blue.shade800,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                  Column(
                                    children: [
                                      IconButton(
                                        onPressed: () =>
                                            openEditDoctorSheet(doc),
                                        icon: const Icon(Icons.edit),
                                      ),
                                      IconButton(
                                        onPressed: () =>
                                            controller.deleteDoctor(doc.id!),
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
          );
        }),
      ),
    );
  }

  void openNewDoctorSheet() {
    controller.loadSpecialties();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DoctorForm(
        specialties: controller.specialties,
        onSubmit: (doctor) async {
          await controller.createDoctor(doctor);
          Navigator.pop(context);
        },
        onClose: () => Navigator.pop(context),
      ),
    );
  }

  void openEditDoctorSheet(Doctor doctor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DoctorForm(
        doctor: doctor,

        specialties: controller.specialties.isNotEmpty
            ? controller.specialties
            : [],
        onSubmit: (updated) async {
          if (updated.id == null) {
            debugPrint("Erro: médico atualizado sem ID!");
            return;
          }
          await controller.updateDoctor(updated);
          Navigator.pop(context);
        },
        onClose: () => Navigator.pop(context),
      ),
    );
  }
}
