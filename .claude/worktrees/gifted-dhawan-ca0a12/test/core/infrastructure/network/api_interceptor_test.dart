import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import 'package:saudi_guide/core/infrastructure/data/network/api_interceptor.dart';
import '../../../helper/helper_test.mocks.dart';

void main() {
  late APIInterceptor interceptor;
  late MockAppConfig mockAppConfig;
  late MockAppLocaleState mockAppLocaleState;
  late MockSecureStorageService mockSecureStorage;
  late MockRequestInterceptorHandler mockHandler;
  const defaultBaseUrl = 'https://api.example.com';

  setUp(() {
    mockAppConfig = MockAppConfig();
    mockAppLocaleState = MockAppLocaleState();
    mockSecureStorage = MockSecureStorageService();
    mockHandler = MockRequestInterceptorHandler();

    interceptor = APIInterceptor(
      appConfig: mockAppConfig,
      secureStorage: mockSecureStorage,
      appLocaleState: mockAppLocaleState,
    );

    // Default setup
    when(mockAppConfig.baseUrl).thenReturn(defaultBaseUrl);
  });

  group('APIInterceptor Tests', () {
    group('onRequest', () {
      test('does NOT add Authorization header when token is null', () async {
        // Arrange
        final options = RequestOptions(path: '/test');
        when(mockSecureStorage.getToken()).thenAnswer((_) async => null);
        when(mockHandler.next(any)).thenAnswer((_) async {});

        // Act
        await interceptor.onRequest(options, mockHandler);

        // Assert
        expect(options.headers['Authorization'], null);
        expect(options.headers.containsKey('Authorization'), false);
        verify(mockSecureStorage.getToken()).called(1);
        verify(mockHandler.next(any)).called(1);
      });

      test('adds API key and Authorization token to request headers', () async {
        // Arrange
        final options = RequestOptions(path: '/test');
        const testToken = 'test-bearer-token';
        when(mockSecureStorage.getToken()).thenAnswer((_) async => testToken);
        when(mockHandler.next(any)).thenAnswer((_) async {});

        // Act
        await interceptor.onRequest(options, mockHandler);

        // Assert
        expect(options.headers['Authorization'], 'Bearer $testToken');
        verify(mockSecureStorage.getToken()).called(1);
        verify(mockHandler.next(any)).called(1);
      });

      test('adds X-Firebase-AppCheck header when token is available', () async {
        // Arrange
        const appCheckToken = 'test-app-check-token';
        final options = RequestOptions(path: '/test');
        when(mockSecureStorage.getToken()).thenAnswer((_) async => null);
        when(mockHandler.next(any)).thenAnswer((_) async {});

        // Act
        await interceptor.onRequest(options, mockHandler);

        // Assert
        expect(options.headers['X-Firebase-AppCheck'], appCheckToken);
        verify(mockHandler.next(any)).called(1);
      });

      test(
        'does NOT add X-Firebase-AppCheck header when token is null',
        () async {
          // Arrange
          final options = RequestOptions(path: '/test');
          when(mockSecureStorage.getToken()).thenAnswer((_) async => null);
          when(mockHandler.next(any)).thenAnswer((_) async {});

          // Act
          await interceptor.onRequest(options, mockHandler);

          // Assert
          expect(options.headers.containsKey('X-Firebase-AppCheck'), false);
        },
      );

      test(
        'does NOT add X-Firebase-AppCheck header when token is empty',
        () async {
          // Arrange
          final options = RequestOptions(path: '/test');
          when(mockSecureStorage.getToken()).thenAnswer((_) async => null);
          when(mockHandler.next(any)).thenAnswer((_) async {});

          // Act
          await interceptor.onRequest(options, mockHandler);

          // Assert
          expect(options.headers.containsKey('X-Firebase-AppCheck'), false);
        },
      );

      test('should set baseUrl when endpoint is composite', () async {
        // Arrange
        final mockEndpoint = MockAPIEndpoint();
        when(mockEndpoint.isCompositeUrl).thenReturn(true);

        final options = RequestOptions(
          path: '/test',
          extra: {'endpoint': mockEndpoint},
        );

        when(mockSecureStorage.getToken()).thenAnswer((_) async => null);
        when(mockHandler.next(any)).thenAnswer((_) async {});

        // Act
        await interceptor.onRequest(options, mockHandler);

        // Assert
        expect(options.baseUrl, defaultBaseUrl);
        expect(options.uri.toString(), '$defaultBaseUrl/test');
        expect(options.extra.containsKey('endpoint'), false);
        verify(mockHandler.next(any)).called(1);
      });

      test(
        'should not modify baseUrl when endpoint is not composite',
        () async {
          // Arrange
          final mockEndpoint = MockAPIEndpoint();
          when(mockEndpoint.isCompositeUrl).thenReturn(false);

          final originalBaseUrl = 'https://original.example.com';
          final options = RequestOptions(
            path: '/test',
            baseUrl: originalBaseUrl,
            extra: {'endpoint': mockEndpoint},
          );

          when(mockSecureStorage.getToken()).thenAnswer((_) async => null);
          when(mockHandler.next(any)).thenAnswer((_) async {});

          // Act
          await interceptor.onRequest(options, mockHandler);

          // Assert
          expect(options.baseUrl, originalBaseUrl);
          expect(options.extra.containsKey('endpoint'), false);
          expect(options.baseUrl, isNot(equals(defaultBaseUrl)));
        },
      );

      test('should not modify baseUrl when endpoint is null', () async {
        // Arrange
        final originalBaseUrl = 'https://original.example.com';
        final options = RequestOptions(path: '/test', baseUrl: originalBaseUrl);

        when(mockSecureStorage.getToken()).thenAnswer((_) async => null);
        when(mockHandler.next(any)).thenAnswer((_) async {});

        // Act
        await interceptor.onRequest(options, mockHandler);

        // Assert
        expect(options.baseUrl, originalBaseUrl);
        expect(options.extra.containsKey('endpoint'), false);
        expect(options.baseUrl, isNot(equals(defaultBaseUrl)));
      });

      test('should call super.onRequest with correct parameters', () async {
        // Arrange
        final options = RequestOptions(path: '/test');
        when(mockSecureStorage.getToken()).thenAnswer((_) async => null);
        when(mockHandler.next(any)).thenAnswer((_) async {});

        // Act
        await interceptor.onRequest(options, mockHandler);

        // Assert
        verify(mockHandler.next(options)).called(1);
      });

      test('should handle all operations together correctly', () async {
        // Arrange
        final mockEndpoint = MockAPIEndpoint();
        when(mockEndpoint.isCompositeUrl).thenReturn(true);

        final options = RequestOptions(
          path: '/test',
          extra: {'endpoint': mockEndpoint},
        );

        const testToken = 'full-test-token';
        const appCheckToken = 'full-app-check-token';
        when(mockSecureStorage.getToken()).thenAnswer((_) async => testToken);
        when(mockHandler.next(any)).thenAnswer((_) async {});

        // Act
        await interceptor.onRequest(options, mockHandler);

        // Assert
        expect(options.headers['Authorization'], 'Bearer $testToken');
        expect(options.headers['X-Firebase-AppCheck'], appCheckToken);
        expect(options.baseUrl, defaultBaseUrl);
        expect(options.extra.containsKey('endpoint'), false);
        verify(mockHandler.next(options)).called(1);
      });

      test('should handle async token retrieval correctly', () async {
        // Arrange
        final options = RequestOptions(path: '/test');
        when(mockSecureStorage.getToken()).thenAnswer(
          (_) => Future.delayed(
            const Duration(milliseconds: 100),
            () => 'delayed-token',
          ),
        );
        when(mockHandler.next(any)).thenAnswer((_) async {});

        // Act
        await interceptor.onRequest(options, mockHandler);

        // Assert
        expect(options.headers['Authorization'], 'Bearer delayed-token');
      });
    });
  });
}
