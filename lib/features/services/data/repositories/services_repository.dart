import '../models/service_item_model.dart';
import '../models/service_provider_model.dart';

class ServicesRepository {
  Stream<List<ServiceItemModel>> watchServices() async* {
    yield const [
      ServiceItemModel(
        id: 'service_trainer_basic',
        title: 'Basic Obedience Training',
        type: 'trainer',
        providerId: 'provider_trainer_1',
        description: 'Training session covering sit, stay, recall, and leash manners.',
        imageUrl: '',
        price: 1200,
        duration: '45 min',
        rating: 4.8,
        location: 'Dhaka',
        availability: ['Mon 10:00 AM', 'Wed 4:00 PM', 'Sat 11:00 AM'],
      ),
      ServiceItemModel(
        id: 'service_vet_consult',
        title: 'General Vet Consultation',
        type: 'vet',
        providerId: 'provider_vet_1',
        description: 'Routine health consultation and wellness planning.',
        imageUrl: '',
        price: 900,
        duration: '30 min',
        rating: 4.9,
        location: 'Dhaka',
        availability: ['Sun 2:00 PM', 'Tue 12:00 PM', 'Thu 5:00 PM'],
      ),
      ServiceItemModel(
        id: 'service_boarding_day',
        title: 'Safe Day Boarding',
        type: 'boarding',
        providerId: 'provider_boarding_1',
        description: 'Clean supervised day boarding with monitored activity.',
        imageUrl: '',
        price: 1500,
        duration: '1 day',
        rating: 4.7,
        location: 'Gulshan, Dhaka',
        availability: ['Daily 9:00 AM', 'Daily 1:00 PM', 'Daily 6:00 PM'],
      ),
    ];
  }

  Stream<ServiceProviderModel?> watchProvider(String providerId) async* {
    const providers = [
      ServiceProviderModel(
        id: 'provider_trainer_1',
        name: 'Sarah Rahman',
        roleTitle: 'Certified Pet Trainer',
        imageUrl: '',
        experienceYears: 6,
        rating: 4.8,
        location: 'Dhaka',
        about: 'Specializes in obedience, puppy training, and behavior improvement.',
        specialties: ['Obedience', 'Puppy Training', 'Behavior'],
      ),
      ServiceProviderModel(
        id: 'provider_vet_1',
        name: 'Dr. Tanvir Hasan',
        roleTitle: 'Veterinarian',
        imageUrl: '',
        experienceYears: 9,
        rating: 4.9,
        location: 'Dhaka',
        about: 'Provides routine checkups, vaccinations, and health consultations.',
        specialties: ['Vaccination', 'Checkup', 'Health Advice'],
      ),
      ServiceProviderModel(
        id: 'provider_boarding_1',
        name: 'Paws Stay Center',
        roleTitle: 'Boarding Provider',
        imageUrl: '',
        experienceYears: 5,
        rating: 4.7,
        location: 'Gulshan, Dhaka',
        about: 'Safe and clean overnight boarding with playtime and feeding support.',
        specialties: ['Overnight Stay', 'Feeding Care', 'Playtime'],
      ),
    ];
    for (final provider in providers) {
      if (provider.id == providerId) {
        yield provider;
        return;
      }
    }
    yield null;
  }
}
