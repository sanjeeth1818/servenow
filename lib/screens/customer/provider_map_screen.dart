import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:flutter_map/flutter_map.dart' as fmap;
import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
import 'package:latlong2/latlong.dart' as latlng;
import 'package:servenow/models/service_provider_model.dart';

class ProviderMapScreen extends StatelessWidget {
  final ServiceProviderModel provider;

  const ProviderMapScreen({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final double lat = provider.latitude!;
    final double lng = provider.longitude!;

    return Scaffold(
      appBar: AppBar(title: Text(provider.name)),
      body: kIsWeb
          ? fmap.FlutterMap(
              options: fmap.MapOptions(
                initialCenter: latlng.LatLng(lat, lng),
                initialZoom: 16,
                interactionOptions: const fmap.InteractionOptions(flags: fmap.InteractiveFlag.all & ~fmap.InteractiveFlag.rotate),
              ),
              children: [
                fmap.TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.servenow.app',
                  // Improve load/cancel as user pans/zooms
                  tileProvider: CancellableNetworkTileProvider(),
                  maxZoom: 19,
                  maxNativeZoom: 19,
                ),
                fmap.MarkerLayer(
                  markers: [
                    fmap.Marker(
                      point: latlng.LatLng(lat, lng),
                      width: 40,
                      height: 40,
                      child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                    ),
                  ],
                ),
              ],
            )
          : gmaps.GoogleMap(
              initialCameraPosition: gmaps.CameraPosition(
                target: gmaps.LatLng(lat, lng),
                zoom: 16,
              ),
              markers: {
                gmaps.Marker(
                  markerId: gmaps.MarkerId('provider_${provider.id}'),
                  position: gmaps.LatLng(lat, lng),
                  infoWindow: gmaps.InfoWindow(title: provider.name, snippet: provider.address ?? ''),
                ),
              },
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
              zoomControlsEnabled: true,
              mapToolbarEnabled: true,
              // Faster static rendering on Android devices
              liteModeEnabled: true,
            ),
    );
  }
}


