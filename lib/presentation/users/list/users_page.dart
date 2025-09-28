import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/role_enum.dart';
import 'users_cubit.dart';
import '../../common/widgets/modals/modal_service.dart';
import '../../common/widgets/safe_avatar.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final TextEditingController _searchController = TextEditingController();
  late UsersCubit _usersCubit;
  String _selectedRole = 'all';
  String _selectedSortBy = 'createdAt';
  String _selectedSortOrder = 'desc';

  @override
  void initState() {
    super.initState();
    _usersCubit = UsersCubit();
    _usersCubit.loadInitialUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _usersCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => _usersCubit,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Manage Users'),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.person_add),
              onPressed: () => Get.toNamed(AppRoutes.addUser),
              tooltip: 'Add New User',
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => _usersCubit.refreshUsers(),
            ),
          ],
        ),
        body: Column(
          children: [
            _buildSearchBar(),
            _buildFiltersAndSort(),
            _buildUsersList(),
            _buildPaginationControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search users by name or email...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _usersCubit.searchUsers('');
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onChanged: (value) {
          // Debounce search
          Future.delayed(const Duration(milliseconds: 500), () {
            if (_searchController.text == value) {
              _usersCubit.searchUsers(value);
            }
          });
        },
      ),
    );
  }

  Widget _buildFiltersAndSort() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Role Filter
          Expanded(
            child: DropdownButtonFormField<String>(
              value: _selectedRole,
              decoration: const InputDecoration(
                labelText: 'Role',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: const [
                DropdownMenuItem(value: 'all', child: Text('All Roles')),
                DropdownMenuItem(value: 'admin', child: Text('Admin')),
                DropdownMenuItem(value: 'user', child: Text('User')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedRole = value!;
                });
                _usersCubit.filterByRole(value!);
              },
            ),
          ),
          const SizedBox(width: 12),
          
          // Sort Order
          Expanded(
            child: DropdownButtonFormField<String>(
              value: _selectedSortOrder,
              decoration: const InputDecoration(
                labelText: 'Sort',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: const [
                DropdownMenuItem(value: 'desc', child: Text('Newest First')),
                DropdownMenuItem(value: 'asc', child: Text('Oldest First')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedSortOrder = value!;
                });
                _usersCubit.sortUsers(_selectedSortBy, value!);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsersList() {
    return Expanded(
      child: BlocConsumer<UsersCubit, UsersState>(
        listener: (context, state) {
          if (state is UsersError) {
            ModalService.showError(
              title: 'Error',
              message: state.message,
            );
          }
        },
        builder: (context, state) {
          if (state is UsersLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is UsersLoaded) {
            if (state.users.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.people_outline,
                      size: 64,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'No users found',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: state.users.length,
              itemBuilder: (context, index) {
                final user = state.users[index];
                return _buildUserCard(user);
              },
            );
          }

          return const Center(
            child: Text('Something went wrong'),
          );
        },
      ),
    );
  }

  Widget _buildUserCard(UserModel user) {
    final isAdmin = user.role == Role.admin;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: SafeAvatar(
          avatarBase64: user.avatar,
          radius: 25,
          fallbackText: user.name,
          backgroundColor: isAdmin ? Colors.red : Colors.blue,
          textColor: Colors.white,
        ),
        title: Text(
          user.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email),
            const SizedBox(height: 4),
            Row(
              children: [
                Chip(
                  label: Text(
                    user.role.value.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  backgroundColor: isAdmin ? Colors.red : Colors.blue,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                const SizedBox(width: 8),
                Text(
                  'Joined: ${_formatDate(user.createdAt)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleUserAction(value, user),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'view',
              child: Row(
                children: [
                  Icon(Icons.visibility, size: 20),
                  SizedBox(width: 8),
                  Text('View Details'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 20),
                  SizedBox(width: 8),
                  Text('Edit'),
                ],
              ),
            ),
          ],
        ),
        onTap: () => _viewUserDetails(user),
      ),
    );
  }

  Widget _buildPaginationControls() {
    return BlocBuilder<UsersCubit, UsersState>(
      builder: (context, state) {
        if (state is! UsersLoaded) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            border: Border(
              top: BorderSide(color: Colors.grey[300]!),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Previous button
              ElevatedButton.icon(
                onPressed: state.meta.hasPrev
                    ? () => _usersCubit.goToPreviousPage()
                    : null,
                icon: const Icon(Icons.chevron_left),
                label: const Text('Previous'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),

              // Page info
              Text(
                'Page ${state.meta.page} of ${state.meta.totalPages}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

              // Next button
              ElevatedButton.icon(
                onPressed: state.meta.hasNext
                    ? () => _usersCubit.goToNextPage()
                    : null,
                icon: const Icon(Icons.chevron_right),
                label: const Text('Next'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _handleUserAction(String action, UserModel user) {
    switch (action) {
      case 'view':
        _viewUserDetails(user);
        break;
      case 'edit':
        // TODO: Implement edit user
        ModalService.showInfo(
          title: 'Coming Soon',
          message: 'Edit user functionality will be available soon.',
        );
        break;
    }
  }

  void _viewUserDetails(UserModel user) {
    Get.toNamed(AppRoutes.userDetail, arguments: user);
  }
}
