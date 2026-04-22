import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../data/models/pet_model.dart';

class PetStore extends StateNotifier<List<PetModel>> {
  PetStore() : super(const []);

  void addPet(PetModel pet) {
    state = [pet, ...state];
  }

  void updatePet(PetModel pet) {
    state = [
      for (final item in state)
        if (item.id == pet.id) pet else item,
    ];
  }
}

final petStoreProvider = StateNotifierProvider<PetStore, List<PetModel>>(
  (ref) => PetStore(),
);

final userPetsProvider = StreamProvider<List<PetModel>>((ref) async* {
  final user = ref.watch(authUserProvider);
  final pets = ref.watch(petStoreProvider);

  if (user == null) {
    yield const <PetModel>[];
    return;
  }

  yield pets.where((item) => item.ownerId == user.uid).toList();
});

final petDetailsProvider = Provider.family<PetModel?, String>((ref, petId) {
  final pets = ref.watch(petStoreProvider);

  for (final pet in pets) {
    if (pet.id == petId) {
      return pet;
    }
  }

  return null;
});