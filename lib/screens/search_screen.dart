import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/merchant.dart';
import '../services/merchant_service.dart';
import '../services/location_service.dart';
import 'merchant_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  final String initialQuery;

  const SearchScreen({super.key, required this.initialQuery});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final MerchantService _merchantService = MerchantService();
  final LocationService _locationService = LocationService();
  List<Merchant> _merchants = [];
  Position? _userPosition;
  bool _isLoading = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.initialQuery;
    _getUserLocation();
    if (widget.initialQuery.isNotEmpty) {
      _searchMerchants(widget.initialQuery);
    }
  }

  Future<void> _getUserLocation() async {
    final position = await _locationService.getCurrentLocation();
    if (mounted) {
      setState(() {
        _userPosition = position;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchMerchants(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _errorMessage = 'Por favor ingresa un término de búsqueda';
        _merchants = [];
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final merchants = await _merchantService.searchMerchants(query);

      // Ordenar por distancia si tenemos la ubicación del usuario
      if (_userPosition != null) {
        merchants.sort((a, b) {
          final distanceA = _calculateDistance(a);
          final distanceB = _calculateDistance(b);

          // Poner comercios sin coordenadas al final
          if (distanceA == null && distanceB == null) return 0;
          if (distanceA == null) return 1;
          if (distanceB == null) return -1;

          return distanceA.compareTo(distanceB);
        });
      }

      setState(() {
        // Mostrar solo los primeros 5 negocios
        _merchants = merchants.take(5).toList();
        _isLoading = false;
        if (_merchants.isEmpty) {
          _errorMessage =
              'No se encontraron comercios cercanos con ese producto';
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  double? _calculateDistance(Merchant merchant) {
    if (_userPosition == null ||
        merchant.latitude == null ||
        merchant.longitude == null) {
      return null;
    }

    return _locationService.calculateDistance(
      _userPosition!.latitude,
      _userPosition!.longitude,
      merchant.latitude!,
      merchant.longitude!,
    );
  }

  void _onSearch() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      _searchMerchants(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Comercios Cercanos'),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
      ),
      body: Column(
        children: [
          // Barra de búsqueda
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onSubmitted: (_) => _onSearch(),
                    decoration: InputDecoration(
                      hintText: 'Nombre del producto...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  onPressed: _onSearch,
                  icon: const Icon(Icons.search),
                  style: IconButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    padding: const EdgeInsets.all(16),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Contenido
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage.isNotEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        _errorMessage,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                    ),
                  )
                : _merchants.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        'Escribe el nombre de un producto para encontrar comercios cercanos',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _merchants.length,
                    itemBuilder: (context, index) {
                      return _MerchantCard(
                        merchant: _merchants[index],
                        userPosition: _userPosition,
                        locationService: _locationService,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _MerchantCard extends StatelessWidget {
  final Merchant merchant;
  final Position? userPosition;
  final LocationService locationService;

  const _MerchantCard({
    required this.merchant,
    required this.userPosition,
    required this.locationService,
  });

  String _getDistanceText() {
    if (userPosition == null ||
        merchant.latitude == null ||
        merchant.longitude == null) {
      return 'Distancia no disponible';
    }

    print(
      'userPosition: ${userPosition!.latitude}, ${userPosition!.longitude}',
    );
    print('merchant: ${merchant.latitude}, ${merchant.longitude}');
    final distance = locationService.calculateDistance(
      userPosition!.latitude,
      userPosition!.longitude,
      merchant.latitude!,
      merchant.longitude!,
    );

    if (distance < 1) {
      return '${(distance * 1000).toStringAsFixed(0)} m';
    } else {
      return '${distance.toStringAsFixed(2)} km';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => MerchantDetailScreen(
              merchantId: merchant.id,
              merchantName: merchant.businessName,
              merchantSlug: merchant.slug,
            ),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  merchant.businessName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 16),
              Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: colorScheme.primary),
                  const SizedBox(width: 4),
                  Text(
                    _getDistanceText(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.primary,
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
}
