import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:servenow/models/user_model.dart';
import 'package:servenow/providers/app_provider.dart';
import 'package:servenow/services/api_service.dart';
import 'package:servenow/services/auth_service.dart';
import 'package:servenow/services/location_service.dart';
import 'package:servenow/widgets/custom_button.dart';
import 'package:servenow/widgets/custom_text_field.dart';
import 'package:servenow/screens/auth/login_screen.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CustomerProfileScreen extends StatefulWidget {
  const CustomerProfileScreen({super.key});

  @override
  State<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends State<CustomerProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  
  double? _latitude;
  double? _longitude;
  bool _isLoading = false;
  bool _isLoadingStats = false;
  Map<String, dynamic>? _stats;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with empty values first
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _addressController = TextEditingController();
    _loadProfile();
    _loadStatistics();
  }

  Future<void> _loadProfile() async {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final userData = appProvider.currentUser;
    
    UserModel? user;
    if (userData is UserModel) {
      user = userData;
    } else if (userData is Map<String, dynamic>) {
      user = UserModel.fromJson(userData);
    } else {
      // Try to load from AuthService
      user = await AuthService.getCurrentUser() as UserModel?;
    }
    
    if (user != null && mounted) {
      final currentUser = user; // Local variable to avoid null safety issues
      setState(() {
        _nameController.text = currentUser.name;
        _phoneController.text = currentUser.phone ?? '';
        _addressController.text = currentUser.address ?? '';
        _latitude = currentUser.latitude;
        _longitude = currentUser.longitude;
      });
    }
  }

  Future<void> _loadStatistics() async {
    setState(() => _isLoadingStats = true);
    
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
        final response = await ApiService.get('users/stats', params: {
          'user_id': user.id.toString(),
          'user_type': 'user',
        });
        
        if (response['success'] == true && mounted) {
          setState(() {
            _stats = response['data'];
          });
        }
      }
    } catch (e) {
      print('Error loading statistics: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoadingStats = false);
      }
    }
  }


  Future<void> _getCurrentLocation() async {
    setState(() => _isLoading = true);
    
    try {
      final hasPermission = await LocationService.requestLocationPermission();
      if (hasPermission) {
    final position = await LocationService.getCurrentLocation();
        if (position != null && mounted) {
          final address = await LocationService.getAddressFromCoordinates(
            position.latitude,
            position.longitude,
          );
          
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
            if (address != null) {
              _addressController.text = address;
            }
      });
          
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location updated successfully')),
      );
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to get location')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
      );
    }
    } finally {
      if (mounted) {
    setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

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
      
      if (user == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User not found')),
          );
        }
        return;
      }

      // Prepare multipart request
      final url = Uri.parse('${ApiService.baseUrl}/users/update_profile.php');
      print('Update Profile URL: $url');
      var request = http.MultipartRequest('POST', url);
      
      request.fields['id'] = user.id.toString();
      request.fields['user_type'] = 'user';
      request.fields['name'] = _nameController.text.trim();
      request.fields['phone'] = _phoneController.text.trim();
      request.fields['address'] = _addressController.text.trim();
      if (_latitude != null) request.fields['latitude'] = _latitude.toString();
      if (_longitude != null) request.fields['longitude'] = _longitude.toString();

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      print('Update Profile Response Status: ${response.statusCode}');
      print('Update Profile Response Body: ${response.body}');
      
      final result = jsonDecode(response.body);

      if (result['success'] == true && mounted) {
      // Update local user data
        final updatedUserData = result['data'];
      final updatedUser = UserModel(
          id: int.parse(updatedUserData['id']?.toString() ?? user.id.toString()),
          name: updatedUserData['name']?.toString() ?? user.name,
          email: updatedUserData['email']?.toString() ?? user.email,
          phone: updatedUserData['phone']?.toString(),
          profileImage: user.profileImage, // Keep existing profile image
          address: updatedUserData['address']?.toString(),
          latitude: updatedUserData['latitude'] != null && updatedUserData['latitude'] != '' 
              ? double.tryParse(updatedUserData['latitude'].toString()) 
              : null,
          longitude: updatedUserData['longitude'] != null && updatedUserData['longitude'] != ''
              ? double.tryParse(updatedUserData['longitude'].toString()) 
              : null,
          isActive: updatedUserData['is_active']?.toString() == '1' || user.isActive,
          createdAt: updatedUserData['created_at'] != null
              ? DateTime.parse(updatedUserData['created_at'].toString())
              : user.createdAt,
      );

      await AuthService.updateStoredUser(updatedUser.toJson());
      appProvider.updateUser(updatedUser);

        setState(() {
          // Update form fields with latest data
          _nameController.text = updatedUser.name;
          _phoneController.text = updatedUser.phone ?? '';
          _addressController.text = updatedUser.address ?? '';
          _latitude = updatedUser.latitude;
          _longitude = updatedUser.longitude;
        });

        // Reload profile to ensure everything is in sync
        await _loadProfile();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Update failed'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showChangePasswordDialog() {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    bool isPasswordVisible = false;
    bool isNewPasswordVisible = false;
    bool isConfirmPasswordVisible = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Change Password'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(
                  controller: currentPasswordController,
                  label: 'Current Password',
                  hint: 'Enter current password',
                  obscureText: !isPasswordVisible,
                  suffixIcon: IconButton(
                    icon: Icon(isPasswordVisible ? Icons.visibility : Icons.visibility_off),
                    onPressed: () {
                      setDialogState(() => isPasswordVisible = !isPasswordVisible);
                    },
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: newPasswordController,
                  label: 'New Password',
                  hint: 'Enter new password (min 6 characters)',
                  obscureText: !isNewPasswordVisible,
                  suffixIcon: IconButton(
                    icon: Icon(isNewPasswordVisible ? Icons.visibility : Icons.visibility_off),
                    onPressed: () {
                      setDialogState(() => isNewPasswordVisible = !isNewPasswordVisible);
                    },
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: confirmPasswordController,
                  label: 'Confirm New Password',
                  hint: 'Confirm new password',
                  obscureText: !isConfirmPasswordVisible,
                  suffixIcon: IconButton(
                    icon: Icon(isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off),
                    onPressed: () {
                      setDialogState(() => isConfirmPasswordVisible = !isConfirmPasswordVisible);
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (newPasswordController.text.length < 6) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Password must be at least 6 characters')),
                  );
                  return;
                }
                
                if (newPasswordController.text != confirmPasswordController.text) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Passwords do not match')),
                  );
                  return;
                }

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
                
                if (user == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('User not found')),
                  );
                  return;
                }

                final response = await ApiService.post('users/change_password', {
                  'id': user.id,
                  'user_type': 'user',
                  'current_password': currentPasswordController.text,
                  'new_password': newPasswordController.text,
                });

                Navigator.pop(context);

                if (response['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Password changed successfully'),
                      backgroundColor: Colors.green,
                    ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(response['message'] ?? 'Failed to change password'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: const Text('Change Password'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  UserModel? _getUserModel(dynamic userData) {
    if (userData is UserModel) {
      return userData;
    } else if (userData is Map<String, dynamic>) {
      return UserModel.fromJson(userData);
    }
    return null;
  }


  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final user = _getUserModel(appProvider.currentUser);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.lock_outline),
            onPressed: _showChangePasswordDialog,
            tooltip: 'Change Password',
          ),
        ],
      ),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Profile Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Theme.of(context).colorScheme.primary,
                          Theme.of(context).colorScheme.primary.withOpacity(0.7),
                        ],
                      ),
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.white,
                          child: Text(
                            user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                            style: TextStyle(
                              fontSize: 32,
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.email,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Statistics Cards
                  if (_stats != null) ...[
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 2,
                        children: [
                          _buildStatCard(
                            'Total Requests',
                            _stats!['total_requests']?.toString() ?? '0',
                            Icons.assignment,
                            Colors.blue,
                          ),
                          _buildStatCard(
                            'Completed',
                            _stats!['completed_requests']?.toString() ?? '0',
                            Icons.check_circle,
                            Colors.green,
                          ),
                          _buildStatCard(
                            'Pending',
                            _stats!['pending_requests']?.toString() ?? '0',
                            Icons.pending,
                            Colors.orange,
                          ),
                          _buildStatCard(
                            'Total Spent',
                            'LKR ${(_stats!['total_spent'] ?? 0).toStringAsFixed(0)}',
                            Icons.payments,
                            Colors.purple,
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Profile Form
                  Padding(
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
                            prefixIcon: const Icon(Icons.person),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _phoneController,
                label: 'Phone Number',
                hint: 'Enter your phone number',
                keyboardType: TextInputType.phone,
                            prefixIcon: const Icon(Icons.phone),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please enter your phone number';
                  }
                              final digitsOnly = value!.replaceAll(RegExp(r'[^\d]'), '');
                              if (digitsOnly.length != 10) {
                                return 'Phone number must be exactly 10 digits';
                              }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _addressController,
                label: 'Address',
                hint: 'Enter your address',
                maxLines: 3,
                            prefixIcon: const Icon(Icons.location_on),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please enter your address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                    child: Text(
                      _latitude != null && _longitude != null
                                        ? 'Lat: ${_latitude!.toStringAsFixed(4)}\nLng: ${_longitude!.toStringAsFixed(4)}'
                                        : 'Location not set',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton.icon(
                    onPressed: _isLoading ? null : _getCurrentLocation,
                                icon: _isLoading
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : const Icon(Icons.my_location),
                                label: const Text('Get Location'),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              CustomButton(
                onPressed: _isLoading ? () {} : _updateProfile,
                text: 'Update Profile',
                isLoading: _isLoading,
                          ),
                          const SizedBox(height: 16),
                          TextButton.icon(
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Logout'),
                                  content: const Text('Are you sure you want to logout?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: const Text('Cancel'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () => Navigator.pop(context, true),
                                      child: const Text('Logout'),
                                    ),
                                  ],
                                ),
                              );
                              
                              if (confirm == true) {
                                await appProvider.logout();
                                if (mounted) {
                                  Navigator.of(context).pushAndRemoveUntil(
                                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                                    (route) => false,
                                  );
                                }
                              }
                            },
                            icon: const Icon(Icons.logout),
                            label: const Text('Logout'),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
              ),
            ],
          ),
            ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
