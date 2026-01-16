import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:servenow/providers/app_provider.dart';
import 'package:servenow/services/api_service.dart';
import 'package:servenow/services/location_service.dart';
import 'package:servenow/screens/auth/login_screen.dart';
import 'package:servenow/screens/customer/service_request_screen.dart';
import 'package:servenow/screens/customer/search_providers_screen.dart';
import 'package:servenow/screens/profile/customer_profile_screen.dart';
import 'package:servenow/screens/notifications/customer_notifications_screen.dart';
import 'package:servenow/widgets/service_category_card.dart';
import 'package:servenow/models/user_model.dart';
import 'package:servenow/models/service_provider_model.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  List<dynamic> _categories = [];
  List<dynamic> _recentRequests = [];
  bool _isLoading = true;
  String _currentLocation = 'Jaffna, Sri Lanka'; // Default location
  double? _currentLat;
  double? _currentLng;
  bool _locationPermissionRequested = false;

  @override
  void initState() {
    super.initState();
    _loadData();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    if (_locationPermissionRequested) return;
    _locationPermissionRequested = true;

    try {
      // Request location permission
      final hasPermission = await LocationService.requestLocationPermission();
      
      if (hasPermission && mounted) {
        // Get current position
        final position = await LocationService.getCurrentLocation();
        
        if (position != null && mounted) {
          setState(() {
            _currentLat = position.latitude;
            _currentLng = position.longitude;
          });

          // Get address from coordinates
          final address = await LocationService.getAddressFromCoordinates(
            position.latitude,
            position.longitude,
          );

          if (address != null && mounted) {
            setState(() {
              _currentLocation = address;
            });

            // Update user's location in database
            await _updateUserLocation(position.latitude, position.longitude, address);
          }
        }
      } else if (mounted) {
        // Permission denied, show dialog
        _showLocationPermissionDialog();
      }
    } catch (e) {
      print('Error getting location: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unable to get location: $e'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  Future<void> _updateUserLocation(double lat, double lng, String address) async {
    try {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      final user = appProvider.user;

      if (user != null) {
        int userId;
        if (user is UserModel) {
          userId = user.id;
        } else if (user is ServiceProviderModel) {
          userId = user.id;
        } else if (user is Map<String, dynamic>) {
          userId = int.parse(user['id'].toString());
        } else {
          throw Exception('Invalid user data format');
        }

        final response = await ApiService.put('users/update_location', {
          'user_id': userId,
          'latitude': lat,
          'longitude': lng,
          'address': address,
        });

        if (response['success'] == true) {
          print('User location updated successfully');
          // Update the user in app provider
          appProvider.updateUser(response['data']);
        } else {
          print('Failed to update location: ${response['message']}');
        }
      }
    } catch (e) {
      print('Error updating user location: $e');
    }
  }

  void _showLocationPermissionDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Location Permission'),
          content: const Text(
            'Location permission is needed to show nearby service providers and set your current location. You can still use the app without it.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Skip'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                // Try again
                _locationPermissionRequested = false;
                await _getCurrentLocation();
              },
              child: const Text('Try Again'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _loadData() async {
    try {
      setState(() {
        _isLoading = true;
      });

      // Fetch categories
      print('Fetching categories...');
      final categoriesResponse = await ApiService.get('categories/list');
      print('Categories response: $categoriesResponse');
      
      if (categoriesResponse['success'] == true && mounted) {
        setState(() {
          _categories = categoriesResponse['data'] ?? [];
        });
        print('Categories loaded: ${_categories.length} items');
      } else {
        print('Failed to load categories: ${categoriesResponse['message']}');
      }

    // Fetch recent requests
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      final user = appProvider.user;
      int? userId;
      
      if (user != null) {
        if (user is UserModel) {
          userId = user.id;
        } else if (user is ServiceProviderModel) {
          userId = user.id;
        } else if (user is Map<String, dynamic>) {
          userId = int.tryParse(user['id'].toString());
        }
      }
      if (userId != null && mounted) {
        print('Fetching requests for user: $userId');
        final requestsResponse = await ApiService.get('requests/list', params: {'user_id': userId.toString()});
        print('Requests response: $requestsResponse');
        
        if (requestsResponse['success'] == true && mounted) {
          setState(() {
            _recentRequests = requestsResponse['data'] ?? [];
          });
          print('Requests loaded: ${_recentRequests.length} items');
        } else {
          print('Failed to load requests: ${requestsResponse['message']}');
        }
      } else {
        print('No user ID available, skipping requests fetch');
      }

      // If we got categories but they're empty, load static as fallback
      if (_categories.isEmpty && mounted) {
        print('Categories empty, loading static data as fallback');
        _loadStaticData();
      }
    } catch (e) {
      print('Error loading data: $e');
      // Fallback to static data if API fails
      if (mounted) {
        _loadStaticData();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _loadStaticData() {
    setState(() {
      _categories = [
        {'id': 1, 'name': 'Mechanic', 'icon': 'car_repair'},
        {'id': 2, 'name': 'Plumber', 'icon': 'plumbing'},
        {'id': 3, 'name': 'Electrician', 'icon': 'electric_bolt'},
        {'id': 4, 'name': 'Cleaner', 'icon': 'cleaning_services'},
        {'id': 5, 'name': 'Carpenter', 'icon': 'carpenter'},
        {'id': 6, 'name': 'Pest Control', 'icon': 'pest_control'},
        {'id': 7, 'name': 'Gardener', 'icon': 'grass'},
        {'id': 8, 'name': 'More', 'icon': 'more_horiz'},
      ];
      _recentRequests = [
        {'id': 1, 'service_type': 'Car Repair', 'status': 'completed', 'created_at': '2024-01-01'},
        {'id': 2, 'service_type': 'Car Repair', 'status': 'completed', 'created_at': '2024-01-01'},
        {'id': 3, 'service_type': 'Car Repair', 'status': 'completed', 'created_at': '2024-01-01'},
      ];
    });
  }

  IconData _getIconForCategory(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'car_repair': return Icons.car_repair;
      case 'plumbing': return Icons.plumbing;
      case 'electric_bolt': return Icons.electric_bolt;
      case 'cleaning_services': return Icons.cleaning_services;
      case 'carpenter': return Icons.carpenter;
      case 'pest_control': return Icons.pest_control;
      case 'grass': return Icons.grass;
      case 'more_horiz': return Icons.more_horiz;
      case 'mechanic': return Icons.car_repair;
      case 'plumber': return Icons.plumbing;
      case 'electrician': return Icons.electric_bolt;
      case 'cleaner': return Icons.cleaning_services;
      case 'gardener': return Icons.grass;
      case 'painter': return Icons.format_paint;
      default: return Icons.build;
    }
  }

  String _formatStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending': return 'Pending';
      case 'accepted': return 'Accepted';
      case 'in_progress': return 'In Progress';
      case 'completed': return 'Completed';
      case 'cancelled': return 'Cancelled';
      case 'rejected': return 'Rejected';
      default: return status;
    }
  }

  void _showRequestDetails(Map<String, dynamic> request) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              child: Icon(
                _getIconForCategory((request['category'] ?? '').toString().toLowerCase()),
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                request['category'] ?? 'Service Request',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Status Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _getStatusColor(request['status'] ?? 'pending').withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _getStatusColor(request['status'] ?? 'pending')),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _getStatusIcon(request['status'] ?? 'pending'),
                          color: _getStatusColor(request['status'] ?? 'pending'),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Status: ${_formatStatus(request['status'] ?? 'pending')}',
                          style: TextStyle(
                            color: _getStatusColor(request['status'] ?? 'pending'),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _getStatusDescription(request['status'] ?? 'pending'),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Request Details
              _buildDetailRow('Title', request['title'] ?? 'Not specified'),
              _buildDetailRow('Description', request['description'] ?? 'No description provided'),
              _buildDetailRow('Location', request['location_address'] ?? 'Not specified'),
              
              // Provider Information
              if (request['provider_name'] != null) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.person, color: Colors.green[700], size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Service Provider Assigned',
                            style: TextStyle(
                              color: Colors.green[700],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildDetailRow('Provider Name', request['provider_name'] ?? 'Unknown'),
                      if (request['provider_phone'] != null)
                        _buildDetailRow('Provider Phone', request['provider_phone']),
                      if (request['provider_rating'] != null && request['provider_rating'] != '0.00')
                        _buildDetailRow('Provider Rating', '${request['provider_rating']} ⭐'),
                    ],
                  ),
                ),
              ] else ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.schedule, color: Colors.orange[700], size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Waiting for provider to accept',
                        style: TextStyle(
                          color: Colors.orange[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              
              const SizedBox(height: 16),
              
              // Pricing Information
              if (request['estimated_price'] != null && (double.tryParse(request['estimated_price'].toString()) ?? 0) > 0) ...[
                _buildDetailRow('Your Budget', 'LKR ${request['estimated_price']}'),
              ],
              if (request['final_price'] != null && (double.tryParse(request['final_price'].toString()) ?? 0) > 0) ...[
                _buildDetailRow('Final Price', 'LKR ${request['final_price']}', isHighlight: true),
                _buildDetailRow('Payment Status', _formatPaymentStatus(request['payment_status'] ?? 'pending')),
              ],
              
              // Dates
              _buildDetailRow('Request Date', _formatDateTime(request['created_at'] ?? '')),
              if (request['scheduled_date'] != null)
                _buildDetailRow('Scheduled Date', _formatDateTime(request['scheduled_date'])),
              if (request['completed_at'] != null)
                _buildDetailRow('Completed Date', _formatDateTime(request['completed_at'])),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Refresh data when details dialog is closed
              _loadData();
            },
            child: const Text('Close'),
          ),
          // Show payment button for completed services
          if (request['status'] == 'completed' && 
              request['final_price'] != null && 
              (double.tryParse(request['final_price'].toString()) ?? 0) > 0 &&
              (request['payment_status'] == null || request['payment_status'] == 'pending'))
            ElevatedButton(
              onPressed: () => _showPaymentDialog(request),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('Pay Now'),
            ),
          // Show rating button for completed services with provider
          if (request['status'] == 'completed' && 
              request['provider_id'] != null)
            ElevatedButton(
              onPressed: () => _showRatingDialog(request),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: const Text('Rate Service'),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isHighlight ? Colors.green[700] : null,
                fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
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

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending': return Icons.schedule;
      case 'accepted': return Icons.check_circle_outline;
      case 'in_progress': return Icons.work_outline;
      case 'completed': return Icons.task_alt;
      case 'cancelled': return Icons.cancel_outlined;
      default: return Icons.info_outline;
    }
  }

  String _getStatusDescription(String status) {
    switch (status.toLowerCase()) {
      case 'pending': return 'Your request is waiting for a service provider to accept it.';
      case 'accepted': return 'A service provider has accepted your request and will contact you soon.';
      case 'in_progress': return 'The service provider is currently working on your request.';
      case 'completed': return 'Your service has been completed successfully.';
      case 'cancelled': return 'This request has been cancelled.';
      default: return 'Status information not available.';
    }
  }

  String _formatPaymentStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending': return 'Payment Pending';
      case 'completed': return 'Payment Completed';
      case 'failed': return 'Payment Failed';
      default: return status;
    }
  }

  String _formatDateTime(String dateTime) {
    try {
      final dt = DateTime.parse(dateTime);
      return '${dt.day}/${dt.month}/${dt.year} at ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTime;
    }
  }

  void _showPaymentDialog(Map<String, dynamic> request) {
    final finalPrice = request['final_price'] ?? request['estimated_price'] ?? '0';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.payment, color: Colors.green[700]),
            const SizedBox(width: 8),
            const Text('Payment Details'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Service: ${request['category'] ?? 'Service'}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (request['provider_name'] != null)
                    Text('Provider: ${request['provider_name']}'),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Amount to Pay:'),
                      Text(
                        'LKR ${finalPrice}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.green[700],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Payment Method Selection
            Text(
              'Payment Method:',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            
            // Cash Payment (Default)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.money, color: Colors.green[700]),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Cash Payment (Recommended)',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  Icon(Icons.check_circle, color: Colors.green[700]),
                ],
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Digital Payment
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.credit_card, color: Colors.blue[700]),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Digital Payment (Mobile/Online)',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  Icon(Icons.check_circle, color: Colors.blue[700]),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange[700]),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Payment will be made directly to the service provider',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Refresh data when payment dialog is closed
              _loadData();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => _processPayment(request),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Mark as Paid'),
          ),
        ],
      ),
    );
  }

  Future<void> _processPayment(Map<String, dynamic> request) async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Processing payment...'),
            ],
          ),
        ),
      );

      // Update payment status
      final response = await ApiService.put('requests/update', {
        'id': request['id'],
        'payment_status': 'completed',
        'payment_method': 'cash', // Default to cash
      });

      // Close loading dialog
      Navigator.of(context).pop();

      if (response['success'] == true) {
        // Show success dialog
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green[700]),
                const SizedBox(width: 8),
                const Text('Payment Completed'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Your payment has been recorded successfully!'),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text('Amount Paid: LKR ${request['final_price'] ?? request['estimated_price']}'),
                      const SizedBox(height: 4),
                      const Text('Payment Method: Cash'),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close success dialog
                  Navigator.of(context).pop(); // Close payment dialog
                  Navigator.of(context).pop(); // Close details dialog
                  // Refresh the data
                  _loadData();
                },
                child: const Text('Done'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close success dialog
                  Navigator.of(context).pop(); // Close payment dialog
                  Navigator.of(context).pop(); // Close details dialog
                  // Show rating dialog
                  _showRatingDialog(request);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                child: const Text('Rate Service'),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to process payment: ${response['message']}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      // Close loading dialog if still open
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error processing payment: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _showRatingDialog(Map<String, dynamic> request) async {
    // Prevent duplicate ratings: check if this request is already rated by the user
    try {
      final check = await ApiService.get('ratings/list', params: {
        'user_id': request['user_id'].toString(),
      });
      if (check['success'] == true) {
        final List ratings = (check['data'] as List? ) ?? [];
        final alreadyRated = ratings.any((r) =>
            r['service_request_id']?.toString() == request['id'].toString());
        if (alreadyRated) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('You have already rated this service.')),
          );
          return;
        }
      }
    } catch (_) {}

    int selectedRating = 5; // Default to 5 stars
    final reviewController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Row(
            children: [
              Icon(Icons.star_rate, color: Colors.orange[700]),
              const SizedBox(width: 8),
              const Text('Rate Service'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Service Info
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Service: ${request['category'] ?? 'Service'}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (request['provider_name'] != null)
                      Text('Provider: ${request['provider_name']}'),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Rating Section
              const Text(
                'How would you rate this service?',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              
              // Star Rating
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedRating = index + 1;
                        });
                      },
                      child: Icon(
                        index < selectedRating ? Icons.star : Icons.star_border,
                        color: Colors.orange,
                        size: 40,
                      ),
                    );
                  }),
                ),
              ),
              
              const SizedBox(height: 8),
              
              Center(
                child: Text(
                  _getRatingText(selectedRating),
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Review Section
              const Text(
                'Write a review (optional):',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              
              TextField(
                controller: reviewController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Tell us about your experience...',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Refresh data when rating dialog is closed
                _loadData();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => _submitRating(request, selectedRating, reviewController.text),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: const Text('Submit Rating'),
            ),
          ],
        ),
      ),
    );
  }

  String _getRatingText(int rating) {
    switch (rating) {
      case 1: return 'Poor';
      case 2: return 'Fair';
      case 3: return 'Good';
      case 4: return 'Very Good';
      case 5: return 'Excellent';
      default: return '';
    }
  }

  Future<void> _submitRating(Map<String, dynamic> request, int rating, String review) async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Submitting rating...'),
            ],
          ),
        ),
      );

      // Submit rating to backend
      final response = await ApiService.post('ratings/create', {
        'service_request_id': request['id'],
        'user_id': request['user_id'],
        'provider_id': request['provider_id'],
        'rating': rating,
        'review': review.isNotEmpty ? review : null,
      });

      // Close loading dialog
      Navigator.of(context).pop();

      if (response['success'] == true) {
        // Close rating dialog and the underlying details dialog, go back to home
        if (Navigator.of(context).canPop()) Navigator.of(context).pop();
        if (Navigator.of(context).canPop()) Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Thanks! Your rating was submitted.')),
        );
        _loadData();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit rating: ${response['message']}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      // Close loading dialog if still open
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error submitting rating: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _handleLogout(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Current Location',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.white.withOpacity(0.7),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _currentLocation,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (_currentLat != null && _currentLng != null)
                  Icon(
                    Icons.location_on,
                    size: 16,
                    color: Colors.white.withOpacity(0.8),
                  ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: () {
              _locationPermissionRequested = false;
              _getCurrentLocation();
            },
            tooltip: 'Refresh Location',
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const CustomerNotificationsScreen(),
                ),
              );
            },
            tooltip: 'Notifications',
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const CustomerProfileScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _handleLogout(context),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Search Bar
                    TextField(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const SearchProvidersScreen(),
                          ),
                        );
                      },
                      readOnly: true,
                      decoration: InputDecoration(
                        hintText: 'Search for services...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surface,
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Service Categories
                    Text(
                      'Service Categories',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.8,
                      ),
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        try {
                          final category = _categories[index];
                          return ServiceCategoryCard(
                            icon: _getIconForCategory(category['icon'] ?? 'build'),
                            label: category['name'] ?? 'Service',
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => SearchProvidersScreen(
                                    categoryId: int.tryParse(category['id']?.toString() ?? '0') ?? 0,
                                    categoryName: category['name'],
                                  ),
                                ),
                              );
                            },
                          );
                        } catch (e) {
                          print('Error building category card: $e');
                          return const SizedBox.shrink();
                        }
                      },
                    ),
                    const SizedBox(height: 24),
                    // Recent Services
                    Text(
                      'Recent Services',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _recentRequests.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32.0),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.history,
                                    size: 64,
                                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No recent services',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Your service requests will appear here',
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _recentRequests.length,
                            itemBuilder: (context, index) {
                              final request = _recentRequests[index];
                              // Use 'category' field from database, fallback to 'title' or 'service_type'
                              final serviceType = request['category'] ?? request['title'] ?? request['service_type'] ?? 'Service';
                              final status = request['status'] ?? 'Unknown';
                              
                              return Card(
                                margin: const EdgeInsets.only(bottom: 16),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                    child: Icon(
                                      _getIconForCategory(serviceType.toString().toLowerCase()),
                                      color: Theme.of(context).colorScheme.primary,
                                    ),
                                  ),
                                  title: Text(serviceType.toString()),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Status: ${_formatStatus(status.toString())}'),
                                      if (request['estimated_price'] != null && (double.tryParse(request['estimated_price'].toString()) ?? 0) > 0)
                                        Text('Budget: LKR ${request['estimated_price']}', 
                                          style: TextStyle(fontSize: 12, color: Colors.green[600], fontWeight: FontWeight.w500)),
                                      if (request['provider_name'] != null)
                                        Text('Provider: ${request['provider_name']}', 
                                          style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                                    ],
                                  ),
                                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                                  onTap: () {
                                    _showRequestDetails(request);
                                  },
                                ),
                              );
                            },
                          ),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const ServiceRequestScreen(),
            ),
          );
          // Refresh data if request was created successfully
          if (result == true) {
            _loadData();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Request Service'),
      ),
    );
  }
} 