import 'package:supabase_flutter/supabase_flutter.dart';

class InspectionDataModel {
  final String? id;
  final DateTime? date;
  final String? inspector;
  final String? assetId;
  final String? status;
  final String? notes;
  final String? vendor;
  final String? severity;
  final int? photosCount;

  InspectionDataModel({
    this.id,
    this.date,
    this.inspector,
    this.assetId,
    this.status,
    this.notes,
    this.vendor,
    this.severity,
    this.photosCount,
  });

  // Factory constructor to create an instance from a Map
  factory InspectionDataModel.fromMap(Map<String, dynamic> data) {
    return InspectionDataModel(
      id: data['id'],
      date: data['date'] != null ? DateTime.parse(data['date']) : null,
      inspector: data['inspector'],
      assetId: data['asset_id'],
      status: data['status'],
      notes: data['notes'],
      vendor: data['vendor'],
      severity: data['severity'],
      photosCount: data['photos_count'],
    );
  }

  // Method to convert instance back to a Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date?.toIso8601String(),
      'inspector': inspector,
      'asset_id': assetId,
      'status': status,
      'notes': notes,
      'vendor': vendor,
      'severity': severity,
      'photos_count': photosCount,
    };
  }

  // Create a new inspection entry in the Supabase database
  static Future<void> createInspection(InspectionDataModel inspection) async {
    final response = await Supabase.instance.client
        .from('inspections')
        .insert(inspection.toMap());
    if (response.error != null) {
      throw Exception('Failed to create inspection: ${response.error!.message}');
    }
  }
}
