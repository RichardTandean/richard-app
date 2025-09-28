import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/paginated_response_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/user_repository.dart';

// States
abstract class UsersState {}

class UsersInitial extends UsersState {}

class UsersLoading extends UsersState {}

class UsersLoaded extends UsersState {
  final List<UserModel> users;
  final PaginationMeta meta;
  final bool isRefreshing;

  UsersLoaded({
    required this.users,
    required this.meta,
    this.isRefreshing = false,
  });

  UsersLoaded copyWith({
    List<UserModel>? users,
    PaginationMeta? meta,
    bool? isRefreshing,
  }) {
    return UsersLoaded(
      users: users ?? this.users,
      meta: meta ?? this.meta,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }
}

class UsersError extends UsersState {
  final String message;

  UsersError(this.message);
}

// Cubit
class UsersCubit extends Cubit<UsersState> {
  final UserRepository _userRepository;

  UsersCubit({UserRepository? userRepository})
      : _userRepository = userRepository ?? UserRepository(),
        super(UsersInitial());

  // Cache for all fetched data
  Map<String, List<UserModel>> _pageCache = {};
  Map<String, PaginationMeta> _metaCache = {};
  
  int _currentPage = 1;
  String? _currentSearch;
  String _currentRole = 'all';
  String _currentSortBy = 'createdAt';
  String _currentSortOrder = 'desc';
  bool _hasMoreData = true;
  int _totalUsers = 0;

  // Get cache key for current filters
  String _getCacheKey() {
    return '${_currentSearch ?? ''}_${_currentRole}_${_currentSortBy}_${_currentSortOrder}';
  }

  // Load initial users (first 8)
  Future<void> loadInitialUsers({
    String? search,
    String? role,
    String? sortBy,
    String? sortOrder,
  }) async {
    emit(UsersLoading());
    
    try {
      _currentSearch = search;
      _currentRole = role ?? 'all';
      _currentSortBy = sortBy ?? 'createdAt';
      _currentSortOrder = sortOrder ?? 'desc';
      _currentPage = 1;
      _hasMoreData = true;

      // Clear cache when filters change
      _pageCache.clear();
      _metaCache.clear();

      // Fetch first page (8 users)
      final response = await _userRepository.getUsers(
        page: _currentPage,
        limit: 8,
        search: search,
        role: _currentRole,
        sortBy: _currentSortBy,
        sortOrder: _currentSortOrder,
      );

      _totalUsers = response.meta.total;
      _hasMoreData = response.meta.hasNext;
      
      // Cache the first page
      final cacheKey = _getCacheKey();
      _pageCache[cacheKey] = List.from(response.data);
      _metaCache[cacheKey] = response.meta;

      emit(UsersLoaded(
        users: response.data,
        meta: PaginationMeta(
          page: 1,
          limit: 8,
          total: response.meta.total,
          totalPages: response.meta.totalPages,
          hasNext: _hasMoreData,
          hasPrev: false,
        ),
      ));
    } catch (e) {
      emit(UsersError(e.toString()));
    }
  }

  // Load next page (fetch 8 more users)
  Future<void> loadNextPage() async {
    if (!_hasMoreData || state is UsersLoading) return;

    final currentState = state;
    if (currentState is UsersLoaded) {
      emit(currentState.copyWith(isRefreshing: true));
    }

    try {
      _currentPage++;
      
      final response = await _userRepository.getUsers(
        page: _currentPage,
        limit: 8,
        search: _currentSearch,
        role: _currentRole,
        sortBy: _currentSortBy,
        sortOrder: _currentSortOrder,
      );

      _hasMoreData = response.meta.hasNext;
      
      // Add to cache
      final cacheKey = _getCacheKey();
      if (_pageCache[cacheKey] == null) {
        _pageCache[cacheKey] = [];
      }
      _pageCache[cacheKey]!.addAll(response.data);

      emit(UsersLoaded(
        users: response.data,
        meta: PaginationMeta(
          page: _currentPage,
          limit: 8,
          total: response.meta.total,
          totalPages: response.meta.totalPages,
          hasNext: _hasMoreData,
          hasPrev: true,
        ),
        isRefreshing: false,
      ));
    } catch (e) {
      _currentPage--; // Revert page increment on error
      final newState = state;
      if (newState is UsersLoaded) {
        emit(newState.copyWith(isRefreshing: false));
      }
      emit(UsersError(e.toString()));
    }
  }

  // Navigate to previous page (use cached data)
  void goToPreviousPage() {
    final currentState = state;
    if (currentState is UsersLoaded) {
      final currentPage = currentState.meta.page;
      if (currentPage > 1) {
        final newPage = currentPage - 1;
        final cacheKey = _getCacheKey();
        
        // Get cached data for this page
        final cachedData = _pageCache[cacheKey] ?? [];
        final startIndex = (newPage - 1) * 8;
        final endIndex = (newPage * 8).clamp(0, cachedData.length);
        
        if (startIndex < cachedData.length) {
          final displayedUsers = cachedData.sublist(
            startIndex,
            endIndex,
          );

          emit(currentState.copyWith(
            users: displayedUsers,
            meta: PaginationMeta(
              page: newPage,
              limit: 8,
              total: _totalUsers,
              totalPages: (cachedData.length / 8).ceil(),
              hasNext: true,
              hasPrev: newPage > 1,
            ),
          ));
        }
      }
    }
  }

  // Navigate to next page (use cached data or fetch if needed)
  void goToNextPage() {
    final currentState = state;
    if (currentState is UsersLoaded) {
      final currentPage = currentState.meta.page;
      final nextPage = currentPage + 1;
      final cacheKey = _getCacheKey();
      
      // Check if we have cached data for the next page
      final cachedData = _pageCache[cacheKey] ?? [];
      final startIndex = (nextPage - 1) * 8;
      final endIndex = (nextPage * 8).clamp(0, cachedData.length);

      // If we have enough cached data, use it
      if (endIndex <= cachedData.length && startIndex < cachedData.length) {
        final displayedUsers = cachedData.sublist(startIndex, endIndex);

        emit(currentState.copyWith(
          users: displayedUsers,
          meta: PaginationMeta(
            page: nextPage,
            limit: 8,
            total: _totalUsers,
            totalPages: (cachedData.length / 8).ceil(),
            hasNext: endIndex < cachedData.length || _hasMoreData,
            hasPrev: true,
          ),
        ));
      } else if (_hasMoreData) {
        // Need to fetch more data
        loadNextPage();
      }
    }
  }

  // Search users (clears cache and fetches fresh data)
  Future<void> searchUsers(String query) async {
    if (query.trim().isEmpty) {
      await loadInitialUsers(
        role: _currentRole,
        sortBy: _currentSortBy,
        sortOrder: _currentSortOrder,
      );
    } else {
      await loadInitialUsers(
        search: query.trim(),
        role: _currentRole,
        sortBy: _currentSortBy,
        sortOrder: _currentSortOrder,
      );
    }
  }

  // Filter by role (clears cache and fetches fresh data)
  Future<void> filterByRole(String role) async {
    await loadInitialUsers(
      search: _currentSearch,
      role: role,
      sortBy: _currentSortBy,
      sortOrder: _currentSortOrder,
    );
  }

  // Sort users (clears cache and fetches fresh data)
  Future<void> sortUsers(String sortBy, String sortOrder) async {
    await loadInitialUsers(
      search: _currentSearch,
      role: _currentRole,
      sortBy: sortBy,
      sortOrder: sortOrder,
    );
  }

  // Refresh users list (clears cache and fetches fresh data)
  Future<void> refreshUsers() async {
    await loadInitialUsers(
      search: _currentSearch,
      role: _currentRole,
      sortBy: _currentSortBy,
      sortOrder: _currentSortOrder,
    );
  }

  // Get current page info
  int get currentPage => state is UsersLoaded ? (state as UsersLoaded).meta.page : 1;
  
  bool get canGoToPrevious => state is UsersLoaded ? (state as UsersLoaded).meta.hasPrev : false;
  
  bool get canGoToNext => state is UsersLoaded ? (state as UsersLoaded).meta.hasNext : false;
}