import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:servenow/providers/app_provider.dart';
import 'package:servenow/services/api_service.dart';
import 'package:servenow/widgets/custom_button.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class ServiceRequestDetailsScreen extends StatefulWidget {
  final dynamic requestId;
  
  const ServiceRequestDetailsScreen({
    super.key,
    required this.requestId,
  });

  @override
  State<ServiceRequestDetailsScreen> createState() => _ServiceRequestDetailsScreenState();
}

class _ServiceRequestDetailsScreenState extends State<ServiceRequestDetailsScreen> {
  Map<String, dynamic>? _request;
  bool _isLoading = true;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _loadRequestDetails();
  }

  Future<void> _loadRequestDetails() async {
    setState(() => _isLoading = true);
    
    try {
      final response = await ApiService.get('requests/details', params: {
        'request_id': widget.requestId.toString(),
      });
      
      if (response['success'] == true && mounted) {
        setState(() {
          _request = response['data'];
        });
      }
    } catch (e) {
      print('Error loading request details: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _updateRequestStatus(String status) async {
    setState(() => _isUpdating = true);
    
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final providerId = appProvider.user?.id;
    
    final response = await ApiService.put('requests/update', {
      'id': widget.requestId,
      'provider_id': providerId,
      'status': status,
    });
    
    setState(() => _isUpdating = false);
    
    if (response['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Request ${status == 'accepted' ? 'accepted' : status == 'rejected' ? 'rejected' : 'updated'} successfully'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop(true); // Return true to refresh list
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['message'] ?? 'Failed to update request'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _makePhoneCall(String phone) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  Future<void> _openMaps(double? lat, double? lng) async {
    if (lat != null && lng != null) {
      final Uri mapsUri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
      if (await canLaunchUrl(mapsUri)) {
        await launchUrl(mapsUri, mode: LaunchMode.externalApplication);
      }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Request Details'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _request == null
              ? const Center(child: Text('Failed to load request details'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _getStatusColor(_request?['status'] ?? 'pending').withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          (_request?['status'] ?? 'pending').toString().toUpperCase(),
                          style: TextStyle(
                            color: _getStatusColor(_request?['status'] ?? 'pending'),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Service Type & Title
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                            child: Icon(
                              _getCategoryIcon(_request?['category'] ?? ''),
                              color: Theme.of(context).colorScheme.primary,
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _request?['category'] ?? 'Service',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  _request?['title'] ?? 'No title',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Customer Details
                      _buildSectionHeader(context, 'Customer Details'),
                      const SizedBox(height: 8),
                      Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                            child: Text(
                              (_request?['user_name'] ?? 'U')[0].toUpperCase(),
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(_request?['user_name'] ?? 'Unknown'),
                          subtitle: Text(_request?['user_phone'] ?? 'No phone'),
                          trailing: IconButton(
                            icon: const Icon(Icons.phone),
                            onPressed: _request?['user_phone'] != null
                                ? () => _makePhoneCall(_request!['user_phone'])
                                : null,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Service Location
                      _buildSectionHeader(context, 'Service Location'),
                      const SizedBox(height: 8),
                      Card(
                        child: ListTile(
                          leading: Icon(
                            Icons.location_on,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: Text(_request?['location_address'] ?? 'No address'),
                          trailing: IconButton(
                            icon: const Icon(Icons.map),
                            onPressed: () => _openMaps(
                              _request?['latitude'] != null
                                  ? double.tryParse(_request!['latitude'].toString())
                                  : null,
                              _request?['longitude'] != null
                                  ? double.tryParse(_request!['longitude'].toString())
                                  : null,
                            ),
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Service Description
                      if (_request?['description'] != null && _request!['description'].toString().isNotEmpty) ...[
                        _buildSectionHeader(context, 'Description'),
                        const SizedBox(height: 8),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              _request!['description'],
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // Scheduled Date
                      if (_request?['scheduled_date'] != null) ...[
                        _buildSectionHeader(context, 'Scheduled Date'),
                        const SizedBox(height: 8),
                        Card(
                          child: ListTile(
                            leading: Icon(
                              Icons.calendar_today,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            title: Text(
                              DateFormat('MMM dd, yyyy HH:mm').format(
                                DateTime.parse(_request!['scheduled_date']),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // Estimated Price
                      if (_request?['estimated_price'] != null) ...[
                        _buildSectionHeader(context, 'Estimated Price'),
                        const SizedBox(height: 8),
                        Card(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Price',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  'LKR ${_request!['estimated_price']}',
                                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],

                      // Action Buttons
                      if (_request?['status'] == 'pending') ...[
                        if (_isUpdating)
                          const Center(child: CircularProgressIndicator())
                        else
                          Row(
                            children: [
                              Expanded(
                                child: CustomButton(
                                  onPressed: () => _updateRequestStatus('accepted'),
                                  text: 'Accept',
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: CustomButton(
                                  onPressed: () => _updateRequestStatus('rejected'),
                                  text: 'Decline',
                                  backgroundColor: Colors.red.shade50,
                                  textColor: Colors.red,
                                ),
                              ),
                            ],
                          ),
                      ],
                      
                      if (_request?['status'] == 'accepted') ...[
                        if (_isUpdating)
                          const Center(child: CircularProgressIndicator())
                        else
                          CustomButton(
                            onPressed: () => _updateRequestStatus('in_progress'),
                            text: 'Start Job',
                          ),
                      ],
                      
                      if (_request?['status'] == 'in_progress') ...[
                        if (_isUpdating)
                          const Center(child: CircularProgressIndicator())
                        else
                          CustomButton(
                            onPressed: () => _updateRequestStatus('completed'),
                            text: 'Complete Job',
                          ),
                      ],
                    ],
                  ),
                ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'accepted':
        return Colors.blue;
      case 'in_progress':
        return Colors.purple;
      case 'completed':
        return Colors.green;
      case 'cancelled':
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
} 