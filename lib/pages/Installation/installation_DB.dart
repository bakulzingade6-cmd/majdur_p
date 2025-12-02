import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:majdur_p/datamodel/install_event_datamodel.dart';
import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';

class InstallationDb extends StatelessWidget {
  final String rawJson;
  const InstallationDb({super.key, required this.rawJson});

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic>? jsonData = _parseJson(rawJson);
    if (jsonData == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Invalid QR Code Data')),
      );
    }

    // Format data for display
    final String installedAtFormatted = _formatInstalledAt(jsonData['installedAt']);
    final String locationFormatted = _formatLocation(jsonData['location']);
    final String photoUrlsFormatted = jsonData['photoUrls'] != null
        ? (jsonData['photoUrls'] as List).join('\n')
        : 'None';

    return Scaffold(
      appBar: AppBar(title: const Text('Verify Installation Data')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDataRow('Client Event ID', jsonData['clientEventId']),
            _buildDataRow('Type', jsonData['type']),
            _buildDataRow('QR ID', jsonData['qrId']),
            _buildDataRow('Asset ID', jsonData['assetId']),
            _buildDataRow('Installer', jsonData['installerId']),
            _buildDataRow('Track Section', jsonData['trackSection']),
            _buildDataRow('Installed At', installedAtFormatted),
            _buildDataRow('Location', locationFormatted),
            _buildDataRow('Photo URLs', photoUrlsFormatted),
            _buildDataRow('Notes', jsonData['notes']),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _uploadToSupabase(context, jsonData),
              child: const Text('Confirm & Upload'),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, dynamic>? _parseJson(String rawJson) {
    try {
      final parsed = json.decode(rawJson);
      if (parsed is Map<String, dynamic>) return parsed;
      return null;
    } catch (e) {
      debugPrint('JSON parse error: $e');
      return null;
    }
  }

  static String _formatInstalledAt(dynamic installedAtValue) {
    if (installedAtValue == null) return '—';
    try {
      DateTime dt;
      if (installedAtValue is int) {
        dt = DateTime.fromMillisecondsSinceEpoch(installedAtValue);
      } else {
        dt = DateTime.parse(installedAtValue.toString());
      }
      return DateFormat('yyyy-MM-dd HH:mm').format(dt);
    } catch (e) {
      return installedAtValue.toString();
    }
  }

  static String _formatLocation(dynamic loc) {
    if (loc == null) return '—';
    try {
      if (loc is Map) {
        final lat = loc['lat']?.toString() ?? '—';
        final lon = loc['lon']?.toString() ?? loc['lng']?.toString() ?? '—';
        return 'Lat: $lat, Lon: $lon';
      }
      return loc.toString();
    } catch (e) {
      return loc.toString();
    }
  }

  Widget _buildDataRow(String label, dynamic value) {
    final valueText = (value == null || (value is String && value.isEmpty))
        ? '—'
        : value.toString();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(valueText)),
        ],
      ),
    );
  }

  Future<void> _uploadToSupabase(
    BuildContext context,
    Map<String, dynamic> data,
  ) async {
    final supabase = Supabase.instance.client;
    if (supabase == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Supabase client not initialized')),
      );
      return;
    }

    final user = supabase.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not logged in')),
      );
      return;
    }

    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      // Parse dates
      final installedAt = data['installedAt'] != null
          ? (data['installedAt'] is int
              ? DateTime.fromMillisecondsSinceEpoch(data['installedAt'])
              : DateTime.parse(data['installedAt'].toString()))
          : DateTime.now();

      // Create InstallEventDataModel
      final installEvent = InstallEventDataModel(
        clientEventId: data['clientEventId'],
        qrId: data['qrId'],
        assetId: data['assetId'],
        installerId: data['installerId'],
        trackSection: data['trackSection'],
        installedAt: installedAt,
        location: data['location'] ?? {},
        photoUrls: data['photoUrls'] != null
            ? List<String>.from(data['photoUrls'])
            : [],
        notes: data['notes'],
        payload: data['payload'],
        verifiedBy: user.id, // Use current user's ID
      );

      // Insert into Supabase
      final response = await InstallEventDataModel.createInstallEvent(installEvent);

      // Remove loading
      if (Navigator.canPop(context)) Navigator.pop(context);

      if (response != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Installation event saved successfully! ID: ${response['id']}'),
          ),
        );
        if (Navigator.canPop(context)) Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Upload completed (no data returned)')),
        );
      }
    } catch (e) {
      // Remove loading
      if (Navigator.canPop(context)) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error uploading: ${e.toString()}')),
      );
      debugPrint('Supabase upload error: $e');
    }
  }
}
