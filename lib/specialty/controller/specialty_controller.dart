import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:healthconnect_front/specialty/model/specialty.dart';

class SpecialtyController extends GetxController {
  final specialties = <Specialty>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();

  final String baseUrl = "https://healthconect-back.onrender.com/specialties";

  @override
  void onInit() {
    super.onInit();
    fetchSpecialties();
  }

Future<List<Specialty>> fetchSpecialties() async {
  try {
    isLoading.value = true;

    final response = await http.get(Uri.parse("$baseUrl/all/"));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => Specialty.fromJson(e)).toList();
    } else {
      throw Exception("Erro ao carregar especialidades");
    }
  } catch (e) {
    errorMessage.value = e.toString();
    rethrow; 
  } finally {
    isLoading.value = false;
  }
}


  Future<void> createSpecialty(Specialty specialty) async {
    try {
      isLoading.value = true;

      final response = await http.post(
        Uri.parse("$baseUrl/create/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(specialty.toJson()),
      );

      if (response.statusCode == 201) {
        specialties.add(Specialty.fromJson(jsonDecode(response.body)));
      } else {
        throw Exception("Erro ao criar especialidade");
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateSpecialty(Specialty specialty) async {
    try {
      isLoading.value = true;

      final response = await http.put(
        Uri.parse("$baseUrl/update_by_id/${specialty.id}"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(specialty.toJson()),
      );

      if (response.statusCode == 200) {
        final updatedSpecialty = Specialty.fromJson(jsonDecode(response.body));

        final index = specialties.indexWhere(
          (s) => s.id == updatedSpecialty.id,
        );
        if (index != -1) {
          specialties[index] = updatedSpecialty;
        }
      } else {
        throw Exception("Erro ao atualizar especialidade");
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteSpecialty(int id) async {
    try {
      isLoading.value = true;

      final response = await http.delete(Uri.parse("$baseUrl/delete/$id"));

      if (response.statusCode == 200) {
        specialties.removeWhere((s) => s.id == id);
      } else {
        throw Exception("Erro ao deletar especialidade");
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
