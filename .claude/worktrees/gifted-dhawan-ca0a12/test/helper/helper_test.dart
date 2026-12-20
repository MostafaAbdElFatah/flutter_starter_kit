import 'package:dio/dio.dart';

import 'package:mockito/annotations.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:saudi_guide/core/env/env_data.dart';
import 'package:saudi_guide/core/infrastructure/data/network/api_response_parser.dart';

import 'package:saudi_guide/core/utils/app_locale.dart';
import 'package:saudi_guide/features/onboarding/data/data_sources/onboarding_local_datasource.dart';
import 'package:saudi_guide/core/infrastructure/data//storage/storage_service.dart';
import 'package:saudi_guide/core/infrastructure/data/storage/secure_storage_service.dart';
import 'package:saudi_guide/core/infrastructure/data/network/api_endpoint.dart';
import 'package:saudi_guide/core/infrastructure/data/network/api_client.dart';
import 'package:saudi_guide/core/infrastructure/data/network/network_connectivity.dart';
import 'package:saudi_guide/core/utils/device_services.dart';
import 'package:saudi_guide/core/utils/platform_checker.dart';
import 'package:saudi_guide/features/auth/domain/use_cases/delete_account_usecase.dart';
import 'package:saudi_guide/features/auth/domain/use_cases/get_authenticated_user_usecase.dart';
import 'package:saudi_guide/features/auth/domain/use_cases/login_usecase.dart';
import 'package:saudi_guide/features/auth/domain/use_cases/logout_usecase.dart';
import 'package:saudi_guide/features/auth/domain/use_cases/register_usecase.dart';
import 'package:saudi_guide/features/auth/data/data_source/auth_local_data_source.dart';
import 'package:saudi_guide/features/auth/data/data_source/auth_remote_data_source.dart';
import 'package:saudi_guide/features/auth/data/models/auth_endpoint.dart';
import 'package:saudi_guide/features/auth/data/models/user_model.dart';
import 'package:saudi_guide/features/auth/domain/repository/auth_repository.dart';


@GenerateMocks([
  // Network
  Dio,
  AppConfig,
  APIEndpoint,
  Connectivity,
  AppLocaleState,
  APIResponseParser,
  RequestInterceptorHandler,
  UserModel,
  APIClient,
  NetworkConnectivity,


  // Storage
  FlutterSecureStorage,
  DiskCacheService,
  SecureStorageService,

  // DeviceServices
  IosUtsname,
  IosDeviceInfo,
  AndroidDeviceInfo,
  DeviceInfoPlugin,
  PlatformChecker,
  DeviceServices,

  // Auth
  AuthEndpoints,
  AuthLocalDataSource,
  AuthRemoteDataSource,
  AuthRepository,
  LoginUseCase,
  LogoutUseCase,
  GetAuthenticatedUserUseCase,

  // Onboarding
  OnboardingLocalDataSource,
])
void main() {}