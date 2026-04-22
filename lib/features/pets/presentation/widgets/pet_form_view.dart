import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../data/models/pet_model.dart';
import '../../providers/pets_providers.dart';

class PetFormView extends ConsumerStatefulWidget {
  const PetFormView({
    super.key,
    required this.title,
    required this.submitLabel,
    this.initialPet,
    this.isEdit = false,
  });

  final String title;
  final String submitLabel;
  final PetModel? initialPet;
  final bool isEdit;

  @override
  ConsumerState<PetFormView> createState() => _PetFormViewState();
}

class _PetFormViewState extends ConsumerState<PetFormView> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _breedController;
  late final TextEditingController _ageController;
  late final TextEditingController _weightController;
  String? _selectedType;
  String? _selectedGender;
  Uint8List? _selectedImageBytes;

  static const _petTypes = ['Dog', 'Cat', 'Bird', 'Rabbit', 'Fish', 'Other'];
  static const _genders = ['Male', 'Female', 'Unknown'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialPet?.name ?? '');
    _breedController = TextEditingController(text: widget.initialPet?.breed ?? '');
    _ageController = TextEditingController(text: widget.initialPet?.age.toString() ?? '');
    _weightController = TextEditingController(text: widget.initialPet?.weight.toString() ?? '');
    _selectedType = widget.initialPet?.type;
    _selectedGender = widget.initialPet?.gender;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1400, imageQuality: 85);
    if (file == null) return;
    _selectedImageBytes = await file.readAsBytes();
    if (mounted) setState(() {});
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedType == null || _selectedGender == null) return;
    final user = ref.read(authUserProvider);
    if (user == null) return;

    final pet = PetModel(
      id: widget.initialPet?.id ?? 'pet_${DateTime.now().millisecondsSinceEpoch}',
      ownerId: user.uid,
      name: _nameController.text.trim(),
      type: _selectedType!,
      breed: _breedController.text.trim(),
      age: int.tryParse(_ageController.text.trim()) ?? 0,
      gender: _selectedGender!,
      weight: double.tryParse(_weightController.text.trim()) ?? 0,
      imageUrl: widget.initialPet?.imageUrl ?? '',
      createdAt: widget.initialPet?.createdAt ?? DateTime.now(),
    );

    if (widget.isEdit) {
      ref.read(petStoreProvider.notifier).updatePet(pet);
    } else {
      ref.read(petStoreProvider.notifier).addPet(pet);
    }
    if (!mounted) return;
    context.go('/pets/details/${pet.id}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    height: 220,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      color: Colors.grey.shade100,
                    ),
                    child: _selectedImageBytes == null
                        ? const Icon(Icons.pets_rounded, size: 64)
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(28),
                            child: Image.memory(_selectedImageBytes!, fit: BoxFit.cover),
                          ),
                  ),
                  const SizedBox(height: 14),
                  AppButton(
                    label: 'Choose Pet Image',
                    variant: AppButtonVariant.secondary,
                    isExpanded: false,
                    onPressed: _pickImage,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    AppTextField(
                      controller: _nameController,
                      labelText: 'Pet Name',
                      prefixIcon: Icons.pets_outlined,
                      validator: (value) => AppValidators.requiredField(value, label: 'Pet name'),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedType,
                      decoration: const InputDecoration(labelText: 'Pet Type', prefixIcon: Icon(Icons.category_outlined)),
                      items: _petTypes.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                      onChanged: (value) => setState(() => _selectedType = value),
                      validator: (value) => value == null ? 'Pet type is required' : null,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _breedController,
                      labelText: 'Breed',
                      prefixIcon: Icons.pets_rounded,
                      validator: (value) => AppValidators.requiredField(value, label: 'Breed'),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            controller: _ageController,
                            labelText: 'Age',
                            prefixIcon: Icons.cake_outlined,
                            keyboardType: TextInputType.number,
                            validator: (value) => AppValidators.requiredField(value, label: 'Age'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedGender,
                            decoration: const InputDecoration(labelText: 'Gender', prefixIcon: Icon(Icons.wc_outlined)),
                            items: _genders.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                            onChanged: (value) => setState(() => _selectedGender = value),
                            validator: (value) => value == null ? 'Gender is required' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _weightController,
                      labelText: 'Weight (kg)',
                      prefixIcon: Icons.monitor_weight_outlined,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) => AppValidators.requiredField(value, label: 'Weight'),
                    ),
                    const SizedBox(height: 18),
                    AppButton(label: widget.submitLabel, onPressed: _submit),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
