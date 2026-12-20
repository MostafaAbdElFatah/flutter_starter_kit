import 'env.dart';
import 'environment.dart';

/// A centralized provider for environment-specific constants.
///
/// This class uses a map to retrieve environment data, avoiding large
/// switch-case statements and centralizing configuration in one place.
class AppConfig {
  final String apiKey;
  final String baseUrl;
  final Environment environment;

  const AppConfig._({
    required this.apiKey,
    required this.baseUrl,
    required this.environment,
  });

  /// A map holding the configuration data for each environment.
  static final Map<Environment, AppConfig> _envData = {
    Environment.dev: _devEnvData,
    Environment.stage: _stageEnvData,
    Environment.prod: _prodEnvData,
  };

  /// Retrieves the configuration data for a specific [Environment].
  static AppConfig get(Environment env) => _envData[env]!;

  /// Configuration for the Development environment, loaded from `.env.dev`.
  static final AppConfig _devEnvData = AppConfig._(
    apiKey: EnvDev.apiKey,
    baseUrl: EnvDev.baseUrl,
    environment: Environment.dev,
  );

  /// Configuration for the Staging environment, loaded from `.env.stage`.
  static final AppConfig _stageEnvData = AppConfig._(
    apiKey: EnvStage.apiKey,
    baseUrl: EnvStage.baseUrl,
    environment: Environment.prod,
  );

  /// Configuration for the Production environment, loaded from `.env.prod`.
  static final AppConfig _prodEnvData = AppConfig._(
    apiKey: EnvProd.apiKey,
    baseUrl: EnvProd.baseUrl,
    environment: Environment.prod,
  );
}
