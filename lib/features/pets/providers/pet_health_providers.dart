import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/data/models/booking_model.dart';
import '../../services/providers/booking_providers.dart';
import '../data/models/health_record_model.dart';
import '../data/models/vaccination_model.dart';

class HealthRecordStore extends StateNotifier<List<HealthRecordModel>> {
  HealthRecordStore() : super(const []);

  void addRecord(HealthRecordModel record) {
    state = [record, ...state];
  }
}

class VaccinationStore extends StateNotifier<List<VaccinationModel>> {
  VaccinationStore()
      : super([
          VaccinationModel(
            id: 'vacc_1',
            petId: 'seed-none',
            vaccineName: 'Rabies',
            date: DateTime.now().subtract(const Duration(days: 60)),
            nextDueDate: DateTime.now().add(const Duration(days: 300)),
            providerName: 'City Pet Clinic',
            notes: 'Next booster due next year.',
          ),
        ]);
}

final healthRecordStoreProvider =
    StateNotifierProvider<HealthRecordStore, List<HealthRecordModel>>(
  (ref) => HealthRecordStore(),
);

final vaccinationStoreProvider =
    StateNotifierProvider<VaccinationStore, List<VaccinationModel>>(
  (ref) => VaccinationStore(),
);

final petHealthRecordsProvider =
    Provider.family<List<HealthRecordModel>, String>((ref, petId) {
  return ref
      .watch(healthRecordStoreProvider)
      .where((item) => item.petId == petId)
      .toList();
});

final petVaccinationsProvider =
    Provider.family<List<VaccinationModel>, String>((ref, petId) {
  return ref
      .watch(vaccinationStoreProvider)
      .where((item) => item.petId == petId)
      .toList();
});

final petBookingsProvider = Provider.family<List<BookingModel>, String>(
  (ref, petId) {
    return ref
        .watch(userBookingsProvider)
        .where((item) => item.petId == petId)
        .toList();
  },
);