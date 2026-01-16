import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:servenow/models/user_model.dart';
import 'package:servenow/providers/app_provider.dart';
import 'package:servenow/services/api_service.dart';
import 'package:servenow/services/location_service.dart';
import 'package:servenow/widgets/custom_button.dart';
import 'package:servenow/widgets/custom_text_field.dart';

class CreateRequestScreen extends StatefulWidget {
  final String category;

  const CreateRequestScreen({
    super.key,
    required this.category,
  });

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _priceController = TextEditingController();
  DateTime? _scheduledDate;
  double? _latitude;
  double? _longitude;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _priceController.dispose();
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
        const SnackBar(content: Text('Location captured')),
      );
    }
    setState(() => _isLoading = false);
  }

  Future<void> _selectDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(hours: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (date != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (time != null) {
        setState(() {
          _scheduledDate = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    if (_latitude == null || _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please set your location')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final user = appProvider.currentUser as UserModel;

    final response = await ApiService.post('requests/create.php', {
      'user_id': user.id,
      'category': widget.category,
      'title': _titleController.text,
      'description': _descriptionController.text,
      'location_address': _addressController.text,
      'latitude': _latitude,
      'longitude': _longitude,
      'scheduled_date': _scheduledDate?.toIso8601String(),
      'estimated_price': double.tryParse(_priceController.text) ?? 0,
    });

    setState(() => _isLoading = false);

    if (response['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request created successfully!')),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response['message'] ?? 'Failed to create request')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Request ${widget.category}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                controller: _titleController,
                label: 'Title',
                hint: 'Brief description of the issue',
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Please enter a title';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _descriptionController,
                label: 'Description',
                hint: 'Detailed description of what you need',
                maxLines: 5,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Please enter description';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _addressController,
                label: 'Service Location',
                hint: 'Where do you need the service?',
                maxLines: 2,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Please enter location';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _latitude != null && _longitude != null
                          ? '✓ Location captured'
                          : '⚠ Location not set',
                      style: TextStyle(
                        color: _latitude != null ? Colors.green : Colors.red,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _getCurrentLocation,
                    icon: const Icon(Icons.my_location),
                    label: const Text('Get Location'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today),
                title: const Text('Schedule Date & Time'),
                subtitle: Text(
                  _scheduledDate != null
                      ? '${_scheduledDate!.day}/${_scheduledDate!.month}/${_scheduledDate!.year} ${_scheduledDate!.hour}:${_scheduledDate!.minute.toString().padLeft(2, '0')}'
                      : 'Not scheduled',
                ),
                trailing: TextButton(
                  onPressed: _selectDateTime,
                  child: const Text('Select'),
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _priceController,
                label: 'Estimated Budget (LKR)',
                hint: 'Your budget for this service',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 32),
              CustomButton(
                onPressed: _isLoading ? () {} : _submitRequest,
                text: 'Submit Request',
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

