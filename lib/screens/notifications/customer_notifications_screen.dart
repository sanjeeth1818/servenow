import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:servenow/models/notification_model.dart';
import 'package:servenow/providers/app_provider.dart';
import 'package:servenow/services/api_service.dart';
import 'package:servenow/services/auth_service.dart';
import 'package:servenow/models/user_model.dart';
import 'package:intl/intl.dart';

class CustomerNotificationsScreen extends StatefulWidget {
  const CustomerNotificationsScreen({super.key});

  @override
  State<CustomerNotificationsScreen> createState() => _CustomerNotificationsScreenState();
}

class _CustomerNotificationsScreenState extends State<CustomerNotificationsScreen> {
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);

    try {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      final userData = appProvider.currentUser;
      
      UserModel? user;
      if (userData is UserModel) {
        user = userData;
      } else if (userData is Map<String, dynamic>) {
        user = UserModel.fromJson(userData);
      } else {
        user = await AuthService.getCurrentUser() as UserModel?;
      }

      if (user != null) {
        final response = await ApiService.get(
          'notifications/list',
          params: {
            'user_type': 'user',
            'user_id': user.id.toString(),
          },
        );

        if (response['success'] == true && mounted) {
          setState(() {
            _notifications = (response['data'] as List)
                .map((json) => NotificationModel.fromJson(json))
                .toList();
          });
        }
      }
    } catch (e) {
      print('Error loading notifications: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _markAsRead(NotificationModel notification) async {
    if (notification.isRead) return;

    try {
      final response = await ApiService.put('notifications/mark_read', {
        'id': notification.id.toString(),
      });

      if (response['success'] == true) {
        setState(() {
          final index = _notifications.indexWhere((n) => n.id == notification.id);
          if (index != -1) {
            _notifications[index] = NotificationModel(
              id: notification.id,
              userType: notification.userType,
              userId: notification.userId,
              title: notification.title,
              message: notification.message,
              type: notification.type,
              referenceId: notification.referenceId,
              isRead: true,
              createdAt: notification.createdAt,
            );
          }
        });
      }
    } catch (e) {
      print('Error marking notification as read: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNotifications,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notifications.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.notifications_none,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No notifications yet',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'You\'ll see updates about your service requests here',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadNotifications,
                  child: ListView.builder(
                    itemCount: _notifications.length,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemBuilder: (context, index) {
                      return _buildNotificationItem(_notifications[index]);
                    },
                  ),
                ),
    );
  }

  Widget _buildNotificationItem(NotificationModel notification) {
    final notificationData = _getNotificationData(notification);
    
    return Dismissible(
      key: Key('notification_${notification.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) {
        _markAsRead(notification);
      },
      child: InkWell(
        onTap: () {
          _markAsRead(notification);
          // Navigate to request details if reference_id exists
          if (notification.referenceId != null && notification.type == 'request_update') {
            // TODO: Navigate to request details screen
            // Navigator.push(context, MaterialPageRoute(...));
          }
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: notification.isRead ? Colors.grey[50] : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: notification.isRead 
                  ? Colors.grey[200]! 
                  : notificationData['color'].withOpacity(0.3),
              width: notification.isRead ? 1 : 2,
            ),
            boxShadow: notification.isRead
                ? []
                : [
                    BoxShadow(
                      color: notificationData['color'].withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: notificationData['color'].withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    notificationData['icon'],
                    color: notificationData['color'],
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: notification.isRead 
                                    ? FontWeight.normal 
                                    : FontWeight.bold,
                                color: Colors.grey[900],
                              ),
                            ),
                          ),
                          if (!notification.isRead)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: notificationData['color'],
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        notification.message,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _formatTime(notification.createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Map<String, dynamic> _getNotificationData(NotificationModel notification) {
    // Determine icon and color based on notification title/type
    String title = notification.title.toLowerCase();
    IconData icon;
    Color color;

    if (title.contains('accepted')) {
      icon = Icons.check_circle;
      color = Colors.green;
    } else if (title.contains('completed')) {
      icon = Icons.done_all;
      color = Colors.blue;
    } else if (title.contains('rejected') || title.contains('cancelled')) {
      icon = Icons.cancel;
      color = Colors.red;
    } else if (title.contains('started') || title.contains('progress')) {
      icon = Icons.play_circle;
      color = Colors.orange;
    } else if (title.contains('message')) {
      icon = Icons.message;
      color = Colors.purple;
    } else if (title.contains('rating')) {
      icon = Icons.star;
      color = Colors.amber;
    } else {
      icon = Icons.notifications;
      color = Theme.of(context).colorScheme.primary;
    }

    return {
      'icon': icon,
      'color': color,
    };
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 7) {
      return DateFormat('MMM d, y h:mm a').format(dateTime);
    } else if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }
}

