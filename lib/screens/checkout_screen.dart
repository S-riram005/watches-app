import 'package:flutter/material.dart';
import '../models/order.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gold_button.dart';

/// 10. Checkout Screen — Shipping address, delivery speed, payment choice & confirmation.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final _addressController = TextEditingController(text: '742 Fifth Avenue, Suite 18B');
  final _cityController = TextEditingController(text: 'New York');
  final _zipController = TextEditingController(text: '10019');

  bool _expressShipping = false;
  String _paymentMethod = 'Credit / Debit Card';

  @override
  void initState() {
    super.initState();
    // Controllers are populated in didChangeDependencies on first build.
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
  }

  bool _seeded = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_seeded) {
      final user = AppStateScope.of(context).user;
      _nameController.text = user?.name ?? 'Alexander Sterling';
      _phoneController.text =
          user?.phone == 'Not added yet' ? '+1 (212) 555-0194' : (user?.phone ?? '');
      _seeded = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _zipController.dispose();
    super.dispose();
  }

  void _placeOrder() {
    if (!_formKey.currentState!.validate()) return;

    final state = AppStateScope.of(context);
    final shippingCost = _expressShipping
        ? AppState.expressShippingFee
        : state.shippingFee;
    final fullAddress =
        '${_addressController.text.trim()}, ${_cityController.text.trim()} ${_zipController.text.trim()}';

    final order = state.placeOrder(
      shippingAddress: fullAddress,
      shippingMethod: _expressShipping
          ? 'Express White-Glove (1–2 Days)'
          : 'Standard Insured (4–6 Days)',
      shippingCost: shippingCost,
      paymentMethod: _paymentMethod,
    );

    _showOrderConfirmation(order);
  }

  void _showOrderConfirmation(WatchOrder order) {
    final state = AppStateScope.of(context);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.porcelain,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.gold, width: 1.2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.goldGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.gold.withValues(alpha: 0.35),
                      blurRadius: 18,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 40,
                  color: AppColors.obsidian,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'ORDER CONFIRMED',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.2,
                  color: AppColors.goldDark,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Thank You for Your Order',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppColors.obsidian,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Your Aurelius timepiece is being prepared by our concierge team with full transit insurance.',
                textAlign: TextAlign.center,
                style: Theme.of(ctx).textTheme.bodyMedium,
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.hairline),
                ),
                child: Column(
                  children: [
                    _ConfirmRow(label: 'Order ID', value: order.orderId),
                    _ConfirmRow(
                      label: 'Items',
                      value: '${order.itemCount} Watch${order.itemCount == 1 ? '' : 'es'}',
                    ),
                    _ConfirmRow(label: 'Payment', value: order.paymentMethod),
                    _ConfirmRow(label: 'Total Paid', value: formatPrice(order.total)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              GoldButton(
                label: 'Continue Shopping',
                onPressed: () {
                  Navigator.pop(ctx);
                  state.setTab(0);
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  state.setTab(4);
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
                child: const Text(
                  'VIEW IN PROFILE',
                  style: TextStyle(
                    color: AppColors.goldDark,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final shippingCost = _expressShipping
        ? AppState.expressShippingFee
        : state.shippingFee;
    final grandTotal =
        (state.subtotal - state.discount).clamp(0, double.infinity) +
            shippingCost +
            state.tax;

    return Scaffold(
      appBar: AppBar(title: const Text('CHECKOUT')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            // Visual Step Header
            const _StepHeader(),
            const SizedBox(height: 18),

            // 1. Shipping Details Card
            _SectionCard(
              title: 'SHIPPING ADDRESS',
              icon: Icons.location_on_outlined,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Phone Number'),
                    validator: (v) =>
                        (v == null || v.trim().length < 7) ? 'Enter valid phone' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _addressController,
                    decoration:
                        const InputDecoration(labelText: 'Street Address'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextFormField(
                          controller: _cityController,
                          decoration: const InputDecoration(labelText: 'City'),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _zipController,
                          decoration:
                              const InputDecoration(labelText: 'Postal Code'),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 2. Delivery Method
            _SectionCard(
              title: 'DELIVERY METHOD',
              icon: Icons.local_shipping_outlined,
              child: Column(
                children: [
                  _OptionTile(
                    selected: !_expressShipping,
                    title: 'Standard Insured Delivery',
                    subtitle: '4–6 business days • Signature required',
                    trailing: state.shippingFee == 0
                        ? 'FREE'
                        : formatPrice(state.shippingFee),
                    onTap: () => setState(() => _expressShipping = false),
                  ),
                  const SizedBox(height: 10),
                  _OptionTile(
                    selected: _expressShipping,
                    title: 'Express White-Glove Courier',
                    subtitle: '1–2 business days • Armored priority',
                    trailing: formatPrice(AppState.expressShippingFee),
                    onTap: () => setState(() => _expressShipping = true),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 3. Payment Method
            _SectionCard(
              title: 'PAYMENT METHOD',
              icon: Icons.credit_card_outlined,
              child: Column(
                children: [
                  // Luxury obsidian mock card preview when Card selected
                  if (_paymentMethod == 'Credit / Debit Card')
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: AppColors.darkHeaderGradient,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.6),
                        ),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'AURELIUS BLACK',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 2.0,
                                  color: AppColors.goldLight,
                                ),
                              ),
                              Icon(Icons.contactless, color: AppColors.gold),
                            ],
                          ),
                          SizedBox(height: 16),
                          Text(
                            '••••  ••••  ••••  8842',
                            style: TextStyle(
                              fontSize: 17,
                              letterSpacing: 2.2,
                              color: AppColors.onDarkPrimary,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'DEMO CARD PREVIEW',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.onDarkSecondary,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              Text(
                                'EXP 09/29',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.goldLight,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  _OptionTile(
                    selected: _paymentMethod == 'Credit / Debit Card',
                    title: 'Credit / Debit Card',
                    subtitle: 'Visa, Mastercard, American Express',
                    trailing: '•••• 8842',
                    onTap: () =>
                        setState(() => _paymentMethod = 'Credit / Debit Card'),
                  ),
                  const SizedBox(height: 10),
                  _OptionTile(
                    selected: _paymentMethod == 'Cash on Delivery',
                    title: 'Cash on Delivery',
                    subtitle: 'Pay securely upon inspection at delivery',
                    trailing: '',
                    onTap: () =>
                        setState(() => _paymentMethod = 'Cash on Delivery'),
                  ),
                  const SizedBox(height: 10),
                  _OptionTile(
                    selected: _paymentMethod == 'Private Bank Wire',
                    title: 'Private Bank Wire',
                    subtitle: 'Dedicated Swiss concierge instructions',
                    trailing: '',
                    onTap: () =>
                        setState(() => _paymentMethod = 'Private Bank Wire'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 4. Final Review Summary
            _SectionCard(
              title: 'ORDER SUMMARY (${state.cartCount})',
              icon: Icons.receipt_long_outlined,
              child: Column(
                children: [
                  _ConfirmRow(
                    label: 'Subtotal',
                    value: formatPrice(state.subtotal),
                  ),
                  if (state.discount > 0)
                    _ConfirmRow(
                      label: 'Promo (${state.promoCode})',
                      value: '-${formatPrice(state.discount)}',
                    ),
                  _ConfirmRow(
                    label: 'Shipping',
                    value: shippingCost == 0
                        ? 'FREE'
                        : formatPrice(shippingCost),
                  ),
                  _ConfirmRow(
                    label: 'Tax (5%)',
                    value: formatPrice(state.tax),
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Due',
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.obsidian,
                        ),
                      ),
                      Text(
                        formatPrice(grandTotal),
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: AppColors.obsidian,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.hairline)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: GoldButton(
              label: 'Place Order  •  ${formatPrice(grandTotal)}',
              icon: Icons.verified_outlined,
              onPressed: _placeOrder,
            ),
          ),
        ),
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        _StepDot(number: '1', label: 'Shipping'),
        Expanded(child: Divider(color: AppColors.gold, thickness: 1.2)),
        _StepDot(number: '2', label: 'Payment'),
        Expanded(child: Divider(color: AppColors.gold, thickness: 1.2)),
        _StepDot(number: '3', label: 'Confirm'),
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  final String number;
  final String label;
  const _StepDot({required this.number, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.obsidian,
            ),
            child: Text(
              number,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.goldLight,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.obsidian,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: AppColors.goldDark),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: AppColors.goldDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final bool selected;
  final String title;
  final String subtitle;
  final String trailing;
  final VoidCallback onTap;

  const _OptionTile({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: selected ? AppColors.porcelain : AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.gold : AppColors.hairline,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              size: 20,
              color: selected ? AppColors.goldDark : AppColors.inkMuted,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.obsidian,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing.isNotEmpty)
              Text(
                trailing,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color:
                      trailing == 'FREE' ? AppColors.success : AppColors.obsidian,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ConfirmRow extends StatelessWidget {
  final String label;
  final String value;
  const _ConfirmRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.inkSecondary),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.obsidian,
            ),
          ),
        ],
      ),
    );
  }
}
