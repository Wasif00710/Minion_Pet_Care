import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../data/models/health_record_model.dart';
import '../providers/pet_health_providers.dart';

class HealthRecordScreen extends ConsumerStatefulWidget {
  const HealthRecordScreen({
    super.key,
    required this.petId,
  });

  final String petId;

  @override
  ConsumerState<HealthRecordScreen> createState() => _HealthRecordScreenState();
}

class _HealthRecordScreenState extends ConsumerState<HealthRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _typeController = TextEditingController();
  final _dateController = TextEditingController();
  final _vetController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _attachmentController = TextEditingController();

  DateTime? selectedDate;

  @override
  void dispose() {
    _titleController.dispose();
    _typeController.dispose();
    _dateController.dispose();
    _vetController.dispose();
    _descriptionController.dispose();
    _attachmentController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 5),
    );

    if (selected == null) return;

    selectedDate = selected;
    _dateController.text =
        '${selected.day.toString().padLeft(2, '0')}/${selected.month.toString().padLeft(2, '0')}/${selected.year}';
    setState(() {});
  }

  void _submit() {
    if (!_formKey.currentState!.validate() || selectedDate == null) return;

    ref.read(healthRecordStoreProvider.notifier).addRecord(
          HealthRecordModel(
            id: 'record_${DateTime.now().millisecondsSinceEpoch}',
            petId: widget.petId,
            title: _titleController.text,
            description: _descriptionController.text,
            date: selectedDate!,
            recordType: _typeController.text,
            vetName: _vetController.text,
            attachmentUrl: _attachmentController.text,
          ),
        );

    _titleController.clear();
    _typeController.clear();
    _dateController.clear();
    _vetController.clear();
    _descriptionController.clear();
    _attachmentController.clear();
    selectedDate = null;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final records = ref.watch(petHealthRecordsProvider(widget.petId));

    return Scaffold(
      appBar: AppBar(title: const Text('Health Records')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    AppTextField(
                      controller: _titleController,
                      labelText: 'Record Title',
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: _typeController,
                      labelText: 'Record Type',
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: _dateController,
                      labelText: 'Record Date',
                      readOnly: true,
                      onTap: _pickDate,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: _vetController,
                      labelText: 'Vet Name',
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: _descriptionController,
                      labelText: 'Medical Note',
                      maxLines: 4,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: _attachmentController,
                      labelText: 'Attachment URL (optional)',
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      label: 'Add Health Record',
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...records.map<Widget>(
            (record) => Card(
              child: ListTile(
                title: Text(record.title),
                subtitle: Text(
                  '${record.recordType} • ${record.formattedDate}\n'
                  '${record.description}',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}