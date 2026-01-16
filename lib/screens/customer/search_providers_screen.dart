import 'package:flutter/material.dart';
import 'package:servenow/models/service_provider_model.dart';
import 'package:servenow/services/api_service.dart';
import 'package:servenow/screens/customer/provider_map_screen.dart';
import 'package:servenow/services/location_service.dart';
import 'package:shimmer/shimmer.dart';

class SearchProvidersScreen extends StatefulWidget {
  final int? categoryId;
  final String? categoryName;
  final String? searchQuery;

  const SearchProvidersScreen({
    super.key,
    this.categoryId,
    this.categoryName,
    this.searchQuery,
  });

  @override
  State<SearchProvidersScreen> createState() => _SearchProvidersScreenState();
}

class _SearchProvidersScreenState extends State<SearchProvidersScreen> {
  List<ServiceProviderModel> _providers = [];
  bool _isLoading = false;
  double? _userLat;
  double? _userLng;

  @override
  void initState() {
    super.initState();
    _getUserLocation();
    _searchProviders();
  }

  Future<void> _getUserLocation() async {
    final position = await LocationService.getCurrentLocation();
    if (position != null) {
      setState(() {
        _userLat = position.latitude;
        _userLng = position.longitude;
      });
      _searchProviders(); // Refresh with location
    }
  }

  Future<void> _searchProviders() async {
    setState(() => _isLoading = true);

    // First try with location if available
    Map<String, String> paramsWithLocation = <String, String>{
      if (widget.categoryName != null) 'category': widget.categoryName!,
      if (widget.searchQuery != null) 'search': widget.searchQuery!,
      if (_userLat != null) 'lat': _userLat.toString(),
      if (_userLng != null) 'lng': _userLng.toString(),
      'radius': '50',
    };

    // Params without location as fallback
    Map<String, String> paramsWithoutLocation = <String, String>{
      if (widget.categoryName != null) 'category': widget.categoryName!,
      if (widget.searchQuery != null) 'search': widget.searchQuery!,
    };

    // Decide which params to use first
    final bool hasLocation = _userLat != null && _userLng != null;
    final firstParams = hasLocation ? paramsWithLocation : paramsWithoutLocation;
    final response = await ApiService.get('providers/search', params: firstParams);

    List providers = [];
    if (response['success'] == true) {
      providers = (response['data'] as List);
    }

    // If we used location and got nothing, try again without location to avoid empty flicker
    if (hasLocation && providers.isEmpty) {
      final fallback = await ApiService.get('providers/search', params: paramsWithoutLocation);
      if (fallback['success'] == true) {
        providers = (fallback['data'] as List);
      }
    }

    setState(() {
      _isLoading = false;
      _providers = providers.map((json) => ServiceProviderModel.fromJson(json)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName != null 
            ? '${widget.categoryName}s Near You' 
            : 'Search Providers'),
      ),
      body: _isLoading && _providers.isEmpty
          ? _buildLoadingShimmer()
          : _providers.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No providers found',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Try adjusting your search or location',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _providers.length,
                  itemBuilder: (context, index) {
                    return _buildProviderCard(_providers[index]);
                  },
                ),
    );
  }

  Widget _buildProviderCard(ServiceProviderModel provider) {
    return InkWell(
      onTap: () {
        if (provider.latitude != null && provider.longitude != null) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ProviderMapScreen(provider: provider),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location not available for this provider')),
          );
        }
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  child: Text(
                    provider.name[0].toUpperCase(),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              provider.name,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (provider.isVerified)
                            Icon(
                              Icons.verified,
                              color: Colors.blue,
                              size: 20,
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.amber, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            '${provider.rating.toStringAsFixed(1)} (${provider.totalJobs} jobs)',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      if (provider.distance != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              '${provider.distance!.toStringAsFixed(1)} km away',
                              style: TextStyle(color: Colors.grey[600], fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (provider.description != null) ...[
              const SizedBox(height: 12),
              Text(
                provider.description!,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Chip(
                  label: Text('${provider.experienceYears} years exp'),
                  backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  labelStyle: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 8),
                if (provider.hourlyRate != null)
                  Chip(
                    label: Text('LKR ${provider.hourlyRate!.toStringAsFixed(0)}/hr'),
                    backgroundColor: Theme.of(context).colorScheme.secondary.withOpacity(0.1),
                    labelStyle: TextStyle(
                      color: Theme.of(context).colorScheme.secondary,
                      fontSize: 12,
                    ),
                  ),
                const Spacer(),
                if (provider.isAvailable)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Available',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Container(
              height: 150,
              padding: const EdgeInsets.all(16),
            ),
          ),
        );
      },
    );
  }
}

