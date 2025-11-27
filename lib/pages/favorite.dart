import 'package:flutter/material.dart';
import '../services/sqlite_service.dart'; 
import '../model/restaurant.dart'; 
import 'detail.dart'; 

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  final DatabaseService _dbService = DatabaseService();
  late Future<List<Restaurant>> _favoritesFuture;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  void _loadFavorites() {
    _favoritesFuture = _dbService.getFavorites(); 
  }
  void _deleteFavorite(String id) async {
    await _dbService.removeFavorite(id); 

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Restoran dihapus dari favorit'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 1),
        ),
      );
    }
    
    setState(() {
      _loadFavorites(); 
    });
  }

  Widget _favoriteItem(Restaurant restaurant) {
    final thumb = 'https://restaurant-api.dicoding.dev/images/small/${restaurant.pictureId}';

    return ListTile(
      leading: Image.network(
        thumb,
        width: 80,
        fit: BoxFit.cover,
      ),
      title: Text(restaurant.name), 
      subtitle: Row(
        children: [
          const Icon(Icons.location_on, size: 14),
          Text(restaurant.city), 
          const SizedBox(width: 8),
          const Icon(Icons.star, color: Colors.amber, size: 14),
          Text(restaurant.rating.toStringAsFixed(1)), 
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete, color: Colors.red),
        onPressed: () => _deleteFavorite(restaurant.id),
      ), 
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailScreen(restaurantId: restaurant.id),
          ),
        ).then((_) => _loadFavorites()); 
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorit', style: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.bold,
          ),),
        backgroundColor: Colors.orange,
      ),
      body: FutureBuilder<List<Restaurant>>(
        future: _favoritesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } 
          
          if (snapshot.hasError) {
            return Center(child: Text('Terjadi kesalahan saat memuat data favorit: ${snapshot.error}'));
          }
          
          final favorites = snapshot.data;
          
          if (favorites == null || favorites.isEmpty) {
            return const Center(child: Text('Anda belum memiliki restoran favorit.'));
          } 
          
          return ListView.builder(
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final restaurant = favorites[index];
              return _favoriteItem(restaurant);
            },
          );
        },
      ),
    );
  }
}