import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

import 'package:vwa/app/vwa_app.dart';
import 'package:vwa/core/connectivity/connectivity_provider.dart';
import 'package:vwa/core/di/app_dependencies.dart';
import 'package:vwa/core/services/notification_refresh_notifier.dart';
import 'package:vwa/features/auth/domain/repositories/auth_repository.dart';
import 'package:vwa/features/booking/data/datasources/payment_remote_data_source.dart';
import 'package:vwa/features/booking/data/datasources/rating_remote_data_source.dart';
import 'package:vwa/features/booking/domain/repositories/booking_repository.dart';
import 'package:vwa/features/booking/presentation/providers/wash_bookings_provider.dart';
import 'package:vwa/features/main/data/wash_station_repository.dart';
import 'package:vwa/features/main/presentation/providers/saved_stations_provider.dart';
import 'package:vwa/features/profile/data/models/user_profile.dart';
import 'package:vwa/features/profile/domain/repositories/user_repository.dart';
import 'package:vwa/features/profile/presentation/providers/user_profile_provider.dart';

class _MockUserRepository extends Mock implements UserRepository {}

Future<void> pumpVwaApp(
  WidgetTester tester, {
  Map<String, Object> initialValues = const {},
  UserRepository? userRepository,
}) async {
  final dependencies = await AppDependencies.testing(
    initialValues: initialValues,
  );
  final mockUserRepository = userRepository ?? _MockUserRepository();
  if (userRepository == null) {
    when(() => mockUserRepository.fetchProfile()).thenAnswer(
      (_) async => right(
        const UserProfile(id: 1, name: 'Test User', email: 'user@example.com'),
      ),
    );
  }

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<AppDependencies>.value(value: dependencies),
        Provider<AuthRepository>.value(value: dependencies.authRepository),
        Provider<WashStationRepository>.value(
          value: dependencies.washStationRepository,
        ),
        Provider<UserRepository>.value(value: mockUserRepository),
        Provider<BookingRepository>.value(
          value: dependencies.bookingRepository,
        ),
        Provider<PaymentRemoteDataSource>.value(
          value: dependencies.paymentRemoteDataSource,
        ),
        Provider<RatingRemoteDataSource>.value(
          value: dependencies.ratingRemoteDataSource,
        ),
        ChangeNotifierProvider(
          create: (context) =>
              WashBookingsProvider(context.read<BookingRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) => SavedStationsProvider(
            dependencies.savedStationsRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              UserProfileProvider(context.read<UserRepository>()),
        ),
        ChangeNotifierProvider(create: (_) => ConnectivityProvider()),
        ChangeNotifierProvider.value(value: NotificationRefreshNotifier()),
      ],
      child: const VwaApp(),
    ),
  );
}

void main() {
  setUpAll(() async {
    await dotenv.load(fileName: 'assets/env/.env');
    dotenv.env['ENABLE_FIREBASE_NOTIFICATIONS'] = 'false';
  });

  group('Splash auth routing', () {
    testWidgets('routes first-time users to onboarding', (
      WidgetTester tester,
    ) async {
      await pumpVwaApp(tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(find.text('Find nearby washing station'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
      expect(find.text('Sign Up'), findsWidgets);
    });

    testWidgets('routes returning users without token to login', (
      WidgetTester tester,
    ) async {
      await pumpVwaApp(
        tester,
        initialValues: const {'has_seen_onboarding': true},
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(find.text('Sign in to your Account'), findsOneWidget);
      expect(find.text('Find nearby washing station'), findsNothing);
    });

    testWidgets('routes authenticated users to main shell', (
      WidgetTester tester,
    ) async {
      await pumpVwaApp(
        tester,
        initialValues: const {
          'access_token': 'saved-token',
          'has_seen_onboarding': true,
        },
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Sign in to your Account'), findsNothing);
    });
  });
}
