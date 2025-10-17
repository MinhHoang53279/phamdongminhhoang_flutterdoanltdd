import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../services/chat_service.dart' as chat_svc;
import '../../providers/auth_provider.dart';

class ChatScreen extends StatefulWidget {
  final int friendId;
  final String? friendName;
  
  const ChatScreen({
    super.key, 
    required this.friendId,
    this.friendName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<chat_svc.ChatMessage> _messages = [];
  final chat_svc.ChatService _chatService = chat_svc.ChatService.instance;
  
  bool _isLoading = false;
  bool _isSending = false;
  int? _currentUserId;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().currentUser?.id;
      _currentUserId = userId is String ? int.tryParse(userId) : userId as int?;
      _loadChatHistory();
      _markMessagesAsRead();
      _startAutoRefresh();
    });
  }
  
  /// Start auto-refresh timer to check for new messages every 5 seconds
  void _startAutoRefresh() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted && !_isLoading) {
        _loadChatHistory(silent: true);
      }
    });
  }

  /// Load chat history from backend
  Future<void> _loadChatHistory({bool silent = false}) async {
    if (_isLoading || _currentUserId == null) return;
    
    setState(() => _isLoading = true);
    
    try {
      final messages = await _chatService.getChatHistory(
        friendId: widget.friendId,
        limit: 50,
      );
      
      setState(() {
        _messages.clear();
        _messages.addAll(messages.map((msg) {
          // Mark as "isMe" if senderId matches current user
          return chat_svc.ChatMessage(
            id: msg.id,
            senderId: msg.senderId,
            receiverId: msg.receiverId,
            message: msg.message,
            timestamp: msg.timestamp,
            isRead: msg.isRead,
            isMe: msg.senderId == _currentUserId,
          );
        }));
      });
      
      // Scroll to bottom
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    } catch (e) {
      print('❌ Error loading chat history: $e');
      if (!silent) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load chat history')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }
  
  /// Mark messages as read
  Future<void> _markMessagesAsRead() async {
    try {
      await _chatService.markAsRead(friendId: widget.friendId);
    } catch (e) {
      print('❌ Error marking messages as read: $e');
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.surfaceColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            // Use GoRouter's pop to go back to friends screen
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/friends');
            }
          },
        ),
        title: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.3),
                  child: Text(
                    widget.friendName?.substring(0, 1).toUpperCase() ?? 'F',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppTheme.successColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.surfaceColor, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.friendName ?? 'Friend',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Text(
                  'Online',
                  style: TextStyle(
                    color: AppTheme.successColor,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.videogame_asset, color: AppTheme.primaryColor),
            onPressed: () {
              _showGameInviteDialog();
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Messages List
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return _buildMessage(_messages[index], index);
              },
            ),
          ),
          
          // Input Area
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      hintStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: AppTheme.backgroundColor.withOpacity(0.5),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                    style: const TextStyle(color: Colors.white),
                    maxLines: null,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(chat_svc.ChatMessage message, int index) {
    return Align(
      alignment: message.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.7,
        ),
        decoration: BoxDecoration(
          gradient: message.isMe
              ? AppTheme.primaryGradient
              : null,
          color: message.isMe
              ? null
              : AppTheme.surfaceColor.withOpacity(0.5),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(message.isMe ? 16 : 4),
            bottomRight: Radius.circular(message.isMe ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message.formattedTime,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideY(begin: 0.2, end: 0);
  }

  Future<void> _sendMessage() async {
    final messageText = _messageController.text.trim();
    if (messageText.isEmpty || _isSending || _currentUserId == null) return;
    
    setState(() => _isSending = true);
    _messageController.clear();
    
    try {
      final sentMessage = await _chatService.sendMessage(
        friendId: widget.friendId,
        message: messageText,
      );
      
      setState(() {
        _messages.add(chat_svc.ChatMessage(
          id: sentMessage.id,
          senderId: _currentUserId!,
          receiverId: widget.friendId,
          message: sentMessage.message,
          timestamp: sentMessage.timestamp,
          isRead: false,
          isMe: true,
        ));
      });
      
      // Scroll to bottom
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    } catch (e) {
      print('❌ Error sending message: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to send message')),
      );
      // Restore message text
      _messageController.text = messageText;
    } finally {
      setState(() => _isSending = false);
    }
  }

  void _showGameInviteDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Send Game Invite',
            style: TextStyle(color: Colors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildGameOption('Battleship', '⚓'),
              _buildGameOption('Sudoku', '🧩'),
              _buildGameOption('Rubik Cube', '🎲'),
              _buildGameOption('2048', '🎯'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGameOption(String name, String emoji) {
    return ListTile(
      leading: Text(
        emoji,
        style: const TextStyle(fontSize: 24),
      ),
      title: Text(
        name,
        style: const TextStyle(color: Colors.white),
      ),
      onTap: () {
        context.pop();  // Close dialog
        setState(() {
          _messages.add(chat_svc.ChatMessage(
            senderId: _currentUserId!,
            receiverId: widget.friendId,
            message: '🎮 Game Invite: $name',
            timestamp: DateTime.now(),
            isMe: true,
          ));
        });
      },
    );
  }
}
