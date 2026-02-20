// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'medical_record_service.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MedicalRecordService _$MedicalRecordServiceFromJson(
        Map<String, dynamic> json) =>
    MedicalRecordService(
      id: (json['id'] as num).toInt(),
      clinicService: ClinicService.fromJson(
          json['clinic_service'] as Map<String, dynamic>),
      qty: (json['qty'] as num).toInt(),
    );

Map<String, dynamic> _$MedicalRecordServiceToJson(
        MedicalRecordService instance) =>
    <String, dynamic>{
      'id': instance.id,
      'clinic_service': instance.clinicService,
      'qty': instance.qty,
    };
