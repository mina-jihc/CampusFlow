import '../constants/app_constants.dart';

bool isInstitutionalEmail(String email) {
  return email.trim().toLowerCase().endsWith(AppConstants.allowedEmailDomain);
}

String? validateInstitutionalEmail(String value) {
  final normalized = value.trim().toLowerCase();
  if (normalized.isEmpty) {
    return 'Enter your institutional email.';
  }
  if (!normalized.endsWith(AppConstants.allowedEmailDomain)) {
    return 'Only ${AppConstants.allowedEmailDomain} emails are allowed.';
  }
  return null;
}

String friendlyErrorMessage(Object error) {
  final text = error.toString();
  if (text.contains('invalid-credential')) {
    return 'Your email or password is incorrect.';
  }
  if (text.contains('email-already-in-use')) {
    return 'An account already exists for this email.';
  }
  if (text.contains('weak-password')) {
    return 'Choose a stronger password with at least 6 characters.';
  }
  if (text.contains('network-request-failed')) {
    return 'Network connection failed. Please try again.';
  }
  if (text.contains('popup_closed') || text.contains('cancelled')) {
    return 'Sign-in was cancelled.';
  }
  return text.replaceFirst('Exception: ', '');
}
