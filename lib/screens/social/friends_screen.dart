import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../services/network_service.dart';
import '../../core/constants/api_constants.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final NetworkService _networkService = NetworkService.instance;
  
  List<Map<String, dynamic>> _friends = [];
  List<Map<String, dynamic>> _onlineFriends = [];
  List<Map<String, dynamic>> _requests = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadFriends();
  }
  
  Future<void> _loadFriends() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    
    try {
      // ✅ Load friends and requests separately
      final friendsResponse = await _networkService.get(ApiConstants.friends);
      final requestsResponse = await _networkService.get(ApiConstants.friendRequests);
      
      // ✅ DEBUG: Print backend responses
      print('📥 Friends response: ${friendsResponse.data}');
      print('📥 Friends response type: ${friendsResponse.data.runtimeType}');
      print('📥 Requests response: ${requestsResponse.data}');
      
      if (!mounted) return;
      
      setState(() {
        // ✅ Parse friends list - Support BOTH formats
        if (friendsResponse.data is List) {
          // Format 1: Direct array
          _friends = List<Map<String, dynamic>>.from(friendsResponse.data);
          print('✅ Loaded ${_friends.length} friends (direct array)');
        } else if (friendsResponse.data is Map && friendsResponse.data.containsKey('friends')) {
          // Format 2: Object with 'friends' key
          final friendsList = friendsResponse.data['friends'];
          if (friendsList is List) {
            _friends = List<Map<String, dynamic>>.from(friendsList);
            print('✅ Loaded ${_friends.length} friends (from object.friends)');
          } else {
            _friends = [];
            print('⚠️ friends key is not a List!');
          }
        } else {
          _friends = [];
          print('⚠️ Unexpected response format: ${friendsResponse.data.runtimeType}');
        }
        
        // Filter online friends
        _onlineFriends = _friends.where((f) => f['isOnline'] == true).toList();
        print('✅ ${_onlineFriends.length} friends online');
        
        // ✅ Parse requests list - Support BOTH formats
        if (requestsResponse.data is List) {
          // Format 1: Direct array
          _requests = List<Map<String, dynamic>>.from(requestsResponse.data);
          print('✅ Loaded ${_requests.length} friend requests (direct array)');
        } else if (requestsResponse.data is Map && requestsResponse.data.containsKey('requests')) {
          // Format 2: Object with 'requests' key
          final requestsList = requestsResponse.data['requests'];
          if (requestsList is List) {
            _requests = List<Map<String, dynamic>>.from(requestsList);
            print('✅ Loaded ${_requests.length} friend requests (from object.requests)');
          } else {
            _requests = [];
            print('⚠️ requests key is not a List!');
          }
        } else {
          _requests = [];
          print('⚠️ Unexpected requests format: ${requestsResponse.data.runtimeType}');
        }
      });
    } catch (e) {
      print('❌ Failed to load friends: $e');
      
      if (!mounted) return;
      
      setState(() {
        _friends = [];
        _onlineFriends = [];
        _requests = [];
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Friends'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryColor,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: 'Friends'),
            Tab(text: 'Online'),
            Tab(text: 'Requests'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search friends...',
                prefixIcon: const Icon(Icons.search, color: Colors.white54),
                filled: true,
                fillColor: AppTheme.surfaceColor.withOpacity(0.3),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              style: const TextStyle(color: Colors.white),
            ),
          ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.2, end: 0),

          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildFriendsList(),
                _buildOnlineList(),
                _buildRequestsList(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddFriendDialog();
        },
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.person_add),
      ).animate().scale(delay: 300.ms),
    );
  }

  Widget _buildFriendsList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_friends.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 80, color: Colors.white24),
            const SizedBox(height: 16),
            Text(
              'No friends yet',
              style: TextStyle(color: Colors.white54, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              'Add friends to start playing together!',
              style: TextStyle(color: Colors.white38, fontSize: 14),
            ),
          ],
        ),
      );
    }
    
    return RefreshIndicator(
      onRefresh: _loadFriends,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _friends.length,
        itemBuilder: (context, index) {
          final friend = _friends[index];
          // Parse id safely (backend might send as int or string)
          final friendId = friend['id'] is int 
              ? friend['id'] as int
              : int.tryParse(friend['id']?.toString() ?? '0') ?? 0;
          
          return _buildFriendCard(
            name: friend['displayName'] ?? friend['username'] ?? 'Player',
            status: friend['isOnline'] == true ? 'Online' : 'Offline',
            isOnline: friend['isOnline'] == true,
            index: index,
            friendId: friendId > 0 ? friendId : null,
            friendData: friend,
          );
        },
      ),
    );
  }

  Widget _buildOnlineList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_onlineFriends.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off, size: 80, color: Colors.white24),
            const SizedBox(height: 16),
            Text(
              'No friends online',
              style: TextStyle(color: Colors.white54, fontSize: 18),
            ),
          ],
        ),
      );
    }
    
    return RefreshIndicator(
      onRefresh: _loadFriends,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _onlineFriends.length,
        itemBuilder: (context, index) {
          final friend = _onlineFriends[index];
          // Parse id safely (backend might send as int or string)
          final friendId = friend['id'] is int 
              ? friend['id'] as int
              : int.tryParse(friend['id']?.toString() ?? '0') ?? 0;
          
          return _buildFriendCard(
            name: friend['displayName'] ?? friend['username'] ?? 'Player',
            status: friend['currentGame'] ?? 'Online',
            isOnline: true,
            index: index,
            friendId: friendId > 0 ? friendId : null,
            friendData: friend,
          );
        },
      ),
    );
  }

  Widget _buildRequestsList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 80, color: Colors.white24),
            const SizedBox(height: 16),
            Text(
              'No friend requests',
              style: TextStyle(color: Colors.white54, fontSize: 18),
            ),
          ],
        ),
      );
    }
    
    return RefreshIndicator(
      onRefresh: _loadFriends,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _requests.length,
        itemBuilder: (context, index) {
          final request = _requests[index];
          final mutualCount = request['mutualFriends'] ?? 0;
          // ✅ Parse id to int (backend might send as string)
          final requestId = int.tryParse(request['id']?.toString() ?? '0') ?? 
                           int.tryParse(request['requestId']?.toString() ?? '0') ?? 
                           0;
          return _buildRequestCard(
            requestId: requestId,
            name: request['displayName'] ?? request['username'] ?? 'Player',
            mutualFriends: '$mutualCount mutual friends',
            index: index,
          );
        },
      ),
    );
  }

  Widget _buildFriendCard({
    required String name,
    required String status,
    required bool isOnline,
    required int index,
    int? friendId,
    Map<String, dynamic>? friendData,
  }) {
    return Card(
      color: AppTheme.surfaceColor.withOpacity(0.5),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isOnline ? AppTheme.successColor.withOpacity(0.5) : Colors.transparent,
          width: 1,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        leading: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryColor.withOpacity(0.6),
                    AppTheme.accentColor.withOpacity(0.6),
                  ],
                ),
              ),
              child: CircleAvatar(
                radius: 28,
                backgroundColor: Colors.transparent,
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
            ),
            if (isOnline)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: AppTheme.successColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.surfaceColor, width: 2),
                  ),
                ),
              ),
          ],
        ),
        title: Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Row(
          children: [
            if (isOnline)
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(
                  color: AppTheme.successColor,
                  shape: BoxShape.circle,
                ),
              ),
            Expanded(
              child: Text(
                status,
                style: TextStyle(
                  color: isOnline ? AppTheme.successColor : Colors.white54,
                  fontSize: 13,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: IconButton(
                icon: const Icon(Icons.message_rounded, color: AppTheme.primaryColor, size: 20),
                onPressed: () {
                  if (friendId != null && friendId > 0) {
                    context.go('/chat/$friendId?name=${Uri.encodeComponent(name)}');
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Unable to open chat')),
                    );
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                color: AppTheme.accentColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: IconButton(
                icon: const Icon(Icons.videogame_asset_rounded, color: AppTheme.accentColor, size: 20),
                onPressed: () {
                  _showGameInviteDialog(name);
                },
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.2, end: 0);
  }

  Widget _buildRequestCard({
    required int requestId,
    required String name,
    required String mutualFriends,
    required int index,
  }) {
    return Card(
      color: AppTheme.surfaceColor.withOpacity(0.5),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: AppTheme.warningColor.withOpacity(0.3),
          child: Text(
            name[0],
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        title: Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          mutualFriends,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 12,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.check_circle, color: AppTheme.successColor),
              onPressed: () => _acceptFriendRequest(requestId, name),
            ),
            IconButton(
              icon: const Icon(Icons.cancel, color: AppTheme.errorColor),
              onPressed: () => _declineFriendRequest(requestId, name),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.2, end: 0);
  }
  
  /// ✅ Accept friend request
  Future<void> _acceptFriendRequest(int requestId, String name) async {
    try {
      print('✅ Accepting friend request from: $name (ID: $requestId)');
      
      final response = await _networkService.post(
        '${ApiConstants.acceptFriend}/$requestId',
      );
      
      if (response.statusCode == 200) {
        print('✅ Friend request accepted');
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Accepted friend request from $name'),
              backgroundColor: AppTheme.successColor,
            ),
          );
        }
        
        // Reload friends list
        await _loadFriends();
      } else {
        throw Exception('Failed to accept: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Failed to accept friend request: $e');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to accept request: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  /// ✅ Decline friend request
  Future<void> _declineFriendRequest(int requestId, String name) async {
    try {
      print('❌ Declining friend request from: $name (ID: $requestId)');
      
      final response = await _networkService.post(
        '${ApiConstants.rejectFriend}/$requestId',
      );
      
      if (response.statusCode == 200) {
        print('✅ Friend request declined');
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Declined friend request from $name'),
              backgroundColor: AppTheme.warningColor,
            ),
          );
        }
        
        // Reload friends list
        await _loadFriends();
      } else {
        throw Exception('Failed to decline: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Failed to decline friend request: $e');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to decline request: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showAddFriendDialog() {
    final TextEditingController usernameController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Add Friend',
            style: TextStyle(color: Colors.white),
          ),
          content: TextField(
            controller: usernameController,
            decoration: InputDecoration(
              hintText: 'Enter username or email',
              hintStyle: const TextStyle(color: Colors.white54),
              filled: true,
              fillColor: AppTheme.backgroundColor.withOpacity(0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            style: const TextStyle(color: Colors.white),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final username = usernameController.text.trim();
                
                if (username.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter username or email'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  return;
                }
                
                Navigator.pop(context);
                
                // ✅ Call API to send friend request
                await _sendFriendRequest(username);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
              ),
              child: const Text('Send Request'),
            ),
          ],
        );
      },
    );
  }
  
  /// ✅ Send friend request to backend
  Future<void> _sendFriendRequest(String usernameOrEmail) async {
    try {
      // ✅ Enhanced debug logging
      final trimmed = usernameOrEmail.trim();
      print('📤 Sending friend request to: "$trimmed"');
      print('📤 Length: ${trimmed.length}');
      print('📤 Has whitespace: ${trimmed != usernameOrEmail}');
      
      final response = await _networkService.post(
        ApiConstants.friendRequest,
        data: {
          'usernameOrEmail': trimmed,  // ✅ FIXED: Correct field name!
        },
      );
      
      // ✅ Enhanced response logging
      print('📥 Response status: ${response.statusCode}');
      print('📥 Response body: ${response.data}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Friend request sent successfully');
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Friend request sent to $trimmed!'),
              backgroundColor: AppTheme.successColor,
            ),
          );
        }
        
        // Reload requests list
        await _loadFriends();
      } else if (response.statusCode == 404) {
        // User not found
        final message = response.data?['message'] ?? 'User not found';
        print('❌ 404: $message');
        throw Exception(message);
      } else if (response.statusCode == 400) {
        // Bad request (duplicate, self-request, etc.)
        final message = response.data?['message'] ?? 'Invalid request';
        print('❌ 400: $message');
        throw Exception(message);
      } else {
        throw Exception('Failed to send friend request: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Failed to send friend request: $e');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: ${e.toString().replaceAll('Exception: ', '')}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  void _showGameInviteDialog(String friendName) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Invite $friendName to Play',
            style: const TextStyle(color: Colors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildGameOption('Battleship', '⚓', () {
                Navigator.pop(context);
                context.push('/games/battleship');
              }),
              _buildGameOption('Sudoku', '🧩', () {
                Navigator.pop(context);
                context.push('/games/sudoku');
              }),
              _buildGameOption('Rubik Cube', '🎲', () {
                Navigator.pop(context);
                context.push('/games/rubik');
              }),
              _buildGameOption('2048', '🎯', () {
                Navigator.pop(context);
                context.push('/games/2048');
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGameOption(String name, String emoji, VoidCallback onTap) {
    return ListTile(
      leading: Text(
        emoji,
        style: const TextStyle(fontSize: 24),
      ),
      title: Text(
        name,
        style: const TextStyle(color: Colors.white),
      ),
      onTap: onTap,
    );
  }
}

