import 'package:flutter/material.dart';
import 'package:healthconnect_front/patient/model/patient.dart';

class PatientForm extends StatefulWidget {
  final VoidCallback onClose;
  final Function(Patient) onSave;

  const PatientForm({super.key, required this.onClose, required this.onSave});

  @override
  State<PatientForm> createState() => _PatientFormState();
}

class _PatientFormState extends State<PatientForm> {
  final _formKey = GlobalKey<FormState>();

  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final ageCtrl = TextEditingController();
  final genderCtrl = TextEditingController();
  final cpfCtrl = TextEditingController();

  bool _validateCpf(String cpf) {
    cpf = cpf.replaceAll(RegExp(r'[^0-9]'), "");

    if (cpf.length != 11) return false;
    if (RegExp(r'^(\d)\1*$').hasMatch(cpf)) return false;

    List<int> digits = cpf.split('').map(int.parse).toList();

    int calcDigit(int factor) {
      int sum = 0;
      for (int i = 0; i < factor - 1; i++) {
        sum += digits[i] * (factor - i);
      }
      int mod = sum % 11;
      return mod < 2 ? 0 : 11 - mod;
    }

    int d1 = calcDigit(10);
    int d2 = calcDigit(11);

    return digits[9] == d1 && digits[10] == d2;
  }

  bool _validateEmail(String email) {
    return RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$').hasMatch(email);
  }

  bool _validatePhone(String phone) {
    return RegExp(r'^\(?\d{2}\)? ?9?\d{4}-?\d{4}$').hasMatch(phone);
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
                    "Novo Paciente",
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
                  double w = isWide
                      ? (constraints.maxWidth / 2) - 16
                      : constraints.maxWidth;

                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      SizedBox(
                        width: w,
                        child: TextFormField(
                          controller: nameCtrl,
                          decoration: _inputDecoration("Nome completo"),
                          validator: (v) => (v == null || v.isEmpty)
                              ? "Informe o nome"
                              : null,
                        ),
                      ),

                      SizedBox(
                        width: w,
                        child: TextFormField(
                          controller: cpfCtrl,
                          decoration: _inputDecoration("CPF"),
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v!.isEmpty) return "Informe o CPF";
                            if (!_validateCpf(v)) return "CPF inválido";
                            return null;
                          },
                        ),
                      ),

                      SizedBox(
                        width: w,
                        child: TextFormField(
                          controller: emailCtrl,
                          decoration: _inputDecoration("Email"),
                          validator: (v) {
                            if (v!.isEmpty) return "Informe o email";
                            if (!_validateEmail(v)) return "Email inválido";
                            return null;
                          },
                        ),
                      ),

                      SizedBox(
                        width: w,
                        child: TextFormField(
                          controller: phoneCtrl,
                          decoration: _inputDecoration("Telefone"),
                          validator: (v) {
                            if (v!.isEmpty) return "Informe o telefone";
                            if (!_validatePhone(v)) {
                              return "Telefone inválido (ex: 11 99999-8888)";
                            }
                            return null;
                          },
                        ),
                      ),

                      SizedBox(
                        width: constraints.maxWidth,
                        child: TextFormField(
                          controller: addressCtrl,
                          decoration: _inputDecoration("Endereço"),
                        ),
                      ),

                      SizedBox(
                        width: w,
                        child: TextFormField(
                          controller: ageCtrl,
                          keyboardType: TextInputType.number,
                          decoration: _inputDecoration("Idade"),
                        ),
                      ),

                      // Gênero
                      SizedBox(
                        width: w,
                        child: DropdownButtonFormField<String>(
                          decoration: _inputDecoration("Gênero"),
                          value: null,
                          items: const [
                            DropdownMenuItem(
                              value: "Masculino",
                              child: Text("Masculino"),
                            ),
                            DropdownMenuItem(
                              value: "Feminino",
                              child: Text("Feminino"),
                            ),
                            DropdownMenuItem(
                              value: "Outro",
                              child: Text("Outro"),
                            ),
                          ],
                          onChanged: (v) => genderCtrl.text = v ?? "",
                        ),
                      ),

                      const SizedBox(height: 8),

                      SizedBox(
                        width: constraints.maxWidth,
                        child: Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  if (_formKey.currentState!.validate()) {
                                    widget.onSave(
                                      Patient(
                                        name: nameCtrl.text,
                                        cpf: cpfCtrl.text,
                                        email: emailCtrl.text,
                                        phone: phoneCtrl.text,
                                        address: addressCtrl.text,
                                        age: int.tryParse(ageCtrl.text),
                                        gender: genderCtrl.text,
                                      ),
                                    );
                                  }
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
                                  "Salvar Paciente",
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
