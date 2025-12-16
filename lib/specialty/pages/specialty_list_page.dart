import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:healthconnect_front/specialty/controller/specialty_controller.dart';
import 'package:healthconnect_front/widget_menu.dart';
import 'package:healthconnect_front/specialty/model/specialty.dart';
import 'package:healthconnect_front/specialty/pages/specialty_create_page.dart';

class SpecialtiesPage extends StatefulWidget {
  const SpecialtiesPage({super.key});

  @override
  State<SpecialtiesPage> createState() => _SpecialtiesPageState();
}

class _SpecialtiesPageState extends State<SpecialtiesPage> {
  final controller = SpecialtyController();
  String searchTerm = "";

  @override
  void initState() {
    super.initState();
    controller.fetchSpecialties();
  }

  List<Specialty> get filteredSpecialties {
    return controller.specialties
        .where((s) => s.name!.toLowerCase().contains(searchTerm.toLowerCase()))
        .toList();
  }

  void openSpecialtyForm({Specialty? specialty}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => SpecialtyForm(
        specialty: specialty,
        onClose: () => Navigator.pop(context),
        onSubmit: (newSpecialty) async {
          if (specialty == null) {
            await controller.createSpecialty(newSpecialty);
          } else {
            await controller.updateSpecialty(newSpecialty);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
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

          return Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Especialidades",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Gerenciar especialidades médicas",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: () => openSpecialtyForm(),
                    icon: const Icon(Icons.add),
                    label: const Text("Nova Especialidade"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 55, 201, 130),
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

              const SizedBox(height: 20),

              TextField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: "Buscar especialidade...",
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() => searchTerm = value),
              ),

              const SizedBox(height: 20),

              Expanded(
                child: filteredSpecialties.isEmpty
                    ? const Center(
                        child: Text("Nenhuma especialidade encontrada"),
                      )
                    : GridView.builder(
                        itemCount: filteredSpecialties.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 1,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                              childAspectRatio: 2.2,
                            ),
                        itemBuilder: (context, index) {
                          final specialty = filteredSpecialties[index];

                          return Card(
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          specialty.name ?? "",
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          IconButton(
                                            onPressed: () => openSpecialtyForm(
                                              specialty: specialty,
                                            ),
                                            icon: const Icon(Icons.edit),
                                          ),
                                          IconButton(
                                            onPressed: () async {
                                              await controller.deleteSpecialty(
                                                specialty.id!,
                                              );
                                            },
                                            icon: const Icon(
                                              Icons.delete,
                                              color: Colors.red,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 12),

                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.group,
                                        size: 18,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        "${Random().nextInt(5) + 1} médico(s) nesta especialidade",
                                        style: const TextStyle(
                                          color: Colors.grey,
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
}
