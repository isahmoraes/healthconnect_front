import 'dart:convert';
import 'package:get/get.dart';
import 'package:healthconnect_front/specialty/controller/specialty_controller.dart';
import 'package:healthconnect_front/specialty/model/specialty.dart';
import 'package:http/http.dart' as http;
import 'package:healthconnect_front/doctors/model/doctor.dart';

class DoctorsController extends GetxController {
  final doctors = <Doctor>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();

  List<Specialty> specialties = [];

  final String baseUrl = "https://healthconect-back.onrender.com/doctors";

  @override
  void onInit() {
    super.onInit();
    fetchDoctors();
  }

  Future<void> fetchDoctors() async {
    try {
      isLoading.value = true;

      final response = await http.get(Uri.parse("$baseUrl/all/"));

      if (response.statusCode == 200) {
        List<dynamic> jsonList = json.decode(response.body);
        doctors.assignAll(jsonList.map((e) => Doctor.fromJson(e)).toList());
        errorMessage.value = null;
      } else {
        throw Exception("Erro ao carregar médicos");
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createDoctor(Doctor doctor) async {
    try {
      isLoading.value = true;

      final response = await http.post(
        Uri.parse("$baseUrl/create/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(doctor.toJson()),
      );

      if (response.statusCode == 201) {
        doctors.add(Doctor.fromJson(jsonDecode(response.body)));
      } else {
        throw Exception("Erro ao criar médico");
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }


  

  Future<void> updateDoctor(Doctor doctor) async {
    try {
      isLoading.value = true;
      final id = doctor.id!;
      final response = await http.put(
        Uri.parse("$baseUrl/update_by_id/${id}"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(doctor.toJson()),
      );

      if (response.statusCode == 200) {
        final updatedDoctor = Doctor.fromJson(jsonDecode(response.body));

        final index = doctors.indexWhere((d) => d.id == updatedDoctor.id);
        if (index != -1) {
          doctors[index] = updatedDoctor;
        }
      } else {
        throw Exception("Erro ao atualizar médico");
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteDoctor(int id) async {
    try {
      isLoading.value = true;

      final response = await http.delete(Uri.parse("$baseUrl/delete/$id"));

      if (response.statusCode == 200) {
        doctors.removeWhere((d) => d.id == id);
      } else {
        throw Exception("Erro ao deletar médico");
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> loadSpecialties() async {
    try {
      isLoading.value = true;
      specialties = await SpecialtyController().fetchSpecialties();
      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
