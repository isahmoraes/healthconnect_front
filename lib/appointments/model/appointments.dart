
import 'package:healthconnect_front/doctors/model/doctor.dart';
import 'package:healthconnect_front/patient/model/patient.dart';
import 'package:json_annotation/json_annotation.dart';
part 'appointments.g.dart';
@JsonSerializable()
class Appointments {

    @JsonKey(name: 'id')
    int? id;

    @JsonKey(name: 'patient_id')
    int? patientId;

    @JsonKey(name: 'doctor_id')
    int? doctorId;

    @JsonKey(name: 'date')
    String? date;

    @JsonKey(name: 'time')
    String? time;

    @JsonKey(name: 'status')
    String? status;

    @JsonKey(name:'is_recurrence')
    bool? isRecurrence;

    @JsonKey(name: 'patient')
    Patient? patient;

    @JsonKey(name: 'doctor')
    Doctor? doctor;

    Appointments({
        this.id,
        this.patientId,
        this.doctorId,
        this.date,
        this.time,
        this.status,
        this.isRecurrence,
        this.patient,
        this.doctor,
    });

    factory Appointments.fromJson(Map<String, dynamic> json) => _$AppointmentsFromJson(json);

    Map<String, dynamic> toJson() => _$AppointmentsToJson(this);
    
}