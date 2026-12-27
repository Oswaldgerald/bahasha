import 'dart:async';

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_layout.dart';
import '../../../core/formatting/phone_number.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/button_spinner.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/home_button.dart';
import '../../../core/widgets/notice_box.dart';
import '../../../core/widgets/status_tone.dart';
import '../../contributions/domain/member_data.dart';
import '../data/payment_api_service.dart';
import '../domain/payment_data.dart';
import 'widgets/payment_form.dart';
import 'widgets/payment_status_card.dart';
import 'widgets/payment_target_card.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({
    super.key,
    required this.category,
    required this.week,
    required this.financialYearId,
    required this.paymentGateway,
    required this.paymentsAvailable,
  });

  final ContributionCategory category;
  final ContributionWeek week;
  final String? financialYearId;
  final PaymentGateway paymentGateway;
  final bool paymentsAvailable;

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  static const _pollInterval = Duration(seconds: 3);
  static const _maxPollAttempts = 40;

  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  late final TextEditingController _amountController;
  final _phoneController = TextEditingController();
  String _idempotencyKey = const Uuid().v4();
  List<String> _providers = const [];
  String? _selectedProvider;
  PaymentIntent? _intent;
  String? _paymentError;
  bool _loadingMethods = false;
  bool _submitting = false;
  bool _checkingStatus = false;
  Timer? _pollTimer;
  int _pollAttempts = 0;

  bool get _succeeded => _intent?.isSuccessful ?? false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: _amountText(widget.category.suggestedAmount?.amount ?? 0),
    );
    if (widget.paymentsAvailable) _loadPaymentMethods();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _scrollController.dispose();
    _amountController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadPaymentMethods() async {
    setState(() {
      _loadingMethods = true;
      _paymentError = null;
    });
    try {
      final methods = await widget.paymentGateway.paymentMethods();
      final providers = methods
          .where((method) => method.key == 'mobile_money')
          .expand((method) => method.providers)
          .toSet()
          .toList();
      if (!mounted) return;
      setState(() {
        _providers = providers;
        _selectedProvider = providers.firstOrNull;
        _paymentError = providers.isEmpty
            ? 'No mobile-money provider is currently available.'
            : null;
      });
    } on Exception catch (error) {
      _showError(error);
    } finally {
      if (mounted) setState(() => _loadingMethods = false);
    }
  }

  Future<void> _continue() async {
    if (_formKey.currentState?.validate() != true) return;
    final financialYearId = widget.financialYearId;
    final provider = _selectedProvider;
    final phoneNumber = normalizeTanzanianMobile(_phoneController.text);
    if (financialYearId == null || provider == null || phoneNumber == null) {
      setState(() {
        _paymentError =
            'The financial year or payment provider is unavailable.';
      });
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _paymentError = null;
    });
    await _sendRequest(financialYearId, provider, phoneNumber);
    if (mounted) setState(() => _submitting = false);
  }

  Future<void> _sendRequest(
    String financialYearId,
    String provider,
    String phoneNumber,
  ) async {
    try {
      final amount = double.parse(_amountController.text.trim());
      final intent = await widget.paymentGateway.createIntent(
        categoryId: widget.category.id,
        financialYearId: financialYearId,
        contributionWeekId: widget.week.id,
        provider: provider,
        payerPhoneNumber: phoneNumber,
        amount: amount.toStringAsFixed(2),
        idempotencyKey: _idempotencyKey,
      );
      if (!mounted) return;
      setState(() => _intent = intent);
      _revealPaymentStatus();
      _pollAttempts = 0;
      _schedulePoll();
    } on Exception catch (error) {
      _showError(error);
    }
  }

  Future<void> _refreshStatus() async {
    final intent = _intent;
    if (intent == null || _checkingStatus) return;
    setState(() {
      _checkingStatus = true;
      _paymentError = null;
    });
    try {
      final refreshed = await widget.paymentGateway.paymentIntent(intent.id);
      if (mounted) setState(() => _intent = refreshed);
    } on Exception catch (error) {
      _showError(error);
    } finally {
      if (mounted) {
        setState(() => _checkingStatus = false);
        _schedulePoll();
      }
    }
  }

  /// Checks the payment status periodically while the member approves the
  /// mobile-money prompt, so they don't have to keep tapping "Check status".
  void _schedulePoll() {
    _pollTimer?.cancel();
    final finished = _intent?.isTerminal ?? true;
    if (finished || _pollAttempts >= _maxPollAttempts) return;
    _pollTimer = Timer(_pollInterval, () {
      _pollAttempts++;
      _refreshStatus();
    });
  }

  void _showError(Exception error) {
    if (!mounted) return;
    setState(() {
      _paymentError = error is ApiException
          ? error.message
          : 'Unable to complete the payment. Please try again.';
    });
  }

  void _revealPaymentStatus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.jumpTo(0);
    });
  }

  void _startNewPayment() {
    _pollTimer?.cancel();
    setState(() {
      _intent = null;
      _paymentError = null;
      _idempotencyKey = const Uuid().v4();
    });
  }

  void _close() => Navigator.of(context).pop(true);

  /// Reports a completed payment on the way home, so the totals refresh.
  void _goHome() {
    final navigator = Navigator.of(context);
    if (_succeeded) navigator.pop(true);
    navigator.popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    // Leaving with the back button after a successful payment must refresh the
    // previous page just like "Done" does.
    return PopScope<bool>(
      canPop: !_succeeded,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        key: const ValueKey('payment-page'),
        appBar: AppBar(
          title: const Text('Payment · Malipo'),
          actions: [HomeButton(onPressed: _goHome)],
        ),
        body: SafeArea(
          child: ContentWidth(
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(
                AppLayout.pagePadding,
                8,
                AppLayout.pagePadding,
                28,
              ),
              children: [
                PaymentTargetCard(category: widget.category, week: widget.week),
                const SizedBox(height: 14),
                if (_intent case final intent?)
                  PaymentStatusCard(
                    intent: intent,
                    checking: _checkingStatus,
                    error: _paymentError,
                    onCheckStatus: _refreshStatus,
                    onDone: _close,
                    onRetry: _startNewPayment,
                  )
                else
                  ..._formSections,
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> get _formSections {
    if (!widget.paymentsAvailable) {
      return const [
        NoticeBox(
          message:
              'Online payments are not enabled yet. You can pay this week '
              'through your church.\n'
              'Malipo ya mtandao bado hayajafunguliwa. Lipa kupitia kanisa.',
          tone: StatusTone.warning,
        ),
      ];
    }
    return [
      Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: PaymentForm(
          amountController: _amountController,
          phoneController: _phoneController,
          currency: widget.category.totalContributed.currency,
          enabled: !_submitting,
          loadingProviders: _loadingMethods,
          providers: _providers,
          selectedProvider: _selectedProvider,
          onProviderSelected: (provider) =>
              setState(() => _selectedProvider = provider),
        ),
      ),
      if (_paymentError case final message?) ...[
        const SizedBox(height: 14),
        NoticeBox(
          message: message,
          tone: StatusTone.danger,
          icon: Icons.error_outline_rounded,
        ),
      ],
      const SizedBox(height: 18),
      _submitButton,
      const SizedBox(height: 12),
      Text(
        'Your contribution is recorded once the payment is confirmed.\n'
        'Sadaka itarekodiwa malipo yakithibitishwa.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ];
  }

  Widget get _submitButton {
    if (_submitting) {
      return FilledButton.icon(
        onPressed: null,
        icon: const ButtonSpinner(),
        label: const Text('Sending request · Inatuma...'),
      );
    }
    // Loading the providers can fail; without them there is nothing to submit,
    // so the button retries that step instead of staying disabled.
    if (_providers.isEmpty && !_loadingMethods) {
      return FilledButton.icon(
        onPressed: _loadPaymentMethods,
        icon: const Icon(Icons.refresh_rounded),
        label: const Text('Retry · Jaribu tena'),
      );
    }
    return FilledButton(
      key: const ValueKey('continue-payment'),
      onPressed: _loadingMethods ? null : _continue,
      child: const Text('Continue · Endelea'),
    );
  }

  static String _amountText(double amount) {
    if (amount <= 0) return '';
    final isWhole = amount == amount.roundToDouble();
    return amount.toStringAsFixed(isWhole ? 0 : 2);
  }
}
