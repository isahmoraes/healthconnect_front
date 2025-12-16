
import 'package:json_annotation/json_annotation.dart';
part 'specialty.g.dart';
@JsonSerializable()
class Specialty {


@JsonKey(name: 'id')
int? id;

@JsonKey(name: 'name')
String? name;


Specialty({this.id,this.name});

factory Specialty.fromJson(Map<String, dynamic> json) => _$SpecialtyFromJson(json);
Map<String, dynamic> toJson() => _$SpecialtyToJson(this);



}