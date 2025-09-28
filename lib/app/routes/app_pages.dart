import 'package:get/get.dart';
import '../routes/app_routes.dart';
import '../../presentation/splash/splash_page.dart';
import '../../presentation/auth/login/login_page.dart';
import '../../presentation/auth/register/register_page.dart';
import '../../presentation/auth/forgot/forgot_page.dart';
import '../../presentation/home/home_page.dart';
import '../../presentation/profile/edit_profile_page.dart';
import '../../presentation/users/list/users_page.dart';
import '../../presentation/users/detail/user_detail_page.dart';
import '../../presentation/users/add/add_user_page.dart';
import '../../presentation/guards/auth_guard.dart';

class AppPages {
  static final List<GetPage> routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashPage(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterPage(),
    ),
    GetPage(
      name: AppRoutes.forgot,
      page: () => const ForgotPage(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomePage(),
      middlewares: [AuthGuard()],
    ),
    GetPage(
      name: AppRoutes.editProfile,
      page: () => const EditProfilePage(),
      middlewares: [AuthGuard()],
    ),
    GetPage(
      name: AppRoutes.users,
      page: () => const UsersPage(),
      middlewares: [AuthGuard(), AdminGuard()],
    ),
    GetPage(
      name: AppRoutes.userDetail,
      page: () => const UserDetailPage(),
      middlewares: [AuthGuard(), AdminGuard()],
    ),
    GetPage(
      name: AppRoutes.addUser,
      page: () => const AddUserPage(),
      middlewares: [AuthGuard(), AdminGuard()],
    ),
  ];
}
