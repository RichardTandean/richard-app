import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'app/routes/app_pages.dart';
import 'app/theme/theme.dart';
import 'data/providers/api_client.dart';
import 'data/services/deep_link_service.dart';
import 'presentation/auth/auth_cubit.dart';
import 'presentation/users/add/add_user_cubit.dart';
import 'data/repositories/user_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  await dotenv.load(fileName: ".env");
  
  // Initialize HydratedBloc storage
  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: await getApplicationDocumentsDirectory(),
  );
  
  // Initialize API client
  ApiClient().initialize();
  
  // Initialize deep link service
  await DeepLinkService().initialize();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Create AuthCubit instance
    final authCubit = AuthCubit()..initialize();
    
    // Register AuthCubit with GetX for guards to access
    Get.put<AuthCubit>(authCubit, permanent: true);
    
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (context) => authCubit,
        ),
        BlocProvider<AddUserCubit>(
          create: (context) => AddUserCubit(UserRepository()),
        ),
      ],
      child: GetMaterialApp(
        title: 'Richard App',
        theme: AppTheme.lightTheme,
        getPages: AppPages.routes,
        initialRoute: '/splash',
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
