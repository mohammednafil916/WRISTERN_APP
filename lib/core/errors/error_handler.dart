import 'package:wristern_app/core/errors/app_exception.dart';

class ErrorHandler {
  static String getMessage(Object error) {
    if (error is AppException) {
      return error.message;
    }

    return 'Something went wrong. Please try again.';
  }
}
