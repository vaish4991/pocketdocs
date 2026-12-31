import 'package:flutter_test/flutter_test.dart';
import 'package:pocketdocs/core/constants/app_constants.dart';
import 'package:pocketdocs/core/utils/validators.dart';
import 'package:pocketdocs/data/models/demo_id_card_model.dart';

void main() {
  group('FileValidators', () {
    test('accepts valid PDF and image files within 25 MB', () {
      final pdf = FileValidators.validateFile(
        fileName: 'passport_scan.pdf',
        sizeBytes: 1024 * 500,
      );
      expect(pdf.isValid, isTrue);
      expect(pdf.isPdf, isTrue);

      final img = FileValidators.validateFile(
        fileName: 'receipt.PNG',
        sizeBytes: 2048,
      );
      expect(img.isValid, isTrue);
      expect(img.isImage, isTrue);
    });

    test('rejects empty, oversized, and unsupported files', () {
      expect(
        FileValidators.validateFile(fileName: 'empty.pdf', sizeBytes: 0).isValid,
        isFalse,
      );
      expect(
        FileValidators.validateFile(
          fileName: 'huge.pdf',
          sizeBytes: AppConstants.maxFileSizeBytes + 1,
        ).isValid,
        isFalse,
      );
      expect(
        FileValidators.validateFile(fileName: 'script.exe', sizeBytes: 500)
            .isValid,
        isFalse,
      );
    });
  });

  group('DemoIdCardModel', () {
    test('generates obviously fictional DEMO-0000-XXXX identifier', () {
      final number = DemoIdCardModel.generateDemoNumber(42);
      expect(number, equals('DEMO-0000-0042'));
      expect(number.startsWith('DEMO-'), isTrue);
    });

    test('serializes and deserializes UTF-8 JSON payload', () {
      final model = DemoIdCardModel(
        demoNumber: 'DEMO-0000-1234',
        fullName: 'Aarav Sample',
        dateOfBirth: '15 Aug 1998',
        gender: 'Male',
        address: '123 Sample Street',
        createdAt: DateTime(2026, 1, 1),
      );

      final bytes = model.toUtf8Bytes();
      final decoded = DemoIdCardModel.fromUtf8Bytes(bytes);

      expect(decoded.demoNumber, 'DEMO-0000-1234');
      expect(decoded.fullName, 'Aarav Sample');
      expect(decoded.gender, 'Male');
    });
  });
}
