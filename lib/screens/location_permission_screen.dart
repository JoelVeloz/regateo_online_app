import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'home_screen.dart';

class LocationPermissionScreen extends StatefulWidget {
  const LocationPermissionScreen({super.key});

  @override
  State<LocationPermissionScreen> createState() =>
      _LocationPermissionScreenState();
}

class _LocationPermissionScreenState extends State<LocationPermissionScreen> {
  bool _isChecking = true;
  bool _hasPermission = false;
  bool _isLocationEnabled = false;
  String _statusMessage = '';

  @override
  void initState() {
    super.initState();
    _checkLocationStatus();
  }

  Future<void> _checkLocationStatus() async {
    setState(() {
      _isChecking = true;
      _statusMessage = 'Verificando estado de ubicación...';
    });

    // Verificar si el servicio de ubicación está habilitado
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      setState(() {
        _isChecking = false;
        _isLocationEnabled = false;
        _hasPermission = false;
        _statusMessage =
            'El GPS está desactivado. Por favor, activa la ubicación en ajustes.';
      });
      return;
    }

    // Verificar el estado del permiso
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _isChecking = false;
          _hasPermission = false;
          _isLocationEnabled = true;
          _statusMessage =
              'Permiso de ubicación denegado. Es necesario para continuar.';
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _isChecking = false;
        _hasPermission = false;
        _isLocationEnabled = true;
        _statusMessage =
            'Los permisos de ubicación están permanentemente denegados. Por favor, ve a ajustes para habilitarlos.';
      });
      return;
    }

    // Si llegamos aquí, tenemos permiso y el GPS está activo
    // Navegar directamente al HomeScreen
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    }
  }

  Future<void> _openLocationSettings() async {
    await Geolocator.openLocationSettings();
    // Esperar un momento antes de verificar nuevamente
    await Future.delayed(const Duration(seconds: 1));
    _checkLocationStatus();
  }

  Future<void> _openAppSettings() async {
    await openAppSettings();
    // Esperar un momento antes de verificar nuevamente
    await Future.delayed(const Duration(seconds: 1));
    _checkLocationStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isChecking
          ? _buildVerifyingLocation(context)
          : _buildLocationRequired(context),
    );
  }

  Widget _buildVerifyingLocation(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.location_searching,
              size: 120,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 32),
            const Text(
              'Verificando ubicación',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              _statusMessage,
              style: const TextStyle(fontSize: 16, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationRequired(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.location_off, size: 120, color: colorScheme.error),
            const SizedBox(height: 32),
            const Text(
              'Ubicación Requerida',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              _statusMessage,
              style: const TextStyle(fontSize: 16, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            if (!_isLocationEnabled)
              ElevatedButton.icon(
                onPressed: _openLocationSettings,
                icon: const Icon(Icons.settings),
                label: const Text('Ir a Ajustes de Ubicación'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                ),
              ),
            const SizedBox(height: 16),
            if (_isLocationEnabled && !_hasPermission)
              ElevatedButton.icon(
                onPressed: _openAppSettings,
                icon: const Icon(Icons.settings_applications),
                label: const Text('Ir a Ajustes de la App'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                  backgroundColor: colorScheme.error,
                  foregroundColor: colorScheme.onError,
                ),
              ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _checkLocationStatus,
              icon: const Icon(Icons.refresh),
              label: const Text('Verificar Nuevamente'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                foregroundColor: colorScheme.primary,
                side: BorderSide(color: colorScheme.primary, width: 2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
