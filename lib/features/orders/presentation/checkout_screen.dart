import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/app_validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../shop/providers/cart_providers.dart';
import '../data/models/shipping_info_model.dart';
import '../providers/checkout_providers.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _cityController;
  late final TextEditingController _areaController;
  late final TextEditingController _postalController;
  late final TextEditingController _instructionsController;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(checkoutDraftProvider);
    _fullNameController = TextEditingController(text: draft.fullName);
    _emailController = TextEditingController(text: draft.email);
    _phoneController = TextEditingController(text: draft.phone);
    _addressController = TextEditingController(text: draft.addressLine);
    _cityController = TextEditingController(text: draft.city);
    _areaController = TextEditingController(text: draft.area);
    _postalController = TextEditingController(text: draft.postalCode);
    _instructionsController = TextEditingController(text: draft.instructions);
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _areaController.dispose();
    _postalController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final shippingInfo = ShippingInfoModel(
      fullName: _fullNameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      addressLine: _addressController.text,
      city: _cityController.text,
      area: _areaController.text,
      postalCode: _postalController.text,
      instructions: _instructionsController.text,
    );
    final result = await ref.read(checkoutControllerProvider.notifier).startCheckout(shippingInfo: shippingInfo);
    if (!mounted || result == null) return;
    context.go('/payment/success?orderId=${result.orderId}&session_id=${result.sessionId}');
  }

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(cartSummaryProvider);
    final state = ref.watch(checkoutControllerProvider);
    if (summary.isEmpty) {
      return const Scaffold(body: Center(child: Text('Cart is empty')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout Summary')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ...summary.items.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [Expanded(child: Text('${item.name} × ${item.quantity}')), Text(item.formattedTotalPrice)],
                    ),
                  )),
                  const Divider(),
                  Row(children: [const Expanded(child: Text('Subtotal')), Text(summary.formattedSubtotal)]),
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
                    AppTextField(controller: _fullNameController, labelText: 'Full Name', validator: (v) => AppValidators.requiredField(v, label: 'Full Name')),
                    const SizedBox(height: 12),
                    AppTextField(controller: _emailController, labelText: 'Email', validator: AppValidators.email),
                    const SizedBox(height: 12),
                    AppTextField(controller: _phoneController, labelText: 'Phone', validator: (v) => AppValidators.requiredField(v, label: 'Phone')),
                    const SizedBox(height: 12),
                    AppTextField(controller: _addressController, labelText: 'Address Line', validator: (v) => AppValidators.requiredField(v, label: 'Address')),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(child: AppTextField(controller: _cityController, labelText: 'City', validator: (v) => AppValidators.requiredField(v, label: 'City'))),
                      const SizedBox(width: 12),
                      Expanded(child: AppTextField(controller: _areaController, labelText: 'Area', validator: (v) => AppValidators.requiredField(v, label: 'Area'))),
                    ]),
                    const SizedBox(height: 12),
                    AppTextField(controller: _postalController, labelText: 'Postal Code'),
                    const SizedBox(height: 12),
                    AppTextField(controller: _instructionsController, labelText: 'Instructions', maxLines: 3),
                    const SizedBox(height: 16),
                    AppButton(label: 'Continue to Stripe Checkout', isLoading: state.isLoading, onPressed: _submit),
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
