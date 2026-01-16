import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:servenow/providers/app_provider.dart';
import 'package:servenow/services/api_service.dart';
import 'package:servenow/screens/auth/login_screen.dart';
import 'package:servenow/screens/provider/service_request_details_screen.dart';
import 'package:servenow/models/service_provider_model.dart';
import 'package:servenow/screens/profile/provider_profile_screen.dart';
import 'package:servenow/screens/notifications/notifications_screen.dart';
import 'package:servenow/widgets/custom_button.dart';
import 'package:intl/intl.dart';

class ProviderHomeScreen extends StatefulWidget {
  const ProviderHomeScreen({super.key});

  @override
  State<ProviderHomeScreen> createState() => _ProviderHomeScreenState();
}

class _ProviderHomeScreenState extends State<ProviderHomeScreen> {
  bool _isAvailable = true;
  int _selectedIndex = 0;
  List<dynamic> _newRequests = [];
  List<dynamic> _activeJobs = [];
  List<dynamic> _jobHistory = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      final userId = appProvider.user?.id;
      
      if (userId != null) {
        // Get provider info to find their category
        final appProvider = Provider.of<AppProvider>(context, listen: false);
        final user = appProvider.user;
        String? providerCategory;
        
        if (user is ServiceProviderModel) {
          providerCategory = user.serviceCategory;
        } else if (user is Map<String, dynamic>) {
          providerCategory = user['service_category'];
        }
        
        // Load new requests (available requests in provider's category)
        if (providerCategory != null) {
          final newRequestsResponse = await ApiService.get('requests/list', params: {
            'available': 'true',
            'category': providerCategory
          });
          
          if (newRequestsResponse['success'] == true) {
            setState(() {
              _newRequests = newRequestsResponse['data'] ?? [];
            });
          }
        } else {
          // Fallback: Load requests assigned to this provider
          final newRequestsResponse = await ApiService.get('requests/list', params: {
            'provider_id': userId.toString(),
            'status': 'pending'
          });
          
          if (newRequestsResponse['success'] == true) {
            setState(() {
              _newRequests = newRequestsResponse['data'] ?? [];
            });
          }
        }

        // Load active jobs (accepted/in_progress status)
        final activeJobsResponse = await ApiService.get('requests/list', params: {
          'provider_id': userId.toString(),
          'status': 'accepted,in_progress'
        });
        
        if (activeJobsResponse['success'] == true) {
          setState(() {
            _activeJobs = activeJobsResponse['data'] ?? [];
          });
        }

        // Load job history (completed/cancelled/rejected status)
        final historyResponse = await ApiService.get('requests/list', params: {
          'provider_id': userId.toString(),
          'status': 'completed,cancelled,rejected'
        });
        
        if (historyResponse['success'] == true) {
          setState(() {
            _jobHistory = historyResponse['data'] ?? [];
          });
        }
      }
    } catch (e) {
      print('Error loading provider data: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateAvailability() async {
    try {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      final userId = appProvider.user?.id;
      
      if (userId != null) {
        final response = await ApiService.put('providers/availability', {
          'provider_id': userId,
          'is_available': _isAvailable
        });
        
        if (response['success'] != true) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response['message'] ?? 'Failed to update availability')),
          );
          setState(() {
            _isAvailable = !_isAvailable; // Revert on failure
          });
        }
      }
    } catch (e) {
      print('Error updating availability: $e');
      setState(() {
        _isAvailable = !_isAvailable; // Revert on error
      });
    }
  }

  void _handleLogout() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  Widget _buildRequestCard(Map<String, dynamic> request) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  child: Icon(
                    _getCategoryIcon(request['category'] ?? ''),
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request['category'] ?? 'Service',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        _formatDistance(request['distance']),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'LKR ${request['estimated_price'] ?? '0'}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  'Customer: ${request['user_name'] ?? 'Unknown'}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(request['status'] ?? 'pending').withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _getStatusColor(request['status'] ?? 'pending')),
                  ),
                  child: Text(
                    _formatStatus(request['status'] ?? 'pending'),
                    style: TextStyle(
                      color: _getStatusColor(request['status'] ?? 'pending'),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Location: ${request['location_address'] ?? 'Not specified'}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (request['scheduled_date'] != null) ...[
              const SizedBox(height: 8),
              Text(
                'Scheduled: ${_formatDateTime(request['scheduled_date'])}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: 16),
            _buildActionButtons(request),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(Map<String, dynamic> request) {
    String status = request['status'] ?? '';
    
    // New Requests Tab - Show Accept button
    if (_selectedIndex == 0) {
      return Row(
        children: [
          Expanded(
            child: CustomButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => ServiceRequestDetailsScreen(requestId: request['id']),
                  ),
                ).then((_) => _loadData());
              },
              text: request['provider_id'] == null ? 'Accept Job' : 'View Details',
              backgroundColor: request['provider_id'] == null 
                  ? Theme.of(context).colorScheme.primary 
                  : Theme.of(context).colorScheme.secondary,
            ),
          ),
          if (request['provider_id'] == null) ...[
            const SizedBox(width: 8),
            Expanded(
              child: CustomButton(
                onPressed: () => _updateRequestStatus(request['id'], 'rejected'),
                text: 'Decline',
                backgroundColor: Colors.red.shade50,
                textColor: Colors.red,
              ),
            ),
          ],
        ],
      );
    }
    
    // Active Jobs Tab - Show status update buttons
    if (_selectedIndex == 1) {
      if (status == 'accepted') {
        return Row(
          children: [
            Expanded(
              child: CustomButton(
                onPressed: () => _updateRequestStatus(request['id'], 'in_progress'),
                text: 'Start Job',
                backgroundColor: Colors.orange,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CustomButton(
                onPressed: () => _updateRequestStatus(request['id'], 'completed'),
                text: 'Complete',
                backgroundColor: Colors.green,
              ),
            ),
          ],
        );
      } else if (status == 'in_progress') {
        return Row(
          children: [
            Expanded(
              child: CustomButton(
                onPressed: () => _updateRequestStatus(request['id'], 'completed'),
                text: 'Mark Complete',
                backgroundColor: Colors.green,
              ),
            ),
          ],
        );
      }
    }
    
    // History Tab or other cases - Show View Details
    return Row(
      children: [
        Expanded(
          child: CustomButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ServiceRequestDetailsScreen(requestId: request['id']),
                ),
              ).then((_) => _loadData());
            },
            text: 'View Details',
            backgroundColor: Theme.of(context).colorScheme.secondary,
          ),
        ),
      ],
    );
  }

  Future<void> _updateRequestStatus(dynamic requestId, String newStatus) async {
    try {
      final response = await ApiService.put('requests/update', {
        'id': requestId,
        'status': newStatus,
      });

      if (response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Job status updated to ${newStatus.replaceAll('_', ' ')}'),
            backgroundColor: Colors.green,
          ),
        );
        _loadData(); // Refresh the data
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update status: ${response['message']}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }


  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'mechanic': return Icons.car_repair;
      case 'plumber': return Icons.plumbing;
      case 'electrician': return Icons.electric_bolt;
      case 'cleaner': return Icons.cleaning_services;
      case 'carpenter': return Icons.carpenter;
      case 'pest control': return Icons.pest_control;
      case 'gardener': return Icons.grass;
      case 'painter': return Icons.format_paint;
      default: return Icons.build;
    }
  }

  String _formatDistance(dynamic distance) {
    if (distance == null) return 'Distance unknown';
    final dist = double.tryParse(distance.toString()) ?? 0;
    if (dist < 1) {
      return '${(dist * 1000).round()}m away';
    } else {
      return '${dist.toStringAsFixed(1)}km away';
    }
  }

  String _formatStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending': return 'Pending';
      case 'accepted': return 'Accepted';
      case 'in_progress': return 'In Progress';
      case 'completed': return 'Completed';
      case 'cancelled': return 'Cancelled';
      default: return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending': return Colors.orange;
      case 'accepted': return Colors.blue;
      case 'in_progress': return Colors.purple;
      case 'completed': return Colors.green;
      case 'cancelled': return Colors.red;
      default: return Colors.grey;
    }
  }

  String _formatDateTime(String dateTime) {
    try {
      final dt = DateTime.parse(dateTime);
      return DateFormat('MMM dd, yyyy HH:mm').format(dt);
    } catch (e) {
      return dateTime;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Provider Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
          ),
          Switch(
            value: _isAvailable,
            onChanged: (value) {
              setState(() {
                _isAvailable = value;
              });
              _updateAvailability();
            },
          ),
          const SizedBox(width: 16),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const NotificationsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const ProviderProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          // New Requests Tab
          _isLoading 
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'New Requests',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.refresh),
                          onPressed: _loadData,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_newRequests.isEmpty)
                      Center(
                        child: Column(
                          children: [
                            const SizedBox(height: 50),
                            Icon(
                              Icons.inbox_outlined,
                              size: 64,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No new requests',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'New service requests will appear here',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _newRequests.length,
                        itemBuilder: (context, index) {
                          return _buildRequestCard(_newRequests[index]);
                        },
                      ),
                  ],
                ),
              ),
          // Active Jobs Tab
          _isLoading 
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Active Jobs',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.refresh),
                          onPressed: _loadData,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_activeJobs.isEmpty)
                      Center(
                        child: Column(
                          children: [
                            const SizedBox(height: 50),
                            Icon(
                              Icons.work_outline,
                              size: 64,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No active jobs',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Accepted jobs will appear here',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _activeJobs.length,
                        itemBuilder: (context, index) {
                          return _buildRequestCard(_activeJobs[index]);
                        },
                      ),
                  ],
                ),
              ),
          // History Tab
          _isLoading 
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Job History',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.refresh),
                          onPressed: _loadData,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_jobHistory.isEmpty)
                      Center(
                        child: Column(
                          children: [
                            const SizedBox(height: 50),
                            Icon(
                              Icons.history,
                              size: 64,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No job history',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Completed jobs will appear here',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _jobHistory.length,
                        itemBuilder: (context, index) {
                          return _buildRequestCard(_jobHistory[index]);
                        },
                      ),
                  ],
                ),
              ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.new_releases),
            label: 'New',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_car),
            label: 'Active',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
        ],
      ),
    );
  }
} 