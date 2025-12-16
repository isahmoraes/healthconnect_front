import 'package:healthconnect_front/specialty/model/specialty.dart';
import 'package:json_annotation/json_annotation.dart';
part 'doctor.g.dart';

@JsonSerializable()
class Doctor {
  @JsonKey(name: 'id')
  int? id;

  @JsonKey(name: 'name')
  String? name;

  @JsonKey(name: 'specialty_id')
  int? specialtyId;

  @JsonKey(ignore: true)
  Specialty? specialty;

  Doctor({this.id, this.name, this.specialty, this.specialtyId});

  factory Doctor.fromJson(Map<String, dynamic> json) => _$DoctorFromJson(json);
  Map<String, dynamic> toJson() => _$DoctorToJson(this);
}
