import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class RealTimeLocationTracker extends StatefulWidget {
  const RealTimeLocationTracker({super.key});

  @override
  State<RealTimeLocationTracker> createState() => _RealTimeLocationTrackerState();
}

class _RealTimeLocationTrackerState extends State<RealTimeLocationTracker> {
  GoogleMapController? _mapController;
  Marker? _marker;
  List<LatLng> _polylineCoordinates = [];
  Timer? _timer;


  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(23.80005664936871, 90.35517378038338),
    zoom: 14,
  );

  @override
  void initState() {
    super.initState();
    _initLocationTracking();
  }

  Future<void> _initLocationTracking() async {

    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }


    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    _updateLocation(position);

    _timer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      _updateLocation(pos);
    });
  }

  void _updateLocation(Position position) {
    LatLng newLatLng = LatLng(position.latitude, position.longitude);


    setState(() {
      _polylineCoordinates.add(newLatLng);

      _marker = Marker(
        markerId: const MarkerId("current-location"),
        position: newLatLng,
        infoWindow: InfoWindow(
          title: "My current location",
          snippet: "${position.latitude}, ${position.longitude}",
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      );
    });


    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: newLatLng, zoom: 16),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Real Time Location Tracker"),
        backgroundColor: Colors.blue,
      ),
      body: GoogleMap(
        mapType: MapType.normal,
        initialCameraPosition: _initialPosition,
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        zoomControlsEnabled: false,
        markers: _marker != null ? {_marker!} : {},
        polylines: {
          Polyline(
            polylineId: const PolylineId("tracking-path"),
            color: Colors.red,
            width: 5,
            points: _polylineCoordinates,
          ),
        },
        onMapCreated: (controller) {
          _mapController = controller;
        },
      ),
    );
  }
}
