import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationService {
  static Future<bool> requestLocationPermission() async {
    final status = await Permission.location.request();
    return status.isGranted;
  }

  static Future<Position?> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return null;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      print('Error getting location: $e');
      return null;
    }
  }

  static double calculateDistance(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    ) / 1000; // Convert to kilometers
  }

  static Future<String?> getAddressFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      // For demo purposes, return a formatted string with coordinates
      // In a production app, you'd use geocoding APIs like:
      // - Google Maps Geocoding API
      // - OpenStreetMap Nominatim
      // - Here Maps Geocoding API
      
      // Try to get a more user-friendly address based on coordinates
      String address = 'Current Location';
      
      // Simple coordinate-based location names for demo
      if (latitude >= 40.7 && latitude <= 40.8 && longitude >= -74.1 && longitude <= -73.9) {
        address = 'New York, NY';
      } else if (latitude >= 34.0 && latitude <= 34.1 && longitude >= -118.3 && longitude <= -118.2) {
        address = 'Los Angeles, CA';
      } else if (latitude >= 41.8 && latitude <= 42.0 && longitude >= -87.8 && longitude <= -87.5) {
        address = 'Chicago, IL';
      } else if (latitude >= 25.7 && latitude <= 25.9 && longitude >= -80.3 && longitude <= -80.1) {
        address = 'Miami, FL';
      } else {
        // Default to formatted coordinates
        address = 'Lat: ${latitude.toStringAsFixed(4)}, Lng: ${longitude.toStringAsFixed(4)}';
      }
      
      return address;
    } catch (e) {
      print('Error getting address: $e');
      return 'Current Location';
    }
  }
}

