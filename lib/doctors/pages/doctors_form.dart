import 'package:flutter/material.dart';
import 'package:healthconnect_front/doctors/model/doctor.dart';
import 'package:healthconnect_front/specialty/model/specialty.dart';

class DoctorForm extends StatefulWidget {
  final Doctor? doctor;
  final List<Specialty> specialties;
  final void Function(Doctor) onSubmit;
  final VoidCallback onClose;

  const DoctorForm({
    super.key,
    this.doctor,
    required this.specialties,
    required this.onSubmit,
    required this.onClose,
  });

  @override
  State<DoctorForm> createState() => _DoctorFormState();
}

class _DoctorFormState extends State<DoctorForm> {
  late TextEditingController nameController;
  Specialty? selectedSpecialty;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.doctor?.name ?? "");

    if (widget.doctor != null) {
      selectedSpecialty = widget.specialties.firstWhere(
        (s) => s.id == widget.doctor!.specialtyId,
        orElse: () => widget.specialties.first,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.doctor == null
                      ? "Novo Médico"
                      : "Editar Médico",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: widget.onClose,
                ),
              ],
            ),

            const SizedBox(height: 16),

            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 600;

                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
               
               
                    SizedBox(
                      width: isWide
                          ? (constraints.maxWidth / 2) - 16
                          : constraints.maxWidth,
                      child: TextField(
                        controller: nameController,
                        decoration: _inputDecoration("Nome do Médico"),
                      ),
                    ),

                    SizedBox(
                      width: isWide
                          ? (constraints.maxWidth / 2) - 16
                          : constraints.maxWidth,
                      child: DropdownButtonFormField<Specialty>(
                        decoration: _inputDecoration("Especialidade"),
                        value: selectedSpecialty,
                        items: widget.specialties
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text(s.name!),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setState(() => selectedSpecialty = value);
                        },
                      ),
                    ),

                    // Botões Salvar / Cancelar
                    SizedBox(
                      width: constraints.maxWidth,
                      child: Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                if (nameController.text.isEmpty ||
                                    selectedSpecialty == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Preencha todos os campos.",
                                      ),
                                    ),
                                  );
                                  return;
                                }

                                widget.onSubmit(
                                  Doctor(
                                    id: widget.doctor?.id,
                                    name: nameController.text,
                                    specialtyId: selectedSpecialty!.id!,
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                backgroundColor: const Color.fromARGB(
                                  255,
                                  55,
                                  201,
                                  130,
                                ),
                              ),
                              child: const Text(
                                "Salvar Médico",
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: widget.onClose,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              child: const Text(
                                "Cancelar",
                                style: TextStyle(color: Colors.blueGrey),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.deepPurple.shade400),
      ),
    );
  }
}
