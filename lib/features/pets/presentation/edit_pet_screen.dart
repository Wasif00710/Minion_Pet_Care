import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/pets_providers.dart';
import 'widgets/pet_form_view.dart';

class EditPetScreen extends ConsumerWidget {
  const EditPetScreen({super.key, required this.petId});
  final String petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pet = ref.watch(petDetailsProvider(petId));
    if (pet == null) {
      return const Scaffold(body: Center(child: Text('Pet not found')));
    }
    return PetFormView(
      title: 'Edit Pet',
      submitLabel: 'Update Pet',
      initialPet: pet,
      isEdit: true,
    );
  }
}
