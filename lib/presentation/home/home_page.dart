import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import '../../app/routes/app_routes.dart';
import '../auth/auth_cubit.dart';
import '../../data/models/role_enum.dart';
import '../common/widgets/safe_avatar.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state is AuthAuthenticated) {
          final user = state.user;
          final isAdmin = user.role == Role.admin;
          
          return Scaffold(
            appBar: AppBar(
              title: const Text('Home'),
              centerTitle: true,
            ),
                   body: Column(
                     children: [
                       Expanded(
                         child: Padding(
                           padding: const EdgeInsets.all(16.0),
                           child: Column(
                             crossAxisAlignment: CrossAxisAlignment.start,
                             children: [
                               // Welcome Card
                               Card(
                                 child: Padding(
                                   padding: const EdgeInsets.all(16.0),
                                   child: Column(
                                     crossAxisAlignment: CrossAxisAlignment.start,
                                     children: [
                                       Row(
                                         children: [
                                           SafeAvatar(
                                             avatarBase64: user.avatar,
                                             radius: 30,
                                             fallbackText: user.name,
                                             backgroundColor: Theme.of(context).primaryColor,
                                             textColor: Colors.white,
                                           ),
                                           const SizedBox(width: 16),
                                           Expanded(
                                             child: Column(
                                               crossAxisAlignment: CrossAxisAlignment.start,
                                               children: [
                                                 Text(
                                                   'Welcome, ${user.name}!',
                                                   style: Theme.of(context).textTheme.headlineSmall,
                                                 ),
                                                 const SizedBox(height: 4),
                                                 Text(
                                                   user.email,
                                                   style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                     color: Colors.grey[600],
                                                   ),
                                                 ),
                                                 const SizedBox(height: 4),
                                                 Chip(
                                                   label: Text(
                                                     user.role.value.toUpperCase(),
                                                     style: const TextStyle(
                                                       color: Colors.white,
                                                       fontSize: 12,
                                                       fontWeight: FontWeight.bold,
                                                     ),
                                                   ),
                                                   backgroundColor: isAdmin ? Colors.red : Colors.blue,
                                                 ),
                                               ],
                                             ),
                                           ),
                                         ],
                                       ),
                                     ],
                                   ),
                                 ),
                               ),
                               const SizedBox(height: 24),

                               // Quick Actions
                               Text(
                                 'Quick Actions',
                                 style: Theme.of(context).textTheme.headlineSmall,
                               ),
                               const SizedBox(height: 16),
                               
                               GridView.count(
                                 shrinkWrap: true,
                                 physics: const NeverScrollableScrollPhysics(),
                                 crossAxisCount: 2,
                                 crossAxisSpacing: 16,
                                 mainAxisSpacing: 16,
                                 childAspectRatio: 1.5,
                                 children: [
                                   _buildActionCard(
                                     context,
                                     icon: Icons.edit,
                                     title: 'Edit Profile',
                                     color: Colors.blue,
                                     onTap: () => Get.toNamed(AppRoutes.editProfile),
                                   ),
                                   
                                   if (isAdmin)
                                     _buildActionCard(
                                       context,
                                       icon: Icons.people,
                                       title: 'Manage Users',
                                       color: Colors.green,
                                       onTap: () => Get.toNamed(AppRoutes.users),
                                     ),
                                   
                                   if (!isAdmin)
                                     _buildActionCard(
                                       context,
                                       icon: Icons.info,
                                       title: 'My Info',
                                       color: Colors.orange,
                                       onTap: () {
                                         // Show user info dialog
                                         _showUserInfo(context, user);
                                       },
                                     ),
                                 ],
                               ),
                             ],
                           ),
                         ),
                       ),
                       
                       // Logout Button at Bottom
                       Container(
                         width: double.infinity,
                         padding: const EdgeInsets.all(16.0),
                         decoration: BoxDecoration(
                           color: Colors.white,
                           border: Border(
                             top: BorderSide(
                               color: Colors.grey[300]!,
                               width: 1,
                             ),
                           ),
                         ),
                         child: ElevatedButton(
                           onPressed: () async {
                             await context.read<AuthCubit>().logout();
                             Get.offAllNamed(AppRoutes.login);
                           },
                           style: ElevatedButton.styleFrom(
                             backgroundColor: Colors.red,
                             foregroundColor: Colors.white,
                             padding: const EdgeInsets.symmetric(vertical: 16),
                             shape: RoundedRectangleBorder(
                               borderRadius: BorderRadius.circular(8),
                             ),
                           ),
                           child: const Row(
                             mainAxisAlignment: MainAxisAlignment.center,
                             children: [
                               Icon(Icons.logout, size: 20),
                               SizedBox(width: 8),
                               Text(
                                 'Logout',
                                 style: TextStyle(
                                   fontSize: 16,
                                   fontWeight: FontWeight.bold,
                                 ),
                               ),
                             ],
                           ),
                         ),
                       ),
                     ],
                   ),
          );
        }
        
        // Fallback - should not reach here due to auth guard
        return const Scaffold(
          body: Center(
            child: Text('Loading...'),
          ),
        );
      },
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 32,
                color: color,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showUserInfo(BuildContext context, user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('User Information'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Name', user.name),
            _buildInfoRow('Email', user.email),
            _buildInfoRow('Role', user.role.value.toUpperCase()),
            _buildInfoRow('Created', user.createdAt.toString().split(' ')[0]),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}