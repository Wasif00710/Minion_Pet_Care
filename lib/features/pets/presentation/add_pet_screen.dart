import 'package:flutter/material.dart';

import 'widgets/pet_form_view.dart';

class AddPetScreen extends StatelessWidget {
  const AddPetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PetFormView(title: 'Add Pet', submitLabel: 'Save Pet');
  }
}
