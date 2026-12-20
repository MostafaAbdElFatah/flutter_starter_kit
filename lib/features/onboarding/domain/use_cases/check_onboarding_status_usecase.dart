import 'package:injectable/injectable.dart';

import '../../../../core/infrastructure/domain/use_cases/usecase.dart';
import '../repository/onboarding_repository.dart';

/// A use case that checks if the onboarding process has been completed.
///
/// This class encapsulates the business logic for checking the onboarding status.
@lazySingleton
class CheckOnboardingStatusUseCase
    extends UseCase<OnboardingRepository, bool, NoParams> {
  /// Creates an instance of [CheckOnboardingStatusUseCase].
  CheckOnboardingStatusUseCase(super.repository);

  /// Executes the use case.
  ///
  /// Returns `true` if onboarding is complete, otherwise `false`.
  @override
  bool call(NoParams params) => repository.isOnboardingCompleted();
}
