
import 'package:json_annotation/json_annotation.dart';
part 'patient.g.dart';
@JsonSerializable()
class Patient {


@JsonKey(name: 'id')
int? id;
@JsonKey(name: 'name')
String? name;
@JsonKey(name: 'email')
String? email;
@JsonKey(name: 'phone')
String? phone;
@JsonKey(name: 'address')
String? address;
@JsonKey(name: 'age')
int? age;
@JsonKey(name: 'gender')
String? gender;

@JsonKey(name:'cpf')
String? cpf;

Patient({
this.id,
this.name,
this.email,
this.phone,
this.address,
this.age,
this.gender,
this.cpf
});

factory Patient.fromJson(Map<String, dynamic> json) => _$PatientFromJson(json);
Map<String, dynamic> toJson() => _$PatientToJson(this);
}