import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/routes/app_routes.dart';
import '../auth/auth_cubit.dart';
import '../../data/models/user_model.dart';

class AuthGuard extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    // Get the auth cubit from the global context
    final authCubit = Get.find<AuthCubit>();
    final authState = authCubit.state;

    // If user is not authenticated, redirect to login
    if (authState is! AuthAuthenticated) {
      return const RouteSettings(name: AppRoutes.login);
    }

    // User is authenticated, allow access
    return null;
  }
}

class AdminGuard extends GetMiddleware {
  @override
  int? get priority => 2;

  @override
  RouteSettings? redirect(String? route) {
    // Get the auth cubit from the global context
    final authCubit = Get.find<AuthCubit>();
    final authState = authCubit.state;

    // If user is not authenticated, redirect to login
    if (authState is! AuthAuthenticated) {
      return const RouteSettings(name: AppRoutes.login);
    }

    // If user is not admin, redirect to home
    if (!authCubit.isAdmin()) {
      return const RouteSettings(name: AppRoutes.home);
    }

    // User is admin, allow access
    return null;
  }
}

// Helper function to check authentication status
bool isAuthenticated() {
  try {
    final authCubit = Get.find<AuthCubit>();
    return authCubit.state is AuthAuthenticated;
  } catch (e) {
    return false;
  }
}

// Helper function to check admin status
bool isAdmin() {
  try {
    final authCubit = Get.find<AuthCubit>();
    return authCubit.isAdmin();
  } catch (e) {
    return false;
  }
}

// Helper function to get current user
UserModel? getCurrentUser() {
  try {
    final authCubit = Get.find<AuthCubit>();
    return authCubit.getCurrentUser();
  } catch (e) {
    return null;
  }
}
