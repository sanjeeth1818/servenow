import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:servenow/providers/app_provider.dart';
import 'package:servenow/services/auth_service.dart';
import 'package:servenow/screens/customer/customer_home_screen.dart';
import 'package:servenow/screens/provider/provider_home_screen.dart';
import 'package:servenow/widgets/custom_button.dart';
import 'package:servenow/widgets/custom_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();
  
  // Login controllers
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  String _loginRole = 'user';
  
  // Register controllers
  final _registerNameController = TextEditingController();
  final _registerEmailController = TextEditingController();
  final _registerPasswordController = TextEditingController();
  final _registerConfirmPasswordController = TextEditingController();
  final _registerPhoneController = TextEditingController();
  String _registerRole = 'user';
  
  // Provider-specific fields
  String _selectedCategory = 'Mechanic';
  final _experienceController = TextEditingController();
  final _skillsController = TextEditingController();
  final _hourlyRateController = TextEditingController();
  
  // Password visibility states
  bool _isLoginPasswordVisible = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  
  final List<String> _serviceCategories = [
    'Mechanic',
    'Plumber',
    'Electrician',
    'Cleaner',
    'Carpenter',
    'Pest Control',
    'Gardener',
    'Painter',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _registerNameController.dispose();
    _registerEmailController.dispose();
    _registerPasswordController.dispose();
    _registerConfirmPasswordController.dispose();
    _registerPhoneController.dispose();
    _experienceController.dispose();
    _skillsController.dispose();
    _hourlyRateController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_loginFormKey.currentState?.validate() ?? false) {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      appProvider.setLoading(true);

      final response = await AuthService.login(
        email: _loginEmailController.text.trim(),
        password: _loginPasswordController.text,
        userType: _loginRole,
      );

      appProvider.setLoading(false);

      if (response['success'] == true) {
        await appProvider.loadUser();
        
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => _loginRole == 'user'
                  ? const CustomerHomeScreen()
                  : const ProviderHomeScreen(),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['message'] ?? 'Login failed'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _handleSignUp() async {
    if (_registerFormKey.currentState?.validate() ?? false) {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      appProvider.setLoading(true);

      final Map<String, dynamic> registerData = {
        'name': _registerNameController.text.trim(),
        'email': _registerEmailController.text.trim(),
        'password': _registerPasswordController.text,
        'userType': _registerRole,
        'phone': _registerPhoneController.text.trim(),
      };

      // Add provider-specific fields
      if (_registerRole == 'provider') {
        registerData['serviceCategory'] = _selectedCategory;
        registerData['experienceYears'] = int.tryParse(_experienceController.text) ?? 0;
        registerData['skills'] = _skillsController.text.trim();
        registerData['hourlyRate'] = double.tryParse(_hourlyRateController.text) ?? 0;
      }

      final response = await AuthService.register(
        name: registerData['name'],
        email: registerData['email'],
        password: registerData['password'],
        userType: registerData['userType'],
        phone: registerData['phone'],
        serviceCategory: registerData['serviceCategory'],
        experienceYears: registerData['experienceYears'],
        skills: registerData['skills'],
        hourlyRate: registerData['hourlyRate'],
      );

      appProvider.setLoading(false);

      if (response['success'] == true) {
        if (mounted) {
          // Show message from API, which includes approval notice for providers
          final message = response['message'] ?? 'Registration successful! Please login.';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 5), // Longer duration for important message
            ),
          );
          // Clear register form
          _registerNameController.clear();
          _registerEmailController.clear();
          _registerPasswordController.clear();
          _registerConfirmPasswordController.clear();
          _registerPhoneController.clear();
          _experienceController.clear();
          _skillsController.clear();
          _hourlyRateController.clear();
          
          _tabController.animateTo(0);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['message'] ?? 'Registration failed'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),
                Text(
                  'Welcome to ServNow',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Sign in to continue',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onBackground.withOpacity(0.7),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                TabBar(
                  controller: _tabController,
                  tabs: const [
                    Tab(text: 'Login'),
                    Tab(text: 'Sign Up'),
                  ],
                  labelColor: Theme.of(context).colorScheme.primary,
                  unselectedLabelColor: Theme.of(context).colorScheme.onBackground.withOpacity(0.5),
                  indicatorColor: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 500,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // Login Tab
                      Form(
                        key: _loginFormKey,
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              CustomTextField(
                                controller: _loginEmailController,
                                label: 'Email',
                                hint: 'Enter your email',
                                keyboardType: TextInputType.emailAddress,
                                validator: (value) {
                                  if (value?.isEmpty ?? true) {
                                    return 'Please enter your email';
                                  }
                                  if (!value!.contains('@')) {
                                    return 'Please enter a valid email';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              StatefulBuilder(
                                builder: (context, setState) {
                                  return CustomTextField(
                                    controller: _loginPasswordController,
                                    label: 'Password',
                                    hint: 'Enter your password',
                                    obscureText: _isLoginPasswordVisible == false,
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _isLoginPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _isLoginPasswordVisible = !_isLoginPasswordVisible;
                                        });
                                      },
                                    ),
                                    validator: (value) {
                                      if (value?.isEmpty ?? true) {
                                        return 'Please enter your password';
                                      }
                                      return null;
                                    },
                                  );
                                },
                              ),
                              const SizedBox(height: 16),
                              DropdownButtonFormField<String>(
                                value: _loginRole,
                                decoration: InputDecoration(
                                  labelText: 'Login As',
                                  prefixIcon: const Icon(Icons.person_outline),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'user',
                                    child: Text('Customer'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'provider',
                                    child: Text('Service Provider'),
                                  ),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    _loginRole = value!;
                                  });
                                },
                              ),
                              const SizedBox(height: 24),
                              Consumer<AppProvider>(
                                builder: (context, appProvider, child) {
                                  return appProvider.isLoading
                                      ? const CircularProgressIndicator()
                                      : CustomButton(
                                          onPressed: _handleLogin,
                                          text: 'Login',
                                        );
                                },
                              ),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                      // Sign Up Tab
                      Form(
                        key: _registerFormKey,
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              // Role Selection First
                              DropdownButtonFormField<String>(
                                value: _registerRole,
                                decoration: InputDecoration(
                                  labelText: 'Register As',
                                  prefixIcon: const Icon(Icons.person_add),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'user',
                                    child: Text('Customer'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'provider',
                                    child: Text('Service Provider'),
                                  ),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    _registerRole = value!;
                                  });
                                },
                              ),
                              const SizedBox(height: 16),
                              
                              // Common Fields
                              CustomTextField(
                                controller: _registerNameController,
                                label: 'Full Name',
                                hint: 'Enter your full name',
                                validator: (value) {
                                  if (value?.isEmpty ?? true) {
                                    return 'Please enter your name';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              CustomTextField(
                                controller: _registerEmailController,
                                label: 'Email',
                                hint: 'Enter your email',
                                keyboardType: TextInputType.emailAddress,
                                validator: (value) {
                                  if (value?.isEmpty ?? true) {
                                    return 'Please enter your email';
                                  }
                                  if (!value!.contains('@')) {
                                    return 'Please enter a valid email';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              CustomTextField(
                                controller: _registerPhoneController,
                                label: 'Phone Number',
                                hint: 'Enter your 10-digit phone number',
                                keyboardType: TextInputType.phone,
                                validator: (value) {
                                  if (value?.isEmpty ?? true) {
                                    return 'Please enter your phone number';
                                  }
                                  // Remove any non-digit characters for validation
                                  final digitsOnly = value!.replaceAll(RegExp(r'[^\d]'), '');
                                  if (digitsOnly.length != 10) {
                                    return 'Phone number must be exactly 10 digits';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              StatefulBuilder(
                                builder: (context, setState) {
                                  return CustomTextField(
                                    controller: _registerPasswordController,
                                    label: 'Password',
                                    hint: 'Enter your password (min 6 characters)',
                                    obscureText: _isPasswordVisible == false,
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _isPasswordVisible = !_isPasswordVisible;
                                        });
                                      },
                                    ),
                                    validator: (value) {
                                      if (value?.isEmpty ?? true) {
                                        return 'Please enter your password';
                                      }
                                      if (value!.length < 6) {
                                        return 'Password must be at least 6 characters';
                                      }
                                      return null;
                                    },
                                  );
                                },
                              ),
                              const SizedBox(height: 16),
                              StatefulBuilder(
                                builder: (context, setState) {
                                  return CustomTextField(
                                    controller: _registerConfirmPasswordController,
                                    label: 'Confirm Password',
                                    hint: 'Confirm your password',
                                    obscureText: _isConfirmPasswordVisible == false,
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                                        });
                                      },
                                    ),
                                    validator: (value) {
                                      if (value?.isEmpty ?? true) {
                                        return 'Please confirm your password';
                                      }
                                      if (value != _registerPasswordController.text) {
                                        return 'Passwords do not match';
                                      }
                                      return null;
                                    },
                                  );
                                },
                              ),
                              
                              // Provider-specific fields
                              if (_registerRole == 'provider') ...[
                                const SizedBox(height: 24),
                                Divider(color: Theme.of(context).colorScheme.primary),
                                const SizedBox(height: 8),
                                Text(
                                  'Service Provider Details',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                DropdownButtonFormField<String>(
                                  value: _selectedCategory,
                                  decoration: InputDecoration(
                                    labelText: 'Service Category',
                                    prefixIcon: const Icon(Icons.build),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  items: _serviceCategories
                                      .map((category) => DropdownMenuItem(
                                            value: category,
                                            child: Text(category),
                                          ))
                                      .toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedCategory = value!;
                                    });
                                  },
                                  validator: (value) {
                                    if (value?.isEmpty ?? true) {
                                      return 'Please select a category';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                CustomTextField(
                                  controller: _experienceController,
                                  label: 'Years of Experience',
                                  hint: 'e.g., 5',
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value?.isEmpty ?? true) {
                                      return 'Please enter your experience';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                CustomTextField(
                                  controller: _skillsController,
                                  label: 'Skills',
                                  hint: 'e.g., Car repair, Engine diagnostics',
                                  maxLines: 2,
                                  validator: (value) {
                                    if (value?.isEmpty ?? true) {
                                      return 'Please enter your skills';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                CustomTextField(
                                  controller: _hourlyRateController,
                                  label: 'Hourly Rate (LKR)',
                                  hint: 'e.g., 5000',
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value?.isEmpty ?? true) {
                                      return 'Please enter your hourly rate';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                              
                              const SizedBox(height: 24),
                              Consumer<AppProvider>(
                                builder: (context, appProvider, child) {
                                  return appProvider.isLoading
                                      ? const CircularProgressIndicator()
                                      : CustomButton(
                                          onPressed: _handleSignUp,
                                          text: 'Sign Up',
                                        );
                                },
                              ),
                              const SizedBox(height: 20),
                            ],
                          ),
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
} 