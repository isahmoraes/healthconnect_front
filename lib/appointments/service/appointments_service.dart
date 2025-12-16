import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'package:healthconnect_front/appointments/model/appointments.dart';
import 'package:healthconnect_front/doctors/controller/doctor_controller.dart';
import 'package:healthconnect_front/doctors/model/doctor.dart';
import 'package:healthconnect_front/patient/controller/patient_controller.dart';
import 'package:healthconnect_front/patient/model/patient.dart';
import 'package:healthconnect_front/specialty/controller/specialty_controller.dart';
import 'package:healthconnect_front/specialty/model/specialty.dart';
import 'package:http/http.dart' as http;

class AppointmentsService {
  final String baseUrl = "https://healthconect-back.onrender.com/appointments";

  List<Patient> patients = [];
  List<Doctor> doctors = [];
  List<Specialty> specialties = [];

  Future<List<Appointments>> list() async {
    final response = await http.get(Uri.parse("$baseUrl/all/"));

    if (response.statusCode == 200) {
      List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((x) => Appointments.fromJson(x)).toList();
    }

    throw Exception("Erro ao carregar agendamentos");
  }

  Future<Appointments> getById(int id) async {
    final response = await http.get(Uri.parse("$baseUrl/find_by_id/$id"));

    if (response.statusCode == 200) {
      return Appointments.fromJson(json.decode(response.body));
    }

    throw Exception("Agendamento não encontrado");
  }

  Future<Appointments> create(Appointments data) async {
    final response = await http.post(
      Uri.parse("$baseUrl/create/"),
      headers: {"Content-Type": "application/json"},
      body: json.encode(data.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Appointments.fromJson(json.decode(response.body));
    }

    throw Exception("Erro ao criar agendamento");
  }

  Future<Appointments> update(int id, Appointments data) async {
    final response = await http.put(
      Uri.parse("$baseUrl/update_by_id/$id"),
      headers: {"Content-Type": "application/json"},
      body: json.encode(data.toJson()),
    );

    if (response.statusCode == 200) {
      return Appointments.fromJson(json.decode(response.body));
    }

    throw Exception("Erro ao atualizar agendamento");
  }

  Future<bool> delete(int id) async {
    final response = await http.delete(Uri.parse("$baseUrl/delete/$id"));

    if (response.statusCode == 200) {
      return true;
    }

    throw Exception("Erro ao excluir agendamento");
  }

  Future<bool> loadDataForm() async {
    try {
      final patientController = Get.put(PatientController());
      final doctorsController = Get.put(DoctorsController());
      final specialtyController = Get.put(SpecialtyController());

      debugPrint("🔵 Buscando pacientes...");
      patients = await patientController.loadPatients();

      debugPrint("🔵 Buscando médicos...");
      await doctorsController.fetchDoctors();
      doctors = doctorsController.doctors;

      debugPrint("🔵 Buscando especialidades...");

      specialties = await specialtyController.fetchSpecialties();

      debugPrint("✅ Dados carregados");
      return true;
    } catch (e) {
      debugPrint("❌ Erro: $e");
      return false;
    }
  }
}
