// Evaluation-only refactoring examples.
//
// This file is intentionally not imported or linked anywhere in the Flutter
// project. It exists only to show possible refactoring for 2-3 modules without
// changing app behavior.

import 'dart:convert';

/// Refactoring example for lib/core/services/local_auth_service.dart
///
/// Goal:
/// - Keep storage keys and default admin data in one place.
/// - Avoid repeating user JSON to entity/map conversion logic.
/// - Make auth/register/get-all-users easier to read and test.
class LocalAuthRefactoringExample {
  static const usersKey = 'local_users';
  static const currentUserKey = 'current_user';

  static const defaultAdmin = {
    'id': 'local_admin_1',
    'name': 'Admin User',
    'email': 'admin@taskmanager.local',
    'role': 'admin',
    'password': 'admin123',
  };

  List<Map<String, dynamic>> decodeUsers(String? usersJson) {
    if (usersJson == null || usersJson.isEmpty) {
      return [];
    }

    final decoded = jsonDecode(usersJson) as List;
    return decoded.cast<Map<String, dynamic>>();
  }

  Map<String, dynamic> createLocalUser({
    required String name,
    required String email,
    required String password,
    required String role,
  }) {
    return {
      'id': 'local_${DateTime.now().millisecondsSinceEpoch}',
      'name': name,
      'email': email,
      'role': role,
      'password': password,
    };
  }

  Map<String, dynamic>? findUserByEmail(
    List<Map<String, dynamic>> users,
    String email,
  ) {
    for (final user in users) {
      if (user['email'] == email) {
        return user;
      }
    }
    return null;
  }
}

/// Refactoring example for lib/core/services/email_service.dart
///
/// Goal:
/// - Move request body creation into one helper.
/// - Keep template parameter builders small and consistent.
/// - Avoid repeating API payload keys in every send method.
class EmailRefactoringExample {
  static const serviceId = 'service_id_here';
  static const publicKey = 'public_key_here';
  static const privateKey = 'private_key_here';

  Map<String, dynamic> buildTemplateBody({
    required String templateId,
    required Map<String, dynamic> params,
  }) {
    return {
      'service_id': serviceId,
      'template_id': templateId,
      'user_id': publicKey,
      'accessToken': privateKey,
      'template_params': params,
    };
  }

  Map<String, dynamic> newUserCredentialsParams({
    required String userEmail,
    required String userName,
    required String password,
    required String role,
  }) {
    return {
      'to_email': userEmail,
      'user_name': userName,
      'user_email': userEmail,
      'password': password,
      'role': role,
    };
  }

  Map<String, dynamic> taskAssignedParams({
    required String userEmail,
    required String userName,
    required String taskTitle,
    required String taskDescription,
    required String assignedByName,
  }) {
    return {
      'to_email': userEmail,
      'user_name': userName,
      'task_title': taskTitle,
      'task_description': taskDescription,
      'assigned_by_name': assignedByName,
    };
  }
}

/// Refactoring example for lib/core/services/permission_service.dart
///
/// Goal:
/// - Store permission dialog rows as data instead of repeated widget blocks.
/// - Make it easier to add, remove, or reorder permission messages.
/// - Keep dialog content construction simple.
class PermissionRefactoringExample {
  static const notificationItems = [
    PermissionMessage(
      iconName: 'assignment_ind',
      text: 'New tasks assigned to you',
    ),
    PermissionMessage(
      iconName: 'check_circle_outline',
      text: 'Task completion confirmations',
    ),
    PermissionMessage(
      iconName: 'photo_library',
      text: 'Photos & Camera for profile picture',
    ),
  ];

  List<String> buildDialogMessages() {
    return notificationItems.map((item) => item.text).toList();
  }
}

class PermissionMessage {
  final String iconName;
  final String text;

  const PermissionMessage({
    required this.iconName,
    required this.text,
  });
}
