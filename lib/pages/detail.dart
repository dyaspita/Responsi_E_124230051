import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../model/restaurant.dart';
import '../services/sqlite_service.dart'; 

class DetailScreen extends StatefulWidget {
  final String restaurantId; 

  const DetailScreen({super.key, required this.restaurantId});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final ApiService _apiService = ApiService();
  final DatabaseService _dbService = DatabaseService(); 
  
  Restaurant? _restaurantDetail;
  bool _loading = true;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _loading = true;
    });
    try {
      _restaurantDetail = await _apiService.fetchRestaurantDetail(widget.restaurantId);
      _isFavorite = await _dbService.isFavorite(widget.restaurantId);

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat detail restoran: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  void _showSnackbar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _toggleFavorite() async {
    if (_restaurantDetail == null) return;

    if (_isFavorite) {
      await _dbService.removeFavorite(_restaurantDetail!.id); 
      _showSnackbar('Restoran dihapus dari favorit', Colors.red);
    } else {
      List<String> categoryNames = [];
      if (_restaurantDetail!.categories != null) {
          categoryNames = _restaurantDetail!.categories!
              .map((category) => category['name'] as String)
              .toList();
      }

      final newFavorite = Restaurant(
        id: _restaurantDetail!.id,
        name: _restaurantDetail!.name,
        city: _restaurantDetail!.city,
        address: _restaurantDetail!.address, 
        rating: _restaurantDetail!.rating,
        pictureId: _restaurantDetail!.pictureId,
        description: _restaurantDetail!.description,
        categories: categoryNames, 
      );
      
      await _dbService.addFavorite(newFavorite);
      _showSnackbar('Restoran ditambahkan ke favorit', Colors.green);
    }

    if (mounted) {
      setState(() {
        _isFavorite = !_isFavorite;
      });
    }
  }

  Widget _buildChipList(List<dynamic>? items) {
    if (items == null || items.isEmpty) return const Text('-');
    
    return Wrap(
      spacing: 8.0,
      runSpacing: 4.0,
      children: items.map((item) {
        String name = '';
        if (item is Map) {
          name = item['name'] ?? '';
        } else if (item is String) {
          name = item;
        }
        return Chip(label: Text(name.trim()));
      }).toList(),
    );
  }

  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: Text(_restaurantDetail?.name ?? 'Detail Restoran',
        style: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
        if (!_loading && _restaurantDetail != null)
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : Colors.white,
            ), 
            onPressed: _toggleFavorite, 
          ),
      ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _restaurantDetail == null
              ? const Center(child: Text('Gagal memuat detail restoran.'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8.0),
                        child: Image.network(
                          'https://restaurant-api.dicoding.dev/images/medium/${_restaurantDetail!.pictureId}',
                          fit: BoxFit.cover,
                          height: 250,
                          width: double.infinity,
                          errorBuilder: (context, error, stackTrace) => 
                              const Icon(Icons.broken_image, size: 250),
                        ),
                      ),
                      const SizedBox(height: 16),

                      Text(
                        _restaurantDetail!.name,
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                      
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 16, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            '${_restaurantDetail!.city}, ${_restaurantDetail!.address ?? 'Lokasi tidak diketahui'}', 
                            style: const TextStyle(fontSize: 16, color: Colors.grey)
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 20),
                          const SizedBox(width: 4),
                          Text(
                            _restaurantDetail!.rating.toStringAsFixed(1),
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const Divider(height: 32),

                      const Text('Kategori:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      _buildChipList(_restaurantDetail!.categories),
                      const Divider(height: 32),

                      const Text('Deskripsi:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(_restaurantDetail!.description),
                      const Divider(height: 32),

                      if (_restaurantDetail!.menus != null) ...[
                        const Text('Menu Makanan:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        _buildChipList(_restaurantDetail!.menus!['foods'] ?? []),
                        const SizedBox(height: 16),

                        const Text('Menu Minuman:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        _buildChipList(_restaurantDetail!.menus!['drinks'] ?? []),
                        const Divider(height: 32),
                      ],
                      
                    ],
                  ),
                ),
    );
  }
}