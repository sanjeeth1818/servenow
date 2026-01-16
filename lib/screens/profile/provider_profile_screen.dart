import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:servenow/models/service_provider_model.dart';
import 'package:servenow/providers/app_provider.dart';
import 'package:servenow/services/api_service.dart';
import 'package:servenow/services/auth_service.dart';
import 'package:servenow/services/location_service.dart';
import 'package:servenow/widgets/custom_button.dart';
import 'package:servenow/widgets/custom_text_field.dart';

class ProviderProfileScreen extends StatefulWidget {
  const ProviderProfileScreen({super.key});

  @override
  State<ProviderProfileScreen> createState() => _ProviderProfileScreenState();
}

class _ProviderProfileScreenState extends State<ProviderProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _skillsController;
  late TextEditingController _descriptionController;
  late TextEditingController _hourlyRateController;
  late TextEditingController _experienceController;
  String _selectedCategory = 'Mechanic';
  bool _isAvailable = true;
  double? _latitude;
  double? _longitude;
  bool _isLoading = false;

  final List<String> _categories = [
    'Mechanic',
    'Plumber',
    'Electrician',
    'Cleaner',
    'Carpenter',
    'Pest Control',
    'Gardener',
    'Painter'
  ];

  @override
  void initState() {
    super.initState();
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final provider = appProvider.currentUser as ServiceProviderModel;
    
    _nameController = TextEditingController(text: provider.name);
    _phoneController = TextEditingController(text: provider.phone ?? '');
    _addressController = TextEditingController(text: provider.address ?? '');
    _skillsController = TextEditingController(text: provider.skills ?? '');
    _descriptionController = TextEditingController(text: provider.description ?? '');
    _hourlyRateController = TextEditingController(text: provider.hourlyRate?.toString() ?? '');
    _experienceController = TextEditingController(text: provider.experienceYears.toString());
    _selectedCategory = provider.serviceCategory;
    _isAvailable = provider.isAvailable;
    _latitude = provider.latitude;
    _longitude = provider.longitude;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _skillsController.dispose();
    _descriptionController.dispose();
    _hourlyRateController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoading = true);
    final position = await LocationService.getCurrentLocation();
    if (position != null) {
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location updated successfully')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to get location')),
      );
    }
    setState(() => _isLoading = false);
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final provider = appProvider.currentUser as ServiceProviderModel;

    final response = await ApiService.put('users/profile.php', {
      'id': provider.id,
      'user_type': 'provider',
      'name': _nameController.text,
      'phone': _phoneController.text,
      'address': _addressController.text,
      'latitude': _latitude,
      'longitude': _longitude,
      'service_category': _selectedCategory,
      'experience_years': int.tryParse(_experienceController.text) ?? 0,
      'skills': _skillsController.text,
      'description': _descriptionController.text,
      'hourly_rate': double.tryParse(_hourlyRateController.text) ?? 0,
      'is_available': _isAvailable ? 1 : 0,
    });

    setState(() => _isLoading = false);

    if (response['success'] == true) {
      // Update local provider data
      final updatedProvider = ServiceProviderModel(
        id: provider.id,
        name: _nameController.text,
        email: provider.email,
        phone: _phoneController.text,
        address: _addressController.text,
        latitude: _latitude,
        longitude: _longitude,
        serviceCategory: _selectedCategory,
        experienceYears: int.tryParse(_experienceController.text) ?? 0,
        skills: _skillsController.text,
        description: _descriptionController.text,
        hourlyRate: double.tryParse(_hourlyRateController.text),
        isVerified: provider.isVerified,
        isActive: provider.isActive,
        isAvailable: _isAvailable,
        rating: provider.rating,
        totalJobs: provider.totalJobs,
        createdAt: provider.createdAt,
      );

      await AuthService.updateStoredUser(updatedProvider.toJson());
      appProvider.updateUser(updatedProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response['message'] ?? 'Update failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                controller: _nameController,
                label: 'Full Name',
                hint: 'Enter your full name',
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Please enter your name';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _phoneController,
                label: 'Phone Number',
                hint: 'Enter your phone number',
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Please enter your phone number';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _addressController,
                label: 'Address',
                hint: 'Enter your address',
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: InputDecoration(
                  labelText: 'Service Category',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _categories.map((category) => DropdownMenuItem(
                  value: category,
                  child: Text(category),
                )).toList(),
                onChanged: (value) {
                  setState(() => _selectedCategory = value!);
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _experienceController,
                label: 'Years of Experience',
                hint: 'Enter years of experience',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _hourlyRateController,
                label: 'Hourly Rate (LKR)',
                hint: 'Enter hourly rate',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _skillsController,
                label: 'Skills',
                hint: 'e.g., Car repair, Engine diagnostics',
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _descriptionController,
                label: 'Description',
                hint: 'Tell customers about yourself',
                maxLines: 4,
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Available for Work'),
                subtitle: Text(_isAvailable ? 'You will receive service requests' : 'You won\'t receive requests'),
                value: _isAvailable,
                onChanged: (value) {
                  setState(() => _isAvailable = value);
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _latitude != null && _longitude != null
                          ? 'Location: ${_latitude!.toStringAsFixed(4)}, ${_longitude!.toStringAsFixed(4)}'
                          : 'No location set',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  IconButton(
                    onPressed: _isLoading ? null : _getCurrentLocation,
                    icon: const Icon(Icons.my_location),
                    tooltip: 'Get current location',
                  ),
                ],
              ),
              const SizedBox(height: 32),
              CustomButton(
                onPressed: _isLoading ? () {} : _updateProfile,
                text: 'Update Profile',
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

