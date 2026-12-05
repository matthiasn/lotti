import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/features/ai/model/inference_error.dart';
import 'package:lotti/features/ai/repository/inference_http_exception.dart';
import 'package:lotti/features/ai/repository/ollama_inference_repository.dart'
    show ModelNotInstalledException;
import 'package:lotti/features/ai/repository/transcription_exception.dart';
import 'package:lotti/features/ai/util/ai_error_utils.dart';
import 'package:openai_dart/openai_dart.dart'
    show
        ApiException,
        AuthenticationException,
        InternalServerException,
        NotFoundException;

// A generic error class that might have a body or message
class TestErrorWithMessage {
  new({this.message});
  final String? message;

  @override
  String toString() => 'TestErrorWithMessage: ${message ?? "No message"}';
}

// An error class that might have a body which could be a Map or a JSON String
class TestErrorWithBody {
  new({this.body});
  final dynamic body;

  @override
  String toString() => 'TestErrorWithBody: ${body?.toString() ?? "No body"}';
}

// A simple custom error class
class CustomError {
  new(this.customInfo);
  final String customInfo;

  @override
  String toString() => 'CustomError: $customInfo';
}

// Helper for the prioritization test
class TestErrorWithBodyAndMessage {
  new({this.body, this.message});
  // Read dynamically by AiErrorUtils (error.body / error.message), which the
  // analyzer cannot see.
  final dynamic body;
  final String? message;

  @override
  String toString() => 'TestErrorWithBodyAndMessage';
}

// Helper for testing error.toString() that returns literal "null"
class TestErrorToStringReturnsLiteralNull {
  @override
  String toString() => 'null';
}

// Helper for testing error.toString() that returns an empty string
class TestErrorToStringReturnsEmpty {
  @override
  String toString() => '  '; // Whitespace
}

// Mock OpenAI error for runtime type testing
// Mock RequestException for runtime type testing
class _MockRequestException {
  new(this.code, this.message);
  final String code;
  final String message;

  @override
  String toString() => 'RequestException: $code $message';
}

enum _GeneratedErrorCategoryShape {
  failedHostLookup,
  connectionRefused,
  connectionClosed,
  timeoutException,
  timedOut,
  unauthorized401,
  rateLimit429,
  badRequest400,
  server500,
  server502,
  server503,
  modelNotFound404,
  generic404,
  unknown,
}

class _GeneratedCategorizedError {
  const new({
    required this.shape,
    required this.seed,
  });

  final _GeneratedErrorCategoryShape shape;
  final int seed;

  Object get raw => switch (shape) {
    _GeneratedErrorCategoryShape.failedHostLookup =>
      'SocketException: Failed host lookup: api-$seed.example.com',
    _GeneratedErrorCategoryShape.connectionRefused =>
      'Connection refused by generated server $seed',
    _GeneratedErrorCategoryShape.connectionClosed =>
      'Connection closed while reading generated response $seed',
    _GeneratedErrorCategoryShape.timeoutException =>
      'TimeoutException: generated request $seed',
    _GeneratedErrorCategoryShape.timedOut =>
      'generated request $seed timed out',
    _GeneratedErrorCategoryShape.unauthorized401 =>
      'HTTP 401 Unauthorized generated $seed',
    _GeneratedErrorCategoryShape.rateLimit429 =>
      'HTTP 429 Rate limit exceeded generated $seed',
    _GeneratedErrorCategoryShape.badRequest400 =>
      'HTTP 400 Bad Request generated $seed',
    _GeneratedErrorCategoryShape.server500 =>
      'HTTP 500 Internal Server Error generated $seed',
    _GeneratedErrorCategoryShape.server502 =>
      'HTTP 502 Bad Gateway generated $seed',
    _GeneratedErrorCategoryShape.server503 =>
      'HTTP 503 Service Unavailable generated $seed',
    _GeneratedErrorCategoryShape.modelNotFound404 =>
      'HTTP 404 model generated-$seed not found',
    _GeneratedErrorCategoryShape.generic404 =>
      'HTTP 404 generated resource missing $seed',
    _GeneratedErrorCategoryShape.unknown =>
      'Generated unclassified AI error $seed',
  };

  InferenceErrorType get expectedType => switch (shape) {
    _GeneratedErrorCategoryShape.failedHostLookup =>
      InferenceErrorType.networkConnection,
    _GeneratedErrorCategoryShape.connectionRefused =>
      InferenceErrorType.networkConnection,
    _GeneratedErrorCategoryShape.connectionClosed =>
      InferenceErrorType.networkConnection,
    _GeneratedErrorCategoryShape.timeoutException => InferenceErrorType.timeout,
    _GeneratedErrorCategoryShape.timedOut => InferenceErrorType.timeout,
    _GeneratedErrorCategoryShape.unauthorized401 =>
      InferenceErrorType.authentication,
    _GeneratedErrorCategoryShape.rateLimit429 => InferenceErrorType.rateLimit,
    _GeneratedErrorCategoryShape.badRequest400 =>
      InferenceErrorType.invalidRequest,
    _GeneratedErrorCategoryShape.server500 => InferenceErrorType.serverError,
    _GeneratedErrorCategoryShape.server502 => InferenceErrorType.serverError,
    _GeneratedErrorCategoryShape.server503 => InferenceErrorType.serverError,
    _GeneratedErrorCategoryShape.modelNotFound404 =>
      InferenceErrorType.invalidRequest,
    _GeneratedErrorCategoryShape.generic404 => InferenceErrorType.unknown,
    _GeneratedErrorCategoryShape.unknown => InferenceErrorType.unknown,
  };

  String get expectedMessageFragment => switch (shape) {
    _GeneratedErrorCategoryShape.failedHostLookup =>
      'Unable to resolve the server address',
    _GeneratedErrorCategoryShape.connectionRefused => 'Connection refused',
    _GeneratedErrorCategoryShape.connectionClosed =>
      'Connection was closed unexpectedly',
    _GeneratedErrorCategoryShape.timeoutException => 'timed out',
    _GeneratedErrorCategoryShape.timedOut => 'timed out',
    _GeneratedErrorCategoryShape.unauthorized401 => 'Authentication failed',
    _GeneratedErrorCategoryShape.rateLimit429 => 'Rate limit exceeded',
    _GeneratedErrorCategoryShape.badRequest400 => 'HTTP 400 Bad Request',
    _GeneratedErrorCategoryShape.server500 => 'AI service is experiencing',
    _GeneratedErrorCategoryShape.server502 => 'AI service is experiencing',
    _GeneratedErrorCategoryShape.server503 => 'AI service is experiencing',
    _GeneratedErrorCategoryShape.modelNotFound404 =>
      'model generated-$seed not found',
    _GeneratedErrorCategoryShape.generic404 =>
      'HTTP 404 generated resource missing $seed',
    _GeneratedErrorCategoryShape.unknown =>
      'Generated unclassified AI error $seed',
  };

  @override
  String toString() {
    return '_GeneratedCategorizedError(shape: $shape, seed: $seed)';
  }
}

extension _AnyGeneratedCategorizedError on glados.Any {
  glados.Generator<_GeneratedErrorCategoryShape> get errorCategoryShape =>
      glados.AnyUtils(this).choose(_GeneratedErrorCategoryShape.values);

  glados.Generator<_GeneratedCategorizedError> get categorizedError =>
      glados.CombinableAny(this).combine2(
        errorCategoryShape,
        glados.IntAnys(this).intInRange(0, 10000),
        (
          _GeneratedErrorCategoryShape shape,
          int seed,
        ) => _GeneratedCategorizedError(shape: shape, seed: seed),
      );
}

void main() {
  group('AiErrorUtils', () {
    group('categorizeError', () {
      test('categorizes SocketException as network connection error', () {
        const error = SocketException('Failed to connect');
        final result = AiErrorUtils.categorizeError(error);

        expect(result.type, InferenceErrorType.networkConnection);
        expect(result.message, contains('Unable to connect'));
      });

      test('categorizes "Failed host lookup" as network connection error', () {
        const error = 'SocketException: Failed host lookup: api.example.com';
        final result = AiErrorUtils.categorizeError(error);

        expect(result.type, InferenceErrorType.networkConnection);
        expect(
          result.message,
          contains('Unable to resolve the server address'),
        );
      });

      test('categorizes "Connection refused" as network connection error', () {
        const error = 'Connection refused';
        final result = AiErrorUtils.categorizeError(error);

        expect(result.type, InferenceErrorType.networkConnection);
        expect(result.message, contains('Connection refused'));
      });

      test('categorizes timeout errors correctly', () {
        const error = 'TimeoutException: Request timed out';
        final result = AiErrorUtils.categorizeError(error);

        expect(result.type, InferenceErrorType.timeout);
        expect(result.message, contains('timed out'));
      });

      test('categorizes 401 errors as authentication errors', () {
        const error = 'HTTP 401 Unauthorized';
        final result = AiErrorUtils.categorizeError(error);

        expect(result.type, InferenceErrorType.authentication);
        expect(result.message, contains('Authentication failed'));
      });

      test('categorizes 429 errors as rate limit errors', () {
        const error = 'HTTP 429 Rate limit exceeded';
        final result = AiErrorUtils.categorizeError(error);

        expect(result.type, InferenceErrorType.rateLimit);
        expect(result.message, contains('Rate limit exceeded'));
      });

      test('categorizes 400 errors as invalid request errors', () {
        const error = 'HTTP 400 Bad Request';
        final result = AiErrorUtils.categorizeError(error);

        expect(result.type, InferenceErrorType.invalidRequest);
        expect(result.message, contains('HTTP 400 Bad Request'));
      });

      test('categorizes 500 errors as server errors', () {
        const error = 'HTTP 500 Internal Server Error';
        final result = AiErrorUtils.categorizeError(error);

        expect(result.type, InferenceErrorType.serverError);
        expect(
          result.message,
          contains('The AI service is experiencing issues'),
        );
      });

      test('categorizes 502 errors as server errors', () {
        const error = 'HTTP 502 Bad Gateway';
        final result = AiErrorUtils.categorizeError(error);

        expect(result.type, InferenceErrorType.serverError);
        expect(
          result.message,
          contains('The AI service is experiencing issues'),
        );
      });

      test('categorizes 503 errors as server errors', () {
        const error = 'HTTP 503 Service Unavailable';
        final result = AiErrorUtils.categorizeError(error);

        expect(result.type, InferenceErrorType.serverError);
        expect(
          result.message,
          contains('The AI service is experiencing issues'),
        );
      });

      test('categorizes unknown errors correctly', () {
        const error = 'Some random error';
        final result = AiErrorUtils.categorizeError(error);

        expect(result.type, InferenceErrorType.unknown);
        expect(result.message, 'Some random error');
      });

      test('handles null errors', () {
        final result = AiErrorUtils.categorizeError(null);

        expect(result.type, InferenceErrorType.unknown);
        expect(result.message, 'An unknown error occurred');
      });

      test('handles API errors with 401 status code', () {
        const error = 'RequestException: 401 Unauthorized';

        final result = AiErrorUtils.categorizeError(error);

        expect(result.type, InferenceErrorType.authentication);
        expect(result.message, contains('Authentication failed'));
      });

      test('preserves original error', () {
        const error = 'Test error';
        final result = AiErrorUtils.categorizeError(error);

        expect(result.originalError, error);
      });

      glados.Glados(
        glados.any.categorizedError,
        glados.ExploreConfig(numRuns: 180),
      ).test('matches generated string categorization semantics', (scenario) {
        final result = AiErrorUtils.categorizeError(scenario.raw);

        expect(result.type, scenario.expectedType, reason: '$scenario');
        expect(
          result.message,
          contains(scenario.expectedMessageFragment),
          reason: '$scenario',
        );
        expect(result.originalError, scenario.raw, reason: '$scenario');
      }, tags: 'glados');

      test('handles Ollama model not found error', () {
        const error = ApiException(
          message: 'model "gemma3:12b-it-qat" not found, try pulling it first',
          statusCode: 404,
          type: 'api_error',
          body: {
            'error': {
              'message':
                  'model "gemma3:12b-it-qat" not found, try pulling it first',
              'type': 'api_error',
              'param': null,
              'code': null,
            },
          },
        );

        final result = AiErrorUtils.categorizeError(error);

        expect(result.type, InferenceErrorType.invalidRequest);
        expect(result.message, contains('model "gemma3:12b-it-qat" not found'));
        expect(result.message, contains('try pulling it first'));
      });

      test('handles generic model not found error', () {
        const error = ApiException(
          message: 'The model gpt-5 not found',
          statusCode: 404,
          body: {
            'error': {'message': 'The model gpt-5 not found'},
          },
        );

        final result = AiErrorUtils.categorizeError(error);

        expect(result.type, InferenceErrorType.invalidRequest);
        expect(result.message, contains('The model gpt-5 not found'));
      });

      test('handles network errors with different messages', () {
        const connectionClosedError = 'SocketException: Connection closed';
        final result1 = AiErrorUtils.categorizeError(connectionClosedError);
        expect(result1.type, InferenceErrorType.networkConnection);
        expect(result1.message, contains('Connection was closed unexpectedly'));

        const noAddressError = 'No address associated with hostname';
        final result2 = AiErrorUtils.categorizeError(noAddressError);
        expect(result2.type, InferenceErrorType.networkConnection);
        expect(
          result2.message,
          contains('Unable to resolve the server address'),
        );

        const genericNetworkError = 'SocketException: Network error';
        final result3 = AiErrorUtils.categorizeError(genericNetworkError);
        expect(result3.type, InferenceErrorType.networkConnection);
        expect(
          result3.message,
          contains('Unable to connect to the AI service'),
        );
      });

      test('handles OpenAI API errors with different runtime types', () {
        // openai_dart's typed 401, whose text carries no status
        const openAiError = AuthenticationException(message: 'Unauthorized');
        final result1 = AiErrorUtils.categorizeError(openAiError);
        expect(result1.type, InferenceErrorType.authentication);

        // Mock error with RequestException runtime type
        final requestError = _MockRequestException(
          '429',
          'Rate limit exceeded',
        );
        final result2 = AiErrorUtils.categorizeError(requestError);
        expect(result2.type, InferenceErrorType.rateLimit);
      });

      test('handles 404 errors that are not model related', () {
        const error = 'HTTP 404 Not Found - Endpoint does not exist';
        final result = AiErrorUtils.categorizeError(error);
        // This gets categorized as unknown because it doesn't match OpenAI/RequestException pattern
        // and the 404 check happens after the API error type check
        expect(result.type, InferenceErrorType.unknown);
        expect(result.message, contains('HTTP 404 Not Found'));
      });

      test('handles server errors with different status codes', () {
        const error504 = 'HTTP 504 Gateway Timeout';
        final result1 = AiErrorUtils.categorizeError(error504);
        expect(result1.type, InferenceErrorType.serverError);
        expect(result1.message, contains('AI service is experiencing issues'));

        const badGatewayError = 'Bad Gateway error occurred';
        final result2 = AiErrorUtils.categorizeError(badGatewayError);
        expect(result2.type, InferenceErrorType.serverError);

        const serviceUnavailableError = 'Service Unavailable';
        final result3 = AiErrorUtils.categorizeError(serviceUnavailableError);
        expect(result3.type, InferenceErrorType.serverError);
      });

      test('categorizeError preserves originalError for all error types', () {
        final testCases = [
          (
            const SocketException('Network error'),
            InferenceErrorType.networkConnection,
          ),
          ('TimeoutException', InferenceErrorType.timeout),
          ('401 Unauthorized', InferenceErrorType.authentication),
          ('429 Rate limit', InferenceErrorType.rateLimit),
          ('400 Bad Request', InferenceErrorType.invalidRequest),
          ('500 Server Error', InferenceErrorType.serverError),
          ('Unknown error', InferenceErrorType.unknown),
        ];

        for (final (error, expectedType) in testCases) {
          final result = AiErrorUtils.categorizeError(error);
          expect(result.originalError, error);
          expect(result.type, expectedType);
        }
      });

      test('handles API errors through _handleApiError', () {
        // Test 404 resource not found (non-model)
        const notFoundError = NotFoundException(message: 'Not Found');
        final result1 = AiErrorUtils.categorizeError(notFoundError);
        expect(
          result1.type,
          InferenceErrorType.invalidRequest,
        ); // 404 errors are categorized as invalidRequest
        expect(result1.message, contains('Not Found'));

        // Test 500 server error through API error handler
        const serverError = InternalServerException(
          message: 'Internal Server Error',
          statusCode: 500,
        );
        final result2 = AiErrorUtils.categorizeError(serverError);
        expect(result2.type, InferenceErrorType.serverError);

        // Test 502 Bad Gateway through API error handler
        const badGatewayError = InternalServerException(
          message: 'Bad Gateway',
          statusCode: 502,
        );
        final result3 = AiErrorUtils.categorizeError(badGatewayError);
        expect(result3.type, InferenceErrorType.serverError);

        // Test 503 Service Unavailable through API error handler
        const unavailableError = InternalServerException(
          message: 'Service Unavailable',
          statusCode: 503,
        );
        final result4 = AiErrorUtils.categorizeError(unavailableError);
        expect(result4.type, InferenceErrorType.serverError);

        // Test 504 Gateway Timeout through API error handler
        const timeoutError = InternalServerException(
          message: 'Gateway Timeout',
          statusCode: 504,
        );
        final result5 = AiErrorUtils.categorizeError(timeoutError);
        expect(result5.type, InferenceErrorType.serverError);
      });

      test('handles timeout variations', () {
        const timeoutVariations = [
          'Operation timed out',
          'Request timeout',
          'The operation has timed out',
        ];

        for (final error in timeoutVariations) {
          final result = AiErrorUtils.categorizeError(error);
          expect(result.type, InferenceErrorType.timeout);
          expect(result.message, contains('timed out'));
        }
      });

      test('handles edge cases in error detection', () {
        // Error message containing multiple status codes
        const multiStatusError =
            'Error: 401 Unauthorized, then 500 Server Error';
        final result1 = AiErrorUtils.categorizeError(multiStatusError);
        // Should match first status code found
        expect(result1.type, InferenceErrorType.authentication);

        // Empty error string
        const emptyError = '';
        final result2 = AiErrorUtils.categorizeError(emptyError);
        expect(result2.type, InferenceErrorType.unknown);
        expect(result2.message, '');

        // Error with only whitespace
        const whitespaceError = '   ';
        final result3 = AiErrorUtils.categorizeError(whitespaceError);
        expect(result3.type, InferenceErrorType.unknown);
        expect(result3.message, '   ');
      });
    });

    group('extractDetailedErrorMessage', () {
      test('extracts detail from error.body.detail where body is a Map', () {
        final error = TestErrorWithBody(
          body: {'detail': 'Detailed error from map body'},
        );
        expect(
          AiErrorUtils.extractDetailedErrorMessage(error),
          equals('Detailed error from map body'),
        );
      });

      test(
        'extracts detail from error.body.detail where detail is not a string',
        () {
          final error = TestErrorWithBody(body: {'detail': 12345});
          expect(
            AiErrorUtils.extractDetailedErrorMessage(error),
            equals('12345'), // Should be stringified
          );
        },
      );

      test('extracts detail from error.body where body is a JSON string', () {
        final error = TestErrorWithBody(
          body: '{"detail": "Detailed error from JSON string"}',
        );
        expect(
          AiErrorUtils.extractDetailedErrorMessage(error),
          equals('Detailed error from JSON string'),
        );
      });

      test('extracts a top-level message from a JSON string body', () {
        final error = TestErrorWithBody(
          body: '{"message": "Quota exhausted for Waddle One"}',
        );
        expect(
          AiErrorUtils.extractDetailedErrorMessage(error),
          equals('Quota exhausted for Waddle One'),
        );
      });

      test('extracts message from nested error.message structure', () {
        final error = TestErrorWithBody(
          body: {
            'error': {
              'message': 'model "llama2" not found, try pulling it first',
              'type': 'api_error',
            },
          },
        );
        expect(
          AiErrorUtils.extractDetailedErrorMessage(error),
          equals('model "llama2" not found, try pulling it first'),
        );
      });

      test('extracts message from nested error structure in JSON string', () {
        final error = TestErrorWithBody(
          body: '{"error": {"message": "Model not available", "code": "model_not_found"}}',
        );
        expect(
          AiErrorUtils.extractDetailedErrorMessage(error),
          equals('Model not available'),
        );
      });

      test(
        'extracts message from error.message if body.detail is not present',
        () {
          final error = TestErrorWithMessage(message: 'Error message property');
          expect(
            AiErrorUtils.extractDetailedErrorMessage(error),
            equals('Error message property'),
          );
        },
      );

      test('uses error.toString() if no body.detail or message is present', () {
        final error = CustomError('Custom info for toString');
        expect(
          AiErrorUtils.extractDetailedErrorMessage(error),
          equals('CustomError: Custom info for toString'),
        );
      });

      test(
        'uses defaultMessage if provided and no specific field is found on error, but error.toString() is still preferred if error is not null',
        () {
          final error = CustomError('Custom info for toString');
          // If the error object itself is not null, its toString() representation will be used
          // if no .body.detail or .message is found. The defaultMessage is a fallback for when error is null
          // or when the extracted message ends up being empty or literally "null".
          expect(
            AiErrorUtils.extractDetailedErrorMessage(
              error,
              defaultMessage: 'Provided default',
            ),
            equals(
              'CustomError: Custom info for toString',
            ), // error.toString() is preferred over defaultMessage here
          );

          // Test case where defaultMessage IS used because error itself might be problematic to stringify (e.g. null)
          // This is covered by the 'handles null input for error gracefully using defaultMessage' test.
          // Adding another scenario: if extracted detail/message is empty.
          final errorWithEmptyDetail = TestErrorWithBody(body: {'detail': ''});
          expect(
            AiErrorUtils.extractDetailedErrorMessage(
              errorWithEmptyDetail,
              defaultMessage: 'Used Default Because Extracted Was Empty',
            ),
            equals('Used Default Because Extracted Was Empty'),
          );
        },
      );

      test(
        'handles error.body being a Map without a "detail" key (falls back to message or toString)',
        () {
          final error = TestErrorWithBody(body: {'other_key': 'some value'});
          expect(
            AiErrorUtils.extractDetailedErrorMessage(error),
            equals(
              'TestErrorWithBody: {other_key: some value}',
            ), // Falls back to toString of error
          );
        },
      );

      test(
        'handles error.body being an unparsable JSON string (falls back to message or toString)',
        () {
          final error = TestErrorWithBody(body: 'not a json string');
          expect(
            AiErrorUtils.extractDetailedErrorMessage(error),
            equals(
              'TestErrorWithBody: not a json string',
            ), // Falls back to toString of error
          );
        },
      );

      test(
        'handles error.body being null (falls back to message or toString)',
        () {
          final error = TestErrorWithBody();
          expect(
            AiErrorUtils.extractDetailedErrorMessage(error),
            equals(
              'TestErrorWithBody: No body',
            ), // Falls back to toString of error
          );
        },
      );

      test('handles error.message being null (falls back to toString)', () {
        final error = TestErrorWithMessage();
        expect(
          AiErrorUtils.extractDetailedErrorMessage(error),
          equals(
            'TestErrorWithMessage: No message',
          ), // Falls back to toString of error
        );
      });

      test(
        'handles empty string in body.detail, falls back to message or toString if logic allows (current is empty string)',
        () {
          final error = TestErrorWithBody(body: {'detail': ''});
          // Current implementation will return empty string if detail is empty. Then trim check makes it use default/toString()
          expect(
            AiErrorUtils.extractDetailedErrorMessage(
              error,
              defaultMessage: 'Fallback',
            ),
            equals('Fallback'),
          );
        },
      );

      test(
        'handles empty string in error.message, falls back to toString if logic allows (current is empty string)',
        () {
          final error = TestErrorWithMessage(message: '');
          expect(
            AiErrorUtils.extractDetailedErrorMessage(
              error,
              defaultMessage: 'Fallback',
            ),
            equals('Fallback'),
          );
        },
      );

      test('handles input error being a simple string', () {
        const errorString = 'This is a simple string error';
        expect(
          AiErrorUtils.extractDetailedErrorMessage(errorString),
          equals(errorString),
        );
      });

      test('prioritizes error.message in body over top-level message', () {
        // When body contains error.message structure, it's prioritized
        final dynamicError = TestErrorWithBodyAndMessage(
          body: {
            'error': {
              'message': 'Error message from body',
            },
          },
          message: 'Top level message',
        );

        expect(
          AiErrorUtils.extractDetailedErrorMessage(dynamicError),
          equals('Error message from body'),
        );
      });

      test(
        'prioritizes message over toString if body.detail is not present',
        () {
          final error = TestErrorWithMessage(message: 'Use this message');
          // toString() for TestErrorWithMessage would be 'TestErrorWithMessage: Use this message'
          expect(
            AiErrorUtils.extractDetailedErrorMessage(error),
            equals('Use this message'),
          );
        },
      );

      test('handles null input for error gracefully using defaultMessage', () {
        expect(
          AiErrorUtils.extractDetailedErrorMessage(
            null,
            defaultMessage: 'Null error occurred',
          ),
          equals('Null error occurred'),
        );
      });

      test(
        'handles null input for error gracefully when no defaultMessage',
        () {
          // Expect the specific string returned by the utility for a null error without a default.
          expect(
            AiErrorUtils.extractDetailedErrorMessage(
              null,
            ), // No defaultMessage provided
            equals('Unknown error (null object)'),
          );
        },
      );

      test(
        "if extracted message is literally 'null' or empty, uses defaultMessage or error.toString()",
        () {
          final errorWithNullDetail = TestErrorWithBody(
            body: {'detail': null},
          ); // detail field exists but is null
          expect(
            AiErrorUtils.extractDetailedErrorMessage(
              errorWithNullDetail,
              defaultMessage: 'Fallback for null detail',
            ),
            equals(
              'Fallback for null detail',
            ), // 'detail' was accessed, was null, so extractedMessage became "null", then fallback
          );

          final errorWithEmptyDetailString = TestErrorWithBody(
            body: {'detail': '  '},
          ); // Whitespace only
          expect(
            AiErrorUtils.extractDetailedErrorMessage(
              errorWithEmptyDetailString,
              defaultMessage: 'Fallback for empty detail',
            ),
            equals(
              'Fallback for empty detail',
            ), // 'detail' was accessed, was empty, then fallback
          );

          final errorWithMessageAsNull = TestErrorWithMessage(); // message field exists but is effectively null by default
          expect(
            AiErrorUtils.extractDetailedErrorMessage(
              errorWithMessageAsNull,
              defaultMessage: 'Fallback for null message',
            ),
            equals(
              'Fallback for null message',
            ), // 'message' was accessed, was null, so extractedMessage became "null", then fallback
          );

          final errorWithEmptyMessageString = TestErrorWithMessage(
            message: '  ',
          ); // message field exists, is whitespace
          expect(
            AiErrorUtils.extractDetailedErrorMessage(
              errorWithEmptyMessageString,
              defaultMessage: 'Fallback for empty message',
            ),
            equals(
              'Fallback for empty message',
            ), // 'message' was accessed, was empty, then fallback
          );

          // Case: No specific field, error.toString() itself results in "null"
          // This test simulates if error.toString() was literally the string "null"
          final errorToStringIsNullLiteral =
              TestErrorToStringReturnsLiteralNull();
          expect(
            AiErrorUtils.extractDetailedErrorMessage(
              errorToStringIsNullLiteral,
              defaultMessage: 'Fallback for toString as literal null',
            ),
            equals('Fallback for toString as literal null'),
          );

          // Case: No specific field, error.toString() itself results in an empty string
          final errorToStringIsEmptyLiteral = TestErrorToStringReturnsEmpty();
          expect(
            AiErrorUtils.extractDetailedErrorMessage(
              errorToStringIsEmptyLiteral,
              defaultMessage: 'Fallback for toString as empty literal',
            ),
            equals('Fallback for toString as empty literal'),
          );

          // Case: No specific field, error.toString() is a non-empty, non-"null" string that happens to contain "null"
          final errorToStringContainsNull = CustomError(
            'null',
          ); // Simulates error.toString() returning "CustomError: null"
          expect(
            AiErrorUtils.extractDetailedErrorMessage(
              errorToStringContainsNull,
              defaultMessage: 'This default should not be used',
            ),
            equals(
              'CustomError: null',
            ), // Utility should return the actual toString() if it's not literally "null" or empty
          );
        },
      );

      test('handles error.body.message when detail is not present', () {
        final error = TestErrorWithBody(body: {'message': 'Message from body'});
        expect(
          AiErrorUtils.extractDetailedErrorMessage(error),
          equals('Message from body'),
        );
      });

      test('handles extraction exceptions gracefully', () {
        // Create an error that throws when accessing properties
        final throwingError = _ThrowingError();
        expect(
          AiErrorUtils.extractDetailedErrorMessage(throwingError),
          equals('ThrowingError'),
        );
      });

      test('handles complex nested error structures', () {
        // Test deeply nested error structure
        final complexError = TestErrorWithBody(
          body: {
            'error': {
              'details': {
                'message': 'Should not find this',
              },
              'message': 'This is the correct message',
            },
          },
        );
        expect(
          AiErrorUtils.extractDetailedErrorMessage(complexError),
          equals('This is the correct message'),
        );
      });

      test('handles mixed error formats', () {
        // Error with both body.detail and body.error.message
        final mixedError = TestErrorWithBody(
          body: {
            'detail': 'Detail message',
            'error': {
              'message': 'Error message',
            },
          },
        );
        // The current implementation checks error.message first, then detail
        expect(
          AiErrorUtils.extractDetailedErrorMessage(mixedError),
          equals('Error message'),
        );
      });

      test('handles body as invalid JSON string', () {
        final invalidJsonError = TestErrorWithBody(
          body: '{"detail": "Missing closing brace"',
        );
        expect(
          AiErrorUtils.extractDetailedErrorMessage(invalidJsonError),
          equals('TestErrorWithBody: {"detail": "Missing closing brace"'),
        );
      });

      test('handles various null and empty combinations', () {
        // Body exists but detail is explicitly null - with default message
        final nullDetailError = TestErrorWithBody(
          body: {'detail': null},
        );
        expect(
          AiErrorUtils.extractDetailedErrorMessage(
            nullDetailError,
            defaultMessage: 'Default message',
          ),
          equals('Default message'),
        );

        // Message field exists but is null
        final nullMessageError = TestErrorWithMessage();
        expect(
          AiErrorUtils.extractDetailedErrorMessage(
            nullMessageError,
            defaultMessage: 'Default for null',
          ),
          equals('Default for null'),
        );
      });

      test('handles non-string detail values', () {
        // Detail is a number
        final numberDetail = TestErrorWithBody(body: {'detail': 404});
        expect(
          AiErrorUtils.extractDetailedErrorMessage(numberDetail),
          equals('404'),
        );

        // Detail is a boolean
        final boolDetail = TestErrorWithBody(body: {'detail': false});
        expect(
          AiErrorUtils.extractDetailedErrorMessage(boolDetail),
          equals('false'),
        );

        // Detail is a list
        final listDetail = TestErrorWithBody(
          body: {
            'detail': ['error1', 'error2'],
          },
        );
        expect(
          AiErrorUtils.extractDetailedErrorMessage(listDetail),
          equals('[error1, error2]'),
        );

        // Detail is a nested map
        final mapDetail = TestErrorWithBody(
          body: {
            'detail': {'code': 'E123', 'msg': 'Error'},
          },
        );
        expect(
          AiErrorUtils.extractDetailedErrorMessage(mapDetail),
          equals('{code: E123, msg: Error}'),
        );
      });

      test('extraction does not modify the original error', () {
        final mutableError = TestErrorWithBody(
          body: {'detail': 'Original message'},
        );

        final message1 = AiErrorUtils.extractDetailedErrorMessage(mutableError);
        final message2 = AiErrorUtils.extractDetailedErrorMessage(mutableError);

        expect(message1, equals(message2));
        expect(message1, equals('Original message'));
      });
    });
  });

  group('categorizeError uncovered branches', () {
    test('ModelNotInstalledException maps to invalidRequest', () {
      final result = AiErrorUtils.categorizeError(
        const ModelNotInstalledException('llama3'),
      );
      expect(result.type, InferenceErrorType.invalidRequest);
      expect(result.message, contains('not installed'));
    });

    test('OpenAI-style 404 for a missing model maps to invalidRequest', () {
      // runtimeType contains "RequestException" -> routed to _handleApiError.
      final result = AiErrorUtils.categorizeError(
        _RequestException('HTTP 404 Not Found: model gpt-9 not found'),
      );
      expect(result.type, InferenceErrorType.invalidRequest);
      expect(result.message, contains('not found'));
    });

    test('OpenAI-style 400 maps to invalidRequest', () {
      final result = AiErrorUtils.categorizeError(
        _RequestException('HTTP 400 Bad Request: malformed payload'),
      );
      expect(result.type, InferenceErrorType.invalidRequest);
    });

    for (final code in ['500', '502', '503', '504']) {
      test('OpenAI-style $code maps to serverError', () {
        final result = AiErrorUtils.categorizeError(
          _RequestException('HTTP $code Server problem'),
        );
        expect(result.type, InferenceErrorType.serverError);
        expect(result.message, contains('try again later'));
      });
    }

    test('an unrecognised API error falls back to unknown', () {
      final result = AiErrorUtils.categorizeError(
        _RequestException('something entirely unexpected'),
      );
      expect(result.type, InferenceErrorType.unknown);
    });
  });

  group('isAuthenticationFailure', () {
    test('reads a refused key off the shared provider exception', () {
      // Classification is by text, so the exception's `(HTTP n)` form is
      // load-bearing: a refused key must classify whichever provider sent it.
      for (final status in [401, 403]) {
        expect(
          AiErrorUtils.isAuthenticationFailure(
            InferenceHttpException(
              'nope',
              provider: 'oMLX',
              statusCode: status,
            ),
          ),
          isTrue,
          reason: '$status',
        );
      }
      expect(
        AiErrorUtils.isAuthenticationFailure(
          const InferenceHttpException(
            'gone',
            provider: 'Gemini',
            statusCode: 404,
          ),
        ),
        isFalse,
      );
    });

    // Gemini's streaming error text, which every agent wake sees.
    String gemini(int status, String body) =>
        'Exception: Gemini streaming error $status for model gemini-3-flash: '
        '$body. If rate-limited (429), wait and retry.';

    test('recognises every way a provider refuses a key', () {
      for (final error in [
        Exception(gemini(400, '{"message": "API key not valid."}')),
        Exception(gemini(400, '{"reason": "API_KEY_INVALID"}')),
        Exception(gemini(403, '{"status": "PERMISSION_DENIED"}')),
        Exception(gemini(401, '{"status": "UNAUTHENTICATED"}')),
        Exception('HTTP 401 Unauthorized'),
        Exception('status code: 403'),
        // Mistral reports the status in parentheses and drops the body.
        Exception('MistralInferenceException: Mistral API error (HTTP 401)'),
        Exception('MistralInferenceException: Mistral API error (HTTP 403)'),
        Exception('Incorrect API key provided: sk-…'),
      ]) {
        expect(
          AiErrorUtils.isAuthenticationFailure(error),
          isTrue,
          reason: '$error',
        );
      }
    });

    test('does not mistake other failures for a refused key', () {
      for (final error in [
        Exception(gemini(429, '{"status": "RESOURCE_EXHAUSTED"}')),
        Exception(gemini(500, '{"status": "INTERNAL"}')),
        Exception('SocketException: Failed host lookup'),
        Exception('request 4013 timed out'),
        Exception('MistralInferenceException: Mistral API error (HTTP 429)'),
        null,
      ]) {
        expect(
          AiErrorUtils.isAuthenticationFailure(error),
          isFalse,
          reason: '$error',
        );
      }
    });

    // Regression: the "(429)" hint in Gemini's error text made a refused key
    // read as a rate limit, telling the user to wait for something that
    // would never clear.
    test('categorizes a refused Gemini key as authentication, not a rate '
        'limit', () {
      for (final status in [400, 403]) {
        final result = AiErrorUtils.categorizeError(
          Exception(gemini(status, '{"status": "PERMISSION_DENIED"}')),
        );
        expect(result.type, InferenceErrorType.authentication);
      }
      expect(
        AiErrorUtils.categorizeError(
          Exception(gemini(429, '{"status": "RESOURCE_EXHAUSTED"}')),
        ).type,
        InferenceErrorType.rateLimit,
      );
    });
  });

  group('isOutOfCredit', () {
    // As openai_dart raises it: the provider's message lifted out of the
    // decoded error body, which travels along.
    ApiException openAiCompatible(int code, Map<String, dynamic> body) =>
        ApiException(
          message:
              ((body['error'] as Map?)?['message'] as String?) ??
              'Unsuccessful response',
          statusCode: code,
          body: body,
        );

    // One real failure shape per prepaid provider, as each repository
    // reports it (researched from the providers' error docs, 2026-11-11).
    final emptyAccounts = <String, Object>{
      'OpenAI 429 insufficient_quota': openAiCompatible(429, {
        'error': {
          'message':
              'You exceeded your current quota, please check your plan and '
              'billing details.',
          'type': 'insufficient_quota',
          'code': 'insufficient_quota',
        },
      }),
      'OpenAI credit_balance_exhausted': openAiCompatible(429, {
        'error': {'code': 'credit_balance_exhausted'},
      }),
      'OpenAI project spend limit': openAiCompatible(429, {
        'error': {'code': 'project_spend_limit_exceeded'},
      }),
      'Anthropic 400 credit balance': Exception(
        'Anthropic error 400: Your credit balance is too low to access the '
        'Anthropic API. Please go to Plans & Billing to upgrade or purchase '
        'credits.',
      ),
      'OpenRouter 402': openAiCompatible(402, {
        'error': {
          'code': 402,
          'message':
              'Insufficient credits. Add more using '
              'https://openrouter.ai/credits',
        },
      }),
      'OpenRouter budget 403': openAiCompatible(403, {
        'error': {'message': 'Budget limit exceeded for this key'},
      }),
      'Melious 429 billing_error': openAiCompatible(429, {
        'error': {
          'type': 'billing_error',
          'code': 'billing_insufficient_balance',
          'message': 'Insufficient balance for request',
        },
      }),
      'Mistral bare 402': Exception(
        'MistralInferenceException: Mistral API error (HTTP 402)',
      ),
      'Gemini 402 prepay': Exception(
        'Exception: Gemini streaming error 402 for model gemini-3-flash: '
        '{"message": "Your Prepay credit balance is depleted"}. If '
        'rate-limited (429), wait and retry.',
      ),
      'Gemini 429 prepayment': Exception(
        'Exception: Gemini streaming error 429 for model gemini-3-flash: '
        '{"message": "Your prepayment credits are depleted"}',
      ),
      'DashScope Arrearage': openAiCompatible(403, {
        'error': {
          'message':
              'Access denied, please make sure your account is in good '
              'standing.',
          'type': 'Arrearage',
          'code': 'Arrearage',
        },
      }),
      'ElevenLabs 402 typed': const InferenceHttpException(
        'Payment required',
        provider: 'ElevenLabs',
        statusCode: 402,
      ),
      'ElevenLabs 401 quota': Exception(
        'ElevenLabs error 401: {"detail": {"status": "quota_exceeded", '
        '"message": "This request exceeds your quota of 10000. You have 3 '
        'credits remaining, while 20 credits are required for this '
        'request."}}',
      ),
      'transcription 402 by status': TranscriptionException(
        'Transcription failed',
        provider: 'Mistral',
        statusCode: 402,
      ),
      'transcription body in the cause': TranscriptionException(
        'Transcription failed',
        provider: 'OpenAI',
        originalError: Exception('insufficient_quota'),
      ),
    };

    test("recognises every prepaid provider's empty account", () {
      for (final MapEntry(key: name, value: error) in emptyAccounts.entries) {
        expect(AiErrorUtils.isOutOfCredit(error), isTrue, reason: name);
        expect(AiErrorUtils.needsUserAction(error), isTrue, reason: name);
      }
    });

    test('does not mistake a passing limit or another failure for an empty '
        'account', () {
      for (final error in <Object?>[
        // Gemini words its ordinary free-tier rate limit like OpenAI's quota.
        Exception(
          'Gemini streaming error 429: {"status": "RESOURCE_EXHAUSTED", '
          '"message": "You exceeded your current quota, please check your '
          'plan and billing details.", "code": "quota_exceeded"}',
        ),
        // DashScope's insufficient_quota is a throughput throttle.
        openAiCompatible(429, {
          'error': {
            'code': 'insufficient_quota',
            'message':
                'Allocated quota exceeded, please increase your quota limit.',
          },
        }),
        // OpenRouter's in-flight budget 402 clears on its own.
        openAiCompatible(402, {
          'error': {
            'code': 402,
            'metadata': {'limit_source': 'openrouter_in_flight_budget'},
          },
        }),
        openAiCompatible(429, {
          'error': {'code': 'rate_limit_exceeded'},
        }),
        Exception('MistralInferenceException: Mistral API error (HTTP 429)'),
        Exception('request 4021 timed out'),
        const InferenceHttpException('gone', provider: 'oMLX', statusCode: 404),
        null,
      ]) {
        expect(AiErrorUtils.isOutOfCredit(error), isFalse, reason: '$error');
      }
    });

    // Regression: OpenAI's empty account arrives as a 429 and read as a rate
    // limit — "wait a moment" for something only a top-up fixes.
    test('categorizes an empty account as out of credit, with the '
        "provider's own words", () {
      final result = AiErrorUtils.categorizeError(
        emptyAccounts['OpenAI 429 insufficient_quota'],
      );
      expect(result.type, InferenceErrorType.outOfCredit);
      expect(
        result.message,
        'You exceeded your current quota, please check your plan and '
        'billing details.',
      );
      expect(
        AiErrorUtils.categorizeError(
          emptyAccounts['Anthropic 400 credit '
              'balance'],
        ).type,
        InferenceErrorType.outOfCredit,
      );
    });

    // The Melious transcription path wraps the provider's answer under a
    // generic message; the cause is what says why.
    test('reads a refused key or an empty account in a transcription '
        "wrapper's cause, and relays the provider's words from it", () {
      final refused = TranscriptionException(
        'Transcription failed',
        provider: 'Melious',
        originalError: const InferenceHttpException(
          'Unauthorized',
          provider: 'Melious',
          statusCode: 401,
        ),
      );
      expect(AiErrorUtils.isAuthenticationFailure(refused), isTrue);
      expect(AiErrorUtils.needsUserAction(refused), isTrue);

      final empty = TranscriptionException(
        'Transcription failed',
        provider: 'Melious',
        originalError: const InferenceHttpException(
          'Insufficient balance for request',
          provider: 'Melious',
          statusCode: 429,
        ),
      );
      expect(
        AiErrorUtils.providerMessage(empty),
        'Insufficient balance for request',
      );
      // A cause with no provider words leaves the wrapper's own message.
      expect(
        AiErrorUtils.providerMessage(
          TranscriptionException(
            'Insufficient credits',
            provider: 'Mistral',
            statusCode: 402,
            originalError: const SocketException('reset'),
          ),
        ),
        'Insufficient credits',
      );
    });

    test('needsUserAction covers a refused key, not a busy provider', () {
      expect(AiErrorUtils.needsUserAction(Exception('HTTP 401')), isTrue);
      expect(
        AiErrorUtils.needsUserAction(
          openAiCompatible(429, {
            'error': {'code': 'rate_limit_exceeded'},
          }),
        ),
        isFalse,
      );
    });
  });

  group('providerMessage', () {
    test("relays a provider's own words", () {
      expect(
        AiErrorUtils.providerMessage(
          const ApiException(
            message:
                'Insufficient credits. Add more using '
                'https://openrouter.ai/credits',
            statusCode: 402,
            body: {
              'error': {
                'code': 402,
                'message':
                    'Insufficient credits. Add more using '
                    'https://openrouter.ai/credits',
              },
            },
          ),
        ),
        'Insufficient credits. Add more using https://openrouter.ai/credits',
      );
    });

    test('reads the message ElevenLabs nests under detail', () {
      expect(
        AiErrorUtils.extractDetailedErrorMessage(
          _StringBodyError(
            '{"detail": {"status": "quota_exceeded", "message": "You have 3 '
            'credits remaining."}}',
          ),
        ),
        'You have 3 credits remaining.',
      );
    });

    test("relays a provider's words for every error it answered with", () {
      for (final (status, words) in [
        (401, 'Incorrect API key provided'),
        (429, 'Too many requests'),
        (400, 'Unknown model'),
        (503, 'The model is overloaded'),
      ]) {
        expect(
          AiErrorUtils.providerMessage(
            InferenceHttpException(
              words,
              provider: 'Mistral',
              statusCode: status,
            ),
          ),
          words,
          reason: '$status',
        );
      }
    });

    test('says nothing for a failure no provider answered', () {
      expect(AiErrorUtils.providerMessage(null), isNull);
      expect(
        AiErrorUtils.providerMessage(
          const SocketException('Failed host lookup'),
        ),
        isNull,
      );
      expect(
        AiErrorUtils.providerMessage(Exception('TimeoutException after 0:01')),
        isNull,
      );
      // The app's own errors can carry tool names; they are not relayed.
      expect(
        AiErrorUtils.providerMessage(StateError('unknown tool foo')),
        isNull,
      );
    });

    test('bounds a long provider message', () {
      final message = AiErrorUtils.providerMessage(
        Exception('Insufficient credits ${'x' * 400}'),
      )!;
      expect(message.length, AiErrorUtils.providerMessageMaxLength);
      expect(message, endsWith('…'));
      expect(message, startsWith('Insufficient credits xxx'));
    });
  });

  group('extractDetailedErrorMessage uncovered branches', () {
    test('reads the "detail" field from a JSON string body', () {
      final message = AiErrorUtils.extractDetailedErrorMessage(
        _StringBodyError('{"detail":"the underlying detail"}'),
      );
      expect(message, 'the underlying detail');
    });
  });
}

/// Error whose runtime type name contains "RequestException" so
/// [AiErrorUtils.categorizeError] routes it through the API-error handler.
class _RequestException implements Exception {
  new(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Error exposing a JSON-string `body`, exercising the string-decoding branch
/// of [AiErrorUtils.extractDetailedErrorMessage].
class _StringBodyError {
  new(this.body);

  final String body;

  @override
  String toString() => 'StringBodyError';
}

// Helper class that throws when properties are accessed
class _ThrowingError {
  dynamic get body => throw Exception('Cannot access body');
  dynamic get message => throw Exception('Cannot access message');

  @override
  String toString() => 'ThrowingError';
}
