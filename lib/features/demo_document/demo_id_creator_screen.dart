import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pocketdocs/core/constants/app_constants.dart';
import 'package:pocketdocs/core/providers/app_providers.dart';
import 'package:pocketdocs/core/utils/formatters.dart';
import 'package:pocketdocs/data/models/demo_id_card_model.dart';
import 'package:pocketdocs/data/services/permission_service.dart';
import 'package:pocketdocs/features/demo_document/demo_id_card_widget.dart';

/// Screen 6: Fictional Demo Aadhaar-style Card Creator for UI testing.
class DemoIdCreatorScreen extends ConsumerStatefulWidget {
  const DemoIdCreatorScreen({super.key});

  @override
  ConsumerState<DemoIdCreatorScreen> createState() =>
      _DemoIdCreatorScreenState();
}

class _DemoIdCreatorScreenState extends ConsumerState<DemoIdCreatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'Aarav Sample');
  final _dobController = TextEditingController(text: '15 Aug 1998');
  final _addressController =
      TextEditingController(text: '123 Sample Street, Demo City');

  String _gender = 'Male';
  String? _photoBase64;
  bool _isSaving = false;
  late final String _demoNumber;

  @override
  void initState() {
    super.initState();
    _demoNumber = DemoIdCardModel.generateDemoNumber();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  DemoIdCardModel _buildPreviewModel() {
    return DemoIdCardModel(
      demoNumber: _demoNumber,
      fullName: _nameController.text.trim().isEmpty
          ? 'Demo User'
          : _nameController.text.trim(),
      dateOfBirth: _dobController.text.trim().isEmpty
          ? '01 Jan 1995'
          : _dobController.text.trim(),
      gender: _gender,
      address: _addressController.text.trim(),
      photoBase64: _photoBase64,
      createdAt: DateTime.now(),
    );
  }

  Future<void> _pickDemoDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1998, 8, 15),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dobController.text = Formatters.shortDate(picked);
      });
    }
  }

  Future<void> _pickPhoto() async {
    final perm =
        await ref.read(permissionServiceProvider).requestGalleryPermission();
    if (perm != MediaPermissionResult.granted) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Photo library permission is needed to add a photo.'),
        ),
      );
      return;
    }

    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 400,
      imageQuality: 80,
    );
    if (xFile == null) return;
    final bytes = await xFile.readAsBytes();
    setState(() {
      _photoBase64 = base64Encode(bytes);
    });
  }

  Future<void> _saveDemoCard() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final model = _buildPreviewModel();
      final doc = await ref.read(documentsProvider.notifier).addDemoIdDocument(
            title: 'Demo ID - ${model.fullName}',
            demoCard: model,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saved fictional Demo ID card to your local vault.'),
        ),
      );
      context.go('/document/${doc.id}');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create demo card: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final previewCard = _buildPreviewModel();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Demo ID Card'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFFCA5A5)),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: Color(0xFFB91C1C),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${AppConstants.demoIdBanner}\n${AppConstants.demoIdDisclaimer}',
                          style: TextStyle(
                            color: Color(0xFF991B1B),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                DemoIdCardWidget(card: previewCard),
                const SizedBox(height: 22),
                TextFormField(
                  controller: _nameController,
                  onChanged: (_) => setState(() {}),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Please enter a fictional demo name.'
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Demo Name *',
                    hintText: 'Enter fictional name',
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _dobController,
                  readOnly: true,
                  onTap: _pickDemoDate,
                  decoration: const InputDecoration(
                    labelText: 'Demo Date of Birth *',
                    suffixIcon: Icon(Icons.calendar_today_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _gender,
                  decoration: const InputDecoration(labelText: 'Demo Gender'),
                  items: const ['Male', 'Female', 'Other']
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _gender = v);
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _addressController,
                  onChanged: (_) => setState(() {}),
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Fictional Address (optional)',
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: _pickPhoto,
                      icon: const Icon(Icons.photo_camera_back_outlined),
                      label: Text(
                        _photoBase64 == null
                            ? 'Add Demo Photo'
                            : 'Change Demo Photo',
                      ),
                    ),
                    if (_photoBase64 != null) ...[
                      const SizedBox(width: 10),
                      TextButton(
                        onPressed: () => setState(() => _photoBase64 = null),
                        child: const Text('Remove'),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isSaving ? null : _saveDemoCard,
                    icon: const Icon(Icons.save_rounded),
                    label: Text(
                      _isSaving ? 'Saving Demo Card...' : 'Save Demo ID Card',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
