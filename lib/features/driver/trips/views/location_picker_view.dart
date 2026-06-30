
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:fayouma/core/resources/app_colors.dart';

import '../../../../l10n/app_localizations.dart';

class LocationPickerView extends StatefulWidget {
  final String title;
  final LatLng? initialLocation;
  const LocationPickerView({super.key, required this.title, this.initialLocation});

  @override
  State<LocationPickerView> createState() => _LocationPickerViewState();
}

class _LocationPickerViewState extends State<LocationPickerView> {
  LatLng? _selectedLocation;
  String _address = '';
  GoogleMapController? _mapController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialLocation != null) {
      _selectedLocation = widget.initialLocation;
      _updateLocation(_selectedLocation!);
    } else {
      _determinePosition();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return;
    }

    Position position = await Geolocator.getCurrentPosition();
    LatLng currentLatLng = LatLng(position.latitude, position.longitude);

    _mapController?.animateCamera(CameraUpdate.newLatLngZoom(currentLatLng, 15));
    _updateLocation(currentLatLng);
  }

  Future<void> _updateLocation(LatLng latLng) async {
    setState(() {
      _selectedLocation = latLng;
    });

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(latLng.latitude, latLng.longitude);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        setState(() {
          _address = '${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}';
        });
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> _searchLocation() async {
    if (_searchController.text.isEmpty) return;
    try {
      List<Location> locations = await locationFromAddress(_searchController.text);
      if (locations.isNotEmpty) {
        LatLng latLng = LatLng(locations[0].latitude, locations[0].longitude);
        _mapController?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 15));
        _updateLocation(latLng);
      }
    } catch (e) {
      if (mounted) {
        final language = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(language.location_not_found)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          if (_selectedLocation != null)
            TextButton(
              onPressed: () {
                Navigator.pop(context, {
                  'location': _selectedLocation,
                  'address': _address.isEmpty ? language.other : _address,
                });
              },
              child: Text(language.confirm, style: const TextStyle(color: AppColors.primaryColor)),
            ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: widget.initialLocation ?? const LatLng(30.0444, 31.2357), // Default to initial or Cairo
              zoom: 12,
            ),
            onMapCreated: (controller) {
              _mapController = controller;
              if (widget.initialLocation != null) {
                _mapController?.animateCamera(CameraUpdate.newLatLngZoom(widget.initialLocation!, 15));
              }
            },
            onTap: _updateLocation,
            markers: _selectedLocation == null
                ? {}
                : {
              Marker(
                markerId: const MarkerId('selected'),
                position: _selectedLocation!,
              ),
            },
          ),
          Positioned(
            top: 10,
            left: 15,
            right: 15,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search for a place',
                  border: InputBorder.none,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: _searchLocation,
                  ),
                ),
                onSubmitted: (_) => _searchLocation(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
