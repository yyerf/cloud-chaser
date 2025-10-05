import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';
import '../services/event_service.dart';

class MapScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const MapScreen({super.key, required this.user});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final EventService _eventService = EventService();
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  bool _isLoading = true;

  static const LatLng _defaultLocation = LatLng(7.1907, 125.4553); // Davao City

  @override
  void initState() {
    super.initState();
    _loadEventMarkers();
  }

  Future<void> _loadEventMarkers() async {
    setState(() => _isLoading = true);
    try {
      final events = await _eventService.getEvents();
      if (!mounted) return;

      final newMarkers = events.where((event) {
        final lat = event['location']?['lat'];
        final lng = event['location']?['lng'];
        return lat != null && lng != null;
      }).map((event) {
        final lat = double.tryParse(event['location']['lat'].toString()) ?? 0.0;
        final lng = double.tryParse(event['location']['lng'].toString()) ?? 0.0;
        return Marker(
          markerId: MarkerId(event['uuid']),
          position: LatLng(lat, lng),
          infoWindow: InfoWindow(
            title: event['title'],
            snippet: event['location']?['name'] ?? 'No location name',
          ),
        );
      }).toSet();

      setState(() {
        _markers.clear();
        _markers.addAll(newMarkers);
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load event locations: ${e.toString()}')),
        );
      }
    }
  }

  void _onMarkerTapped(LatLng position) {
    _mapController?.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(target: position, zoom: 15),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF2B5876),
            Color(0xFF4E7A8C),
            Color(0xFF8FC998),
          ],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Event Map', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: _loadEventMarkers,
              tooltip: 'Refresh Events',
            ),
          ],
        ),
        body: Column(
          children: [
            SizedBox(
              height: 200,
              child: _buildMapBody(),
            ),
            Expanded(
              child: _buildEventListPanel(null),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapBody() {
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: const CameraPosition(
            target: _defaultLocation,
            zoom: 12,
          ),
          markers: _markers,
          onMapCreated: (controller) {
            _mapController = controller;
          },
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
        ),
        if (_isLoading)
          Container(
            color: Colors.black.withOpacity(0.5),
            child: const Center(child: CircularProgressIndicator(color: Colors.white)),
          ),
      ],
    );
  }

  Widget _buildEventListPanel(ScrollController? sc) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF2B5876),
            Color(0xFF4E7A8C),
            Color(0xFF6FA998),
            Color(0xFF8FC998),
          ],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.0),
          topRight: Radius.circular(24.0),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24.0),
          topRight: Radius.circular(24.0),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              border: Border(top: BorderSide(color: Colors.white.withOpacity(0.2))),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const Text(
                        'Nearby Events',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${_markers.length}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator(color: Colors.white))
                      : _markers.isEmpty
                          ? Center(
                              child: Text('No events with locations found.', style: TextStyle(color: Colors.white.withOpacity(0.8))),
                            )
                          : ListView.builder(
                              controller: sc,
                              itemCount: _markers.length,
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                              itemBuilder: (context, index) {
                                final marker = _markers.elementAt(index);
                                return _buildEventListItem(marker);
                              },
                            ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEventListItem(Marker marker) {
    return GestureDetector(
      onTap: () => _onMarkerTapped(marker.position),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            const Icon(Icons.location_pin, color: Color(0xFF66FFB2), size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    marker.infoWindow.title ?? 'Event',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    marker.infoWindow.snippet ?? '',
                    style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }
}