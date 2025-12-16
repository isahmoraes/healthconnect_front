import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:healthconnect_front/patient/model/patient.dart';

class PatientController {
  final String baseUrl = "https://healthconect-back.onrender.com/patients";

  var patients = <Patient>[].obs;

  Patient? selected;

  var isLoading = false.obs;

  String? error;

  Future<List<Patient>> loadPatients() async {
    try {
      isLoading.value = true;
      error = null;

      final response = await http.get(Uri.parse("$baseUrl/all/"));

      if (response.statusCode == 200) {
        List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((x) => Patient.fromJson(x)).toList();
      } else {
        throw Exception("Erro ao carregar pacientes");
      }
    } catch (e) {
      throw Exception(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadPatientById(int id) async {
    try {
      isLoading.value = true;
      error = null;

      final response = await http.get(Uri.parse("$baseUrl/find_by_id/$id"));

      if (response.statusCode == 200) {
        selected = Patient.fromJson(json.decode(response.body));
      } else {
        throw Exception("Paciente não encontrado");
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> createPatient(Patient patient) async {
    try {
      isLoading.value = true;
      error = null;

      final response = await http.post(
        Uri.parse("$baseUrl/create/"),
        headers: {"Content-Type": "application/json"},
        body: json.encode(patient.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        throw Exception("Erro ao criar paciente");
      }
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updatePatient(int id, Patient patient) async {
    try {
      isLoading.value = true;
      error = null;

      final response = await http.put(
        Uri.parse("$baseUrl/update_by_id/$id"),
        headers: {"Content-Type": "application/json"},
        body: json.encode(patient.toJson()),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception("Erro ao atualizar paciente");
      }
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> deletePatient(int id) async {
    try {
      isLoading.value = true;
      error = null;

      final response = await http.delete(Uri.parse("$baseUrl/delete/$id"));

      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception("Erro ao deletar paciente");
      }
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
