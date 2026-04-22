import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../pets/data/models/pet_model.dart';
import '../../pets/providers/pets_providers.dart';
import '../providers/booking_providers.dart';
import '../providers/services_providers.dart';
import 'booking_confirmation_screen.dart';

class BookingFormScreen extends ConsumerStatefulWidget {
  const BookingFormScreen({
    super.key,
    required this.serviceId,
  });

  final String serviceId;

  @override
  ConsumerState<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends ConsumerState<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? selectedDate;
  String? selectedPetId;

  @override
  void dispose() {
    _dateController.dispose();
    _timeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _goBack(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      context.pop();
    } else {
      context.go('/services/details/${widget.serviceId}');
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
    );

    if (selected == null) return;

    selectedDate = selected;
    _dateController.text =
        '${selected.day.toString().padLeft(2, '0')}/${selected.month.toString().padLeft(2, '0')}/${selected.year}';
    setState(() {});
  }

  Future<void> _pickTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
    );

    if (selected == null) return;

    _timeController.text = selected.format(context);
    setState(() {});
  }

  Future<void> _submit(String serviceTitle) async {
    if (!_formKey.currentState!.validate()) return;
    if (selectedDate == null || selectedPetId == null) return;

    final bookingId =
        await ref.read(bookingControllerProvider.notifier).createBooking(
              petId: selectedPetId!,
              serviceId: widget.serviceId,
              bookingDate: selectedDate!,
              bookingTime: _timeController.text,
              notes: _notesController.text,
            );

    if (!mounted || bookingId == null) return;

    context.push(
      '/services/booking-confirmation',
      extra: BookingConfirmationPayload(
        bookingId: bookingId,
        serviceTitle: serviceTitle,
        bookingDateText: _dateController.text,
        bookingTime: _timeController.text,
        status: 'pending',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = ref.watch(serviceDetailsProvider(widget.serviceId));
    final pets = ref.watch(userPetsProvider).maybeWhen(
          data: (items) => items,
          orElse: () => const <PetModel>[],
        );
    final state = ref.watch(bookingControllerProvider);

    if (service == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => _goBack(context),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text('Book Service'),
        ),
        body: const Center(
          child: Text('Service not found'),
        ),
      );
    }

    if (selectedPetId == null && pets.isNotEmpty) {
      selectedPetId = pets.first.id;
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => _goBack(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Book Service'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text('${service.title} • ${service.formattedPrice}'),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: selectedPetId,
                      decoration: const InputDecoration(
                        labelText: 'Select Pet',
                        prefixIcon: Icon(Icons.pets_outlined),
                      ),
                      items: pets
                          .map(
                            (pet) => DropdownMenuItem<String>(
                              value: pet.id,
                              child: Text('${pet.name} • ${pet.breed}'),
                            ),
                          )
                          .toList(),
                      onChanged: pets.isEmpty
                          ? null
                          : (value) => setState(() => selectedPetId = value),
                      validator: (value) =>
                          value == null ? 'Please select a pet' : null,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _dateController,
                      labelText: 'Booking Date',
                      prefixIcon: Icons.calendar_month_outlined,
                      readOnly: true,
                      onTap: _pickDate,
                      validator: (value) => value == null || value.isEmpty
                          ? 'Booking date is required'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _timeController,
                      labelText: 'Booking Time',
                      prefixIcon: Icons.access_time_rounded,
                      readOnly: true,
                      onTap: _pickTime,
                      validator: (value) => value == null || value.isEmpty
                          ? 'Booking time is required'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _notesController,
                      labelText: 'Notes',
                      prefixIcon: Icons.notes_outlined,
                      maxLines: 4,
                    ),
                    const SizedBox(height: 18),
                    AppButton(
                      label: 'Confirm Booking',
                      isLoading: state.isLoading,
                      onPressed:
                          pets.isEmpty ? null : () => _submit(service.title),
                    ),
                    if (pets.isEmpty) ...[
                      const SizedBox(height: 12),
                      const Text(
                        'Add a pet profile first before booking.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => context.push('/pets/add'),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add Pet Now'),
                        ),
                      ),
                    ],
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