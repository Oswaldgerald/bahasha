import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_layout.dart';
import '../../../../core/formatting/phone_number.dart';
import 'provider_picker.dart';

class PaymentForm extends StatelessWidget {
  const PaymentForm({
    super.key,
    required this.amountController,
    required this.phoneController,
    required this.currency,
    required this.enabled,
    required this.loadingProviders,
    required this.providers,
    required this.selectedProvider,
    required this.onProviderSelected,
  });

  final TextEditingController amountController;
  final TextEditingController phoneController;
  final String currency;
  final bool enabled;
  final bool loadingProviders;
  final List<String> providers;
  final String? selectedProvider;
  final ValueChanged<String> onProviderSelected;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppLayout.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Payment details', style: textTheme.titleMedium),
            Text('Taarifa za malipo', style: textTheme.bodySmall),
            const SizedBox(height: 18),
            TextFormField(
              key: const ValueKey('payment-amount'),
              controller: amountController,
              enabled: enabled,
              style: textTheme.titleLarge,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              decoration: InputDecoration(
                labelText: 'Amount · Kiasi',
                suffixText: currency,
                prefixIcon: const Icon(Icons.payments_outlined),
              ),
              validator: _validateAmount,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const ValueKey('payment-phone'),
              controller: phoneController,
              enabled: enabled,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d+\s\-]')),
              ],
              decoration: const InputDecoration(
                labelText: 'Mobile number · Namba ya simu',
                hintText: '0712 345 678',
                helperText:
                    'The payment request goes to this phone · '
                    'Ombi la malipo litatumwa kwenye simu hii',
                prefixIcon: Icon(Icons.phone_android_rounded),
              ),
              validator: _validatePhone,
            ),
            const SizedBox(height: 20),
            Text('Pay with · Lipa kwa', style: textTheme.titleMedium),
            const SizedBox(height: 10),
            if (loadingProviders)
              const LinearProgressIndicator()
            else
              ProviderPicker(
                key: const ValueKey('payment-provider'),
                providers: providers,
                selected: selectedProvider,
                enabled: enabled,
                onSelected: onProviderSelected,
              ),
          ],
        ),
      ),
    );
  }

  static String? _validateAmount(String? value) {
    final amount = double.tryParse(value ?? '') ?? 0;
    return amount > 0 ? null : 'Enter a valid amount · Weka kiasi sahihi';
  }

  static String? _validatePhone(String? value) {
    return normalizeTanzanianMobile(value ?? '') == null
        ? 'Enter a valid Tanzania number · Weka namba sahihi'
        : null;
  }
}
