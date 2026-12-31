// import 'dart:convert';
// import 'package:dio/dio.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'package:pretty_dio_logger/pretty_dio_logger.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// Dio createDio() {
//   Dio dio = Dio();

//   // Pretty Dio Logger
//   dio.interceptors.add(
//     PrettyDioLogger(
//       request: true,
//       requestHeader: true,
//       requestBody: true,
//       responseHeader: true,
//       responseBody: true,
//     ),
//   );

//   // Custom Interceptor
//   dio.interceptors.add(
//     InterceptorsWrapper(
//       onRequest: (options, handler) async {
//         try {
//           String? token;
//           if (Hive.isBoxOpen('userdata')) {
//             token = Hive.box('userdata').get('token')?.toString();
//           }
//           if (token == null || token.trim().isEmpty) {
//             try {
//               final prefs = await SharedPreferences.getInstance();
//               token = prefs.getString('asl.token');
//             } catch (_) {}
//           }
//           if (token != null && token.toString().trim().isNotEmpty) {
//             options.headers['Authorization'] = 'Bearer ${token.toString().trim()}';
//           }
//         } catch (_) {}
//         return handler.next(options);
//       },
//       onResponse: (response, handler) {
//         return handler.next(response);
//       },
//       onError: (DioException error, handler) {
//         // Extract API error message using getDioErrorMessage
//         final message = getDioErrorMessage(error);

//         // Forward error with the clean server message
//         return handler.next(error.copyWith(message: message, error: message));
//       },
//     ),
//   );

//   return dio;
// }

// // Common API Error Message
// String getDioErrorMessage(DioException error) {
//   dynamic data = error.response?.data;

//   // If response body is a JSON string, decode it
//   if (data is String) {
//     try {
//       data = jsonDecode(data);
//     } catch (_) {}
//   }

//   if (data is Map) {
//     final message = data['message'] ?? data['error'] ?? data['msg'];

//     if (message != null && message.toString().isNotEmpty) {
//       return message.toString();
//     }
//   }

//   switch (error.type) {
//     case DioExceptionType.connectionTimeout:
//     case DioExceptionType.sendTimeout:
//     case DioExceptionType.receiveTimeout:
//       return 'Connection timed out. Please try again.';

//     case DioExceptionType.connectionError:
//       return 'No internet connection.';

//     case DioExceptionType.cancel:
//       return 'Request cancelled.';

//     default:
//       if (error.message != null && error.message!.isNotEmpty) {
//         return error.message!;
//       }
//       return 'Something went wrong. Please try again.';
//   }
// }

import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

Dio createDio() {
  // Without these a call on a dead connection waits for ever and its loader never goes. The server can take up to a
  // minute to wake up, so the times are long.
  Dio dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
    ),
  );

  // Pretty Dio Logger. Only while developing: the log has the login token and customer details, and printing it slows every call.
  if (kDebugMode) {
    dio.interceptors.add(
      PrettyDioLogger(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
      ),
    );
  }

  // Custom Interceptor
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        try {
          String? token;
          if (Hive.isBoxOpen('userdata')) {
            token = Hive.box('userdata').get('token')?.toString();
          }
          if (token == null || token.trim().isEmpty) {
            try {
              final prefs = await SharedPreferences.getInstance();
              token = prefs.getString('asl.token');
            } catch (_) {}
          }
          if (token != null && token.toString().trim().isNotEmpty) {
            options.headers['Authorization'] = 'Bearer ${token.toString().trim()}';
          }
        } catch (_) {}
        return handler.next(options);
      },
      onResponse: (response, handler) {
        return handler.next(response);
      },
      onError: (DioException error, handler) {
        // Extract API error message using getDioErrorMessage
        final message = getDioErrorMessage(error);

        // Forward error with the clean server message
        return handler.next(error.copyWith(message: message, error: message));
      },
    ),
  );

  return dio;
}

// Common API Error Message
String getDioErrorMessage(DioException error) {
  dynamic data = error.response?.data;

  // If response body is a JSON string, decode it
  if (data is String) {
    try {
      data = jsonDecode(data);
    } catch (_) {}
  }

  if (data is Map) {
    final message = data['message'] ?? data['error'] ?? data['msg'];

    if (message != null && message.toString().isNotEmpty) {
      return message.toString();
    }
  }

  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return 'Connection timed out. Please try again.';

    case DioExceptionType.connectionError:
      return 'No internet connection.';

    case DioExceptionType.cancel:
      return 'Request cancelled.';

    default:
      if (error.message != null && error.message!.isNotEmpty) {
        return error.message!;
      }
      return 'Something went wrong. Please try again.';
  }
}
