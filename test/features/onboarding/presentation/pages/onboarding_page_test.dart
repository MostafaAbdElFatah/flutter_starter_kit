import 'package:easy_localization/easy_localization.dart';
// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mockito/mockito.dart';

import 'package:flutter_starter_kit/core/design_system/design_system.dart';
import 'package:flutter_starter_kit/features/onboarding/data/repository/onboarding_repository_impl.dart';
import 'package:flutter_starter_kit/features/onboarding/domain/use_cases/complete_onboarding_usecase.dart';
import 'package:flutter_starter_kit/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:flutter_starter_kit/features/onboarding/presentation/pages/onboarding_page.dart';
import '../../../../helper/helper_test.mocks.dart';

void main() {
  EasyLocalization.logger.enableLevels = [];

  late MockOnboardingLocalDataSource mockLocalDataSource;
  late OnboardingCubit onboardingCubit;

  setUp(() {
    mockLocalDataSource = MockOnboardingLocalDataSource();
    when(
      mockLocalDataSource.completeOnboarding(),
    ).thenAnswer((_) async {});
    final repository = OnboardingRepositoryImpl(mockLocalDataSource);
    final completeUseCase = CompleteOnboardingUseCase(repository);
    onboardingCubit = OnboardingCubit(completeUseCase);
  });

  tearDown(() async {
    await onboardingCubit.close();
  });

  Widget buildSubject() {
    final router = GoRouter(
      initialLocation: '/onboarding',
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => BlocProvider<OnboardingCubit>.value(
            value: onboardingCubit,
            child: const OnboardingPage(),
          ),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const Scaffold(body: Text('Login Page')),
        ),
      ],
    );

    return MaterialApp.router(
      theme: AppDesignTheme.light,
      darkTheme: AppDesignTheme.dark,
      routerConfig: router,
    );
  }

  group('OnboardingPage', () {
    testWidgets(
      'renders pages with AppDesignTheme without unbounded button width errors and navigates through onboarding',
      (tester) async {
        await tester.pumpWidget(buildSubject());
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(ElevatedButton), findsOneWidget);

        // Advance from page 1 -> page 2
        await tester.tap(find.byType(ElevatedButton));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Advance from page 2 -> page 3 (last page with full-width button)
        await tester.tap(find.byType(ElevatedButton));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Tap Get Started on page 3 -> completes onboarding and navigates to /login
        await tester.tap(find.byType(ElevatedButton));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        verify(mockLocalDataSource.completeOnboarding()).called(1);
        expect(find.text('Login Page'), findsOneWidget);
      },
    );
  });
}
