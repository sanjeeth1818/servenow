import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:servenow/widgets/custom_button.dart';
import 'package:servenow/widgets/custom_text_field.dart';
import 'package:servenow/services/api_service.dart';
import 'package:servenow/services/location_service.dart';
import 'package:servenow/providers/app_provider.dart';
import 'package:servenow/models/user_model.dart';
import 'package:servenow/models/service_provider_model.dart';

class ServiceRequestScreen extends StatefulWidget {
  final String? preSelectedCategory;
  
  const ServiceRequestScreen({super.key, this.preSelectedCategory});

  @override
  State<ServiceRequestScreen> createState() => _ServiceRequestScreenState();
}

class _ServiceRequestScreenState extends State<ServiceRequestScreen> {
  int _currentStep = 0;
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _estimatedPriceController = TextEditingController();
  String _selectedServiceType = '';
  bool _useCurrentLocation = true;
  bool _isSubmitting = false;
  double? _currentLat;
  double? _currentLng;
  String? _currentAddress;
  double? _averageHourlyRate;
  bool _isLoadingProviders = false;

  final List<Map<String, dynamic>> _serviceTypes = [
    {'icon': Icons.car_repair, 'label': 'Mechanic'},
    {'icon': Icons.plumbing, 'label': 'Plumber'},
    {'icon': Icons.electric_bolt, 'label': 'Electrician'},
    {'icon': Icons.cleaning_services, 'label': 'Cleaner'},
    {'icon': Icons.carpenter, 'label': 'Carpenter'},
    {'icon': Icons.pest_control, 'label': 'Pest Control'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.preSelectedCategory != null) {
      _selectedServiceType = widget.preSelectedCategory!;
    }
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _estimatedPriceController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    final position = await LocationService.getCurrentLocation();
    if (position != null) {
      setState(() {
        _currentLat = position.latitude;
        _currentLng = position.longitude;
      });
      
      // Get address from coordinates
      final address = await LocationService.getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (address != null) {
        setState(() {
          _currentAddress = address;
          _locationController.text = address;
        });
      }
    }
  }

  Future<void> _getAverageHourlyRate() async {
    if (_selectedServiceType.isEmpty) return;
    
    setState(() {
      _isLoadingProviders = true;
    });

    try {
      final response = await ApiService.get('providers/search', params: {
        'category': _selectedServiceType,
        'radius': '50'
      });

      if (response['success'] == true && response['data'] != null) {
        final providers = response['data'] as List;
        if (providers.isNotEmpty) {
          double totalRate = 0;
          int count = 0;
          
          for (var provider in providers) {
            if (provider['hourly_rate'] != null) {
              totalRate += double.tryParse(provider['hourly_rate'].toString()) ?? 0;
              count++;
            }
          }
          
          if (count > 0) {
            setState(() {
              _averageHourlyRate = totalRate / count;
              // Set default estimated price based on average rate (2-4 hours)
              _estimatedPriceController.text = ((_averageHourlyRate ?? 0) * 3).toStringAsFixed(0);
            });
          }
        }
      }
    } catch (e) {
      print('Error getting average hourly rate: $e');
    } finally {
      setState(() {
        _isLoadingProviders = false;
      });
    }
  }

  void _nextStep() {
    if (_currentStep < 3) {
      setState(() {
        _currentStep++;
      });
      
      // When moving to pricing step (step 3), get average hourly rate
      if (_currentStep == 3) {
        _getAverageHourlyRate();
      }
    } else {
      _submitRequest();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  Future<void> _submitRequest() async {
    // Validate inputs
    if (_selectedServiceType.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a service type')),
      );
      return;
    }

    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a service title')),
      );
      return;
    }

    if (!_useCurrentLocation && _locationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a location')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      final user = appProvider.user;

      if (user == null) {
        throw Exception('User not found');
      }

      // Handle both UserModel objects and JSON maps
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

      final response = await ApiService.post('requests/create', {
        'user_id': userId,
        'category': _selectedServiceType,
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'location_address': _useCurrentLocation 
            ? (_currentAddress ?? 'Current Location') 
            : _locationController.text.trim(),
        'latitude': _currentLat,
        'longitude': _currentLng,
        'estimated_price': double.tryParse(_estimatedPriceController.text.trim()) ?? 0,
      });

      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });

        if (response['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Service request created successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop(true); // Return true to indicate success
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['message'] ?? 'Failed to create request'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Request Service'),
      ),
      body: Stepper(
        currentStep: _currentStep,
        onStepContinue: _nextStep,
        onStepCancel: _previousStep,
        steps: [
          Step(
            title: const Text('Service Type'),
            content: Column(
              children: [
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1,
                  ),
                  itemCount: _serviceTypes.length,
                  itemBuilder: (context, index) {
                    final service = _serviceTypes[index];
                    final isSelected = _selectedServiceType == service['label'];
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedServiceType = service['label'];
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                              : Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Colors.transparent,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              service['icon'],
                              size: 32,
                              color: isSelected
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).colorScheme.onSurface,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              service['label'],
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            isActive: _currentStep >= 0,
          ),
          Step(
            title: const Text('Details'),
            content: Column(
              children: [
                CustomTextField(
                  controller: _titleController,
                  label: 'Service Title',
                  hint: 'e.g., Fix broken pipe',
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _descriptionController,
                  label: 'Description',
                  hint: 'Describe the issue in detail...',
                  maxLines: 3,
                ),
              ],
            ),
            isActive: _currentStep >= 1,
          ),
          Step(
            title: const Text('Location'),
            content: Column(
              children: [
                Row(
                  children: [
                    Checkbox(
                      value: _useCurrentLocation,
                      onChanged: (value) {
                        setState(() {
                          _useCurrentLocation = value ?? false;
                          if (value == true && _currentAddress != null) {
                            _locationController.text = _currentAddress!;
                          }
                        });
                      },
                    ),
                    const Expanded(
                      child: Text('Use current location'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _locationController,
                  label: 'Service Location',
                  hint: 'Enter your address',
                  enabled: !_useCurrentLocation,
                ),
                if (_currentAddress != null && _useCurrentLocation) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Current: $_currentAddress',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ],
            ),
            isActive: _currentStep >= 2,
          ),
          Step(
            title: const Text('Pricing'),
            content: Column(
              children: [
                if (_isLoadingProviders) ...[
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Loading pricing information...',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ] else ...[
                  // Show average hourly rate if available
                  if (_averageHourlyRate != null) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Pricing Information',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Average hourly rate:'),
                              Text(
                                'LKR ${_averageHourlyRate!.toStringAsFixed(0)}/hr',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Typical jobs take 2-4 hours',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                  
                  CustomTextField(
                    controller: _estimatedPriceController,
                    label: 'Your Budget (LKR)',
                    hint: 'Enter your estimated budget',
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Please enter your budget';
                      }
                      final price = double.tryParse(value!);
                      if (price == null || price <= 0) {
                        return 'Please enter a valid amount';
                      }
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 16),
                  
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.payment,
                              color: Colors.blue.shade700,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Payment Information',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '• Payment is made after service completion\n• You can pay in cash or digital payment\n• Final price may vary based on actual work required',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.blue.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            isActive: _currentStep >= 3,
          ),
        ],
        controlsBuilder: (context, details) {
          return Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(
              children: [
                if (_currentStep > 0)
                  Expanded(
                    child: CustomButton(
                      onPressed: _isSubmitting ? null : _previousStep,
                      text: 'Back',
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      textColor: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                if (_currentStep > 0) const SizedBox(width: 16),
                Expanded(
                  child: _isSubmitting
                      ? const Center(child: CircularProgressIndicator())
                      : CustomButton(
                          onPressed: _nextStep,
                          text: _currentStep == 2 ? 'Submit Request' : 'Next',
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
} 