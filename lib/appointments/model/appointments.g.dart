// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointments.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Appointments _$AppointmentsFromJson(Map<String, dynamic> json) => Appointments(
  id: (json['id'] as num?)?.toInt(),
  patientId: (json['patient_id'] as num?)?.toInt(),
  doctorId: (json['doctor_id'] as num?)?.toInt(),
  date: json['date'] as String?,
  time: json['time'] as String?,
  status: json['status'] as String?,
  isRecurrence: json['is_recurrence'] as bool?,
  patient: json['patient'] == null
      ? null
      : Patient.fromJson(json['patient'] as Map<String, dynamic>),
  doctor: json['doctor'] == null
      ? null
      : Doctor.fromJson(json['doctor'] as Map<String, dynamic>),
);

Map<String, dynamic> _$AppointmentsToJson(Appointments instance) =>
    <String, dynamic>{
      'id': instance.id,
      'patient_id': instance.patientId,
      'doctor_id': instance.doctorId,
      'date': instance.date,
      'time': instance.time,
      'status': instance.status,
      'is_recurrence': instance.isRecurrence,
      'patient': instance.patient,
      'doctor': instance.doctor,
    };
