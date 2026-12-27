import 'package:bahasha/core/network/api_exception.dart';
import 'package:bahasha/features/account/data/contact_profile_service.dart';
import 'package:bahasha/features/account/data/member_details_service.dart';
import 'package:bahasha/features/account/domain/contact_profile.dart';
import 'package:bahasha/features/account/domain/member_details.dart';
import 'package:bahasha/features/auth/data/auth_service.dart';
import 'package:bahasha/features/auth/domain/auth_session.dart';
import 'package:bahasha/features/contributions/data/member_api_service.dart';
import 'package:bahasha/features/contributions/domain/member_data.dart';
import 'package:bahasha/features/payments/data/payment_api_service.dart';
import 'package:bahasha/features/payments/domain/payment_data.dart';

/// Payable weekly category.
const ahadi = ContributionCategory(
  id: 'ahadi',
  key: 'ahadi',
  name: 'Promise',
  swahiliName: 'Ahadi',
  description: 'Weekly promise offerings.',
  iconKey: 'hand-heart',
  colorHex: '#A844B7',
  frequency: 'weekly',
  paymentsEnabled: true,
  allowsCatchUp: true,
  missingWeeksCount: 3,
  totalContributed: Money(amount: 125000, currency: 'TZS'),
  suggestedAmount: Money(amount: 5000, currency: 'TZS'),
);

/// Weekly category without catch-up payments, so none of its weeks can be paid.
const jumuiya = ContributionCategory(
  id: 'jumuiya',
  key: 'jumuiya',
  name: 'Jumuiya',
  swahiliName: 'Jumuiya',
  description: 'Small Christian community contributions.',
  iconKey: 'users-round',
  colorHex: '#3E9DE0',
  frequency: 'weekly',
  paymentsEnabled: true,
  allowsCatchUp: false,
  missingWeeksCount: 0,
  totalContributed: Money(amount: 12000, currency: 'TZS'),
);

/// Seasonal category, which has no weekly schedule.
const jengo = ContributionCategory(
  id: 'jengo',
  key: 'jengo',
  name: 'Building fund',
  swahiliName: 'Jengo',
  description: 'Church building and development contributions.',
  iconKey: 'building-2',
  colorHex: '#F59E0B',
  frequency: 'seasonal',
  paymentsEnabled: true,
  allowsCatchUp: true,
  missingWeeksCount: 0,
  totalContributed: Money(amount: 75000, currency: 'TZS'),
);

class FakeAuthGateway implements AuthGateway {
  String? lastIdentifier;
  ApiException? passwordError;
  final passwordChanges = <(String, String)>[];

  @override
  Future<AuthSession?> restoreSession() async => null;

  @override
  Future<AuthSession> login(String identifier, String password) async {
    lastIdentifier = identifier;
    return const AuthSession(
      accessToken: 'access-token',
      refreshToken: 'refresh-token',
      member: AuthMember(
        id: 'member-id',
        fullName: 'Amina Mushi',
        approvalStatus: 'approved',
      ),
    );
  }

  @override
  Future<AuthSession> refreshSession() => login('', '');

  @override
  Future<void> logout() async {}

  @override
  Future<AuthSession> changePassword({
    required String accessToken,
    required String currentPassword,
    required String newPassword,
  }) {
    passwordChanges.add((currentPassword, newPassword));
    if (passwordError case final error?) return Future.error(error);
    return login('', '');
  }

  @override
  Future<String> requestPasswordReset(String email) async {
    return 'Reset instructions sent.';
  }
}

/// Applies the saved changes, unless [error] is set.
class FakeContactProfileGateway implements ContactProfileGateway {
  final values = {
    'full_name': 'Amina Mushi',
    'phone_number': '+255700000001',
    'email': 'amina@example.test',
  };
  ApiException? error;
  final saves = <(Map<String, String>, String?)>[];

  @override
  Future<ContactProfile> load() async => ContactProfile.fromJson(values);

  @override
  Future<ContactProfile> save(
    Map<String, String> changes, {
    String? currentPassword,
  }) async {
    saves.add((changes, currentPassword));
    if (error case final error?) throw error;
    values.addAll(changes);
    return load();
  }
}

class FakeMemberDetailsGateway implements MemberDetailsGateway {
  var details = MemberDetails.fromJson(const {
    'education': 'Diploma',
    'occupation': 'Teacher',
    'residence_area': 'Sinza',
  });
  ApiException? error;
  Map<String, String>? lastChanges;

  @override
  Future<MemberDetails> load() async => details;

  @override
  Future<MemberDetails> save(Map<String, String> changes) async {
    lastChanges = changes;
    if (error case final error?) throw error;
    return details;
  }
}

/// Member whose first unpaid week becomes paid when [paid] is set.
class FakeMemberDataGateway implements MemberDataGateway {
  bool paid = false;

  @override
  Future<MemberBootstrap> bootstrap() async {
    return MemberBootstrap(
      member: const MemberProfile(
        id: 'member-id',
        fullName: 'Amina Mushi',
        bahashaNumber: 'BHS-00412',
        churchName: 'Kijitonyama',
        photoUrl: null,
      ),
      activePeriod: ActivePeriod(
        financialYearId: 'year-id',
        year: 2026,
        week: ActiveWeek(
          id: 'week-41',
          number: 41,
          sundayDate: DateTime(2026, 10, 11),
          isClosed: false,
        ),
      ),
      categories: [if (paid) _paidAhadi else ahadi, jumuiya, jengo],
      unreadNotificationsCount: 0,
      capabilities: const MobileCapabilities(paymentsEnabled: true),
    );
  }

  @override
  Future<PagedResult<ContributionWeek>> categoryWeeks({
    required String categoryId,
    String? financialYearId,
    String? cursor,
  }) async {
    if (categoryId == jengo.id) {
      return const PagedResult(items: [], hasMore: false);
    }
    return PagedResult(
      items: [
        _week(41, DateTime(2026, 10, 11), paid ? 'paid' : 'missing'),
        _week(40, DateTime(2026, 10, 4), 'paid'),
        _week(39, DateTime(2026, 9, 27), 'missing'),
        _week(38, DateTime(2026, 9, 20), 'unavailable'),
        _week(42, DateTime(2026, 10, 18), 'upcoming'),
      ],
      hasMore: false,
    );
  }

  @override
  Future<PagedResult<ContributionRecord>> contributions({
    required String categoryId,
    String? financialYearId,
    String? cursor,
  }) async {
    return PagedResult(
      items: [
        for (final status in ['POSTED', 'PENDING', 'REVERSED'])
          ContributionRecord(
            id: status,
            reference: 'CON-2026-BHS-00412-AHADI-W40',
            weekNumber: 40,
            sundayDate: DateTime(2026, 10, 4),
            amount: const Money(amount: 5000, currency: 'TZS'),
            source: 'MANUAL_ENTRY',
            status: status,
            contributionDate: DateTime(2026, 10, 4),
          ),
      ],
      hasMore: false,
    );
  }

  static ContributionWeek _week(int number, DateTime sunday, String state) {
    return ContributionWeek(
      id: 'week-$number',
      number: number,
      sundayDate: sunday,
      state: state,
      paymentEligible: state == 'missing',
      contributed: Money(amount: state == 'paid' ? 5000 : 0, currency: 'TZS'),
    );
  }

  static const _paidAhadi = ContributionCategory(
    id: 'ahadi',
    key: 'ahadi',
    name: 'Promise',
    swahiliName: 'Ahadi',
    description: 'Weekly promise offerings.',
    iconKey: 'hand-heart',
    colorHex: '#A844B7',
    frequency: 'weekly',
    paymentsEnabled: true,
    allowsCatchUp: true,
    missingWeeksCount: 2,
    totalContributed: Money(amount: 130000, currency: 'TZS'),
    suggestedAmount: Money(amount: 5000, currency: 'TZS'),
  );
}

class FakePaymentGateway implements PaymentGateway {
  FakePaymentGateway({this.finalStatus = 'succeeded', this.onSucceeded});

  final String finalStatus;
  final void Function()? onSucceeded;
  String? lastPhoneNumber;

  @override
  Future<List<PaymentMethod>> paymentMethods() async => const [
    PaymentMethod(
      key: 'mobile_money',
      name: 'Mobile money',
      providers: ['vodacom_m_pesa', 'airtel_money', 'mixx_by_yas'],
      currency: 'TZS',
      enabled: true,
    ),
  ];

  @override
  Future<PaymentIntent> createIntent({
    required String categoryId,
    required String financialYearId,
    required String contributionWeekId,
    required String provider,
    required String payerPhoneNumber,
    required String amount,
    required String idempotencyKey,
  }) async {
    lastPhoneNumber = payerPhoneNumber;
    return _intent('pending_customer_action');
  }

  @override
  Future<PaymentIntent> paymentIntent(String paymentIntentId) async {
    if (finalStatus == 'succeeded') onSucceeded?.call();
    return _intent(finalStatus);
  }

  static PaymentIntent _intent(String status) {
    return PaymentIntent(
      id: 'intent-id',
      reference: 'PAY-2026-0001',
      status: status,
      provider: 'vodacom_m_pesa',
      amount: const Money(amount: 5000, currency: 'TZS'),
      contributionIds: const [],
    );
  }
}
