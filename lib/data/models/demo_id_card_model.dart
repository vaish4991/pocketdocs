import 'dart:convert';
import 'dart:typed_data';

/// Fictional Aadhaar-style demonstration card payload for UI testing only.
///
/// Always uses an obviously fictional `DEMO-XXXX-XXXX` identifier and
/// contains NO scannable QR code or official government branding.
class DemoIdCardModel {
  const DemoIdCardModel({
    required this.demoNumber,
    required this.fullName,
    required this.dateOfBirth,
    required this.gender,
    this.address = '',
    this.photoBase64,
    required this.createdAt,
  });

  final String demoNumber;
  final String fullName;
  final String dateOfBirth;
  final String gender;
  final String address;
  final String? photoBase64;
  final DateTime createdAt;

  /// Generates an obviously fictional identifier in `DEMO-0000-0000` format.
  static String generateDemoNumber([int? seed]) {
    final value = (seed ?? DateTime.now().millisecondsSinceEpoch) % 10000;
    final block = value.toString().padLeft(4, '0');
    return 'DEMO-0000-$block';
  }

  Map<String, dynamic> toJson() {
    return {
      'demoNumber': demoNumber,
      'fullName': fullName,
      'dateOfBirth': dateOfBirth,
      'gender': gender,
      'address': address,
      'photoBase64': photoBase64,
      'createdAt': createdAt.toIso8601String(),
      'isDemoOnly': true,
    };
  }

  Uint8List toUtf8Bytes() {
    return Uint8List.fromList(utf8.encode(jsonEncode(toJson())));
  }

  factory DemoIdCardModel.fromUtf8Bytes(Uint8List bytes) {
    final decoded = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    return DemoIdCardModel.fromJson(decoded);
  }

  factory DemoIdCardModel.fromJson(Map<String, dynamic> json) {
    return DemoIdCardModel(
      demoNumber: (json['demoNumber'] as String?) ?? 'DEMO-0000-0000',
      fullName: (json['fullName'] as String?) ?? 'Demo User',
      dateOfBirth: (json['dateOfBirth'] as String?) ?? '01 Jan 1995',
      gender: (json['gender'] as String?) ?? 'Other',
      address: (json['address'] as String?) ?? '',
      photoBase64: json['photoBase64'] as String?,
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
