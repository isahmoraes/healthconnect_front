import 'package:flutter/material.dart';

import 'package:healthconnect_front/appointments/controllers/appointment_controller.dart';
import 'package:healthconnect_front/appointments/model/appointments.dart';
import 'package:healthconnect_front/doctors/model/doctor.dart';
import 'package:healthconnect_front/patient/model/patient.dart';

import 'package:collection/collection.dart'; // Para firstWhereOrNull, se quiser

class AppointmentForm extends StatefulWidget {
  final VoidCallback onClose;
  final List<Patient> patients;
  final List<Doctor> doctors;

  const AppointmentForm({
    super.key,
    required this.onClose,
    required this.patients,
    required this.doctors,
  });

  @override
  State<AppointmentForm> createState() => _AppointmentFormState();
}

class _AppointmentFormState extends State<AppointmentForm> {
  final _formKey = GlobalKey<FormState>();

  Patient? selectedPatient;
  Doctor? selectedDoctor;

  final dateController = TextEditingController();
  final timeController = TextEditingController();
  final notesController = TextEditingController();

  final _controller = AppointmentsController();

  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    if (widget.patients.isNotEmpty) {
      selectedPatient = widget.patients.first;
    }

    if (widget.doctors.isNotEmpty) {
      selectedDoctor = widget.doctors.first;
    }
  }

  Future<void> saveAppointment() async {
    setState(() => isLoading = true);

    try {
      final appointment = Appointments(
        patientId: selectedPatient!.id!,
        doctorId: selectedDoctor!.id!,
        date: dateController.text,
        time: timeController.text,
        status: "pendente",
        isRecurrence: false,
      );
      print(appointment);
      await _controller.create(appointment);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Agendamento criado com sucesso!"),
          backgroundColor: Colors.green,
        ),
      );

      widget.onClose();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erro ao salvar: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => isLoading = false);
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
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Novo Agendamento",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
                  final width = isWide
                      ? (constraints.maxWidth / 2) - 16
                      : constraints.maxWidth;

                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      SizedBox(
                        width: width,
                        child: DropdownButtonFormField<Patient>(
                          value: selectedPatient,
                          items: widget.patients
                              .map(
                                (p) => DropdownMenuItem(
                                  value: p,
                                  child: Text(p.name ?? ""),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => selectedPatient = v),
                          validator: (v) =>
                              v == null ? "Selecione um paciente" : null,
                        ),
                      ),

                      SizedBox(
                        width: width,
                        child: DropdownButtonFormField<Doctor>(
                          decoration: _inputDecoration("Selecione um médico"),
                          value: widget.doctors.firstWhereOrNull(
                            (d) => d.id == selectedDoctor?.id,
                          ),
                          validator: (v) =>
                              v == null ? "Selecione um médico" : null,
                          items: widget.doctors.map((d) {
                            return DropdownMenuItem<Doctor>(
                              value: d,
                              child: Text(
                                "${d.name} - ${d.specialty?.name ?? ""}",
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => selectedDoctor = value);
                          },
                        ),
                      ),

                      SizedBox(
                        width: width,
                        child: TextFormField(
                          controller: dateController,
                          readOnly: true,
                          validator: (v) => v == null || v.isEmpty
                              ? "Selecione a data"
                              : null,
                          decoration: _inputDecoration("Data").copyWith(
                            suffixIcon: const Icon(Icons.calendar_month),
                          ),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100),
                            );

                            if (picked != null) {
                              dateController.text = picked
                                  .toIso8601String()
                                  .split("T")[0];
                              setState(() {});
                            }
                          },
                        ),
                      ),

                      SizedBox(
                        width: width,
                        child: TextFormField(
                          controller: timeController,
                          readOnly: true,
                          validator: (v) => v == null || v.isEmpty
                              ? "Selecione a hora"
                              : null,
                          decoration: _inputDecoration(
                            "Hora",
                          ).copyWith(suffixIcon: const Icon(Icons.access_time)),
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.now(),
                            );

                            if (picked != null) {
                              timeController.text = picked.format(context);
                              setState(() {});
                            }
                          },
                        ),
                      ),

                      SizedBox(
                        width: constraints.maxWidth,
                        child: TextFormField(
                          controller: notesController,
                          maxLines: 2,
                          decoration: _inputDecoration("Observações"),
                        ),
                      ),

                      SizedBox(
                        width: constraints.maxWidth,
                        child: Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: isLoading ? null : saveAppointment,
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
                                child: isLoading
                                    ? const CircularProgressIndicator(
                                        color: Colors.white,
                                      )
                                    : const Text(
                                        "Salvar Agendamento",
                                        style: TextStyle(color: Colors.white),
                                      ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: widget.onClose,
                                child: const Text("Cancelar"),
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
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    );
  }
}
