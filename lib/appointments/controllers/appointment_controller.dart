import 'package:healthconnect_front/appointments/model/appointments.dart';
import 'package:healthconnect_front/appointments/service/appointments_service.dart';
import 'package:healthconnect_front/doctors/model/doctor.dart';
import 'package:healthconnect_front/patient/model/patient.dart';

class AppointmentsController {
  final AppointmentsService _service = AppointmentsService();

  List<Appointments> appointments = [];
  Appointments? selected;

  

  bool isLoading = false;
  String? error;

  Future<void> loadAppointments() async {
    try {
      isLoading = true;
      error = null;

      appointments = await _service.list();
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
    }
  }

  Future<void> loadAppointmentById(int id) async {
    try {
      isLoading = true;
      error = null;

      selected = await _service.getById(id);
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
    }
  }

  Future<bool> create(Appointments data) async {
    try {
      isLoading = true;
      error = null;

      await _service.create(data);
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      isLoading = false;
    }
  }

  Future<bool> update(int id, Appointments data) async {
    try {
      isLoading = true;
      error = null;

      await _service.update(id, data);
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      isLoading = false;
    }
  }

  Future<bool> delete(int id) async {
    try {
      isLoading = true;
      error = null;

      return await _service.delete(id);
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      isLoading = false;
    }
  }




}
