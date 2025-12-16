import 'package:flutter/material.dart';
import 'package:healthconnect_front/specialty/model/specialty.dart';

class SpecialtyForm extends StatefulWidget {
  final Specialty? specialty;
  final void Function(Specialty) onSubmit;
  final VoidCallback onClose;

  const SpecialtyForm({
    super.key,
    this.specialty,
    required this.onSubmit,
    required this.onClose,
  });

  @override
  State<SpecialtyForm> createState() => _SpecialtyFormState();
}

class _SpecialtyFormState extends State<SpecialtyForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController nameController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.specialty?.name ?? "");
  }

  void submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final specialty = Specialty(
        id: widget.specialty?.id,
        name: nameController.text.trim(),
      );

      widget.onSubmit(specialty);
      widget.onClose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.specialty == null
                      ? "Nova Especialidade"
                      : "Editar Especialidade",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: widget.onClose,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),

            const SizedBox(height: 20),

            TextFormField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Nome da Especialidade",
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) =>
                  (value == null || value.isEmpty) ? "Campo obrigatório" : null,
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 55, 201, 130),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  widget.specialty == null ? "Cadastrar" : "Salvar Alterações",
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
