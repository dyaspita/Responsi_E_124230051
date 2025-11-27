import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../model/restaurant.dart';

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiService api = ApiService();
  List<Restaurant> _list = [];
  bool _loading = true;
  String _username = '';
  final _searchCtrl = TextEditingController();

  final List<String> _categories = ['Semua', 'Italia', 'Modern', 'Sunda', 'Jawa', 'Bali'];
  String _selectedCategory = 'Semua'; 

  @override
  void initState() {
    super.initState();
    _load();
    _loadUsername();
  }

  Future<void> _loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('username') ?? 'User'; 
    });
  }

  Future<void> _load({String? q, String? category}) async {
    setState(() => _loading = true);
    
    String query = '';
    if (q != null && q.isNotEmpty) {
      query = q; 
    } else if (category != 'Semua' && category != null) {
      query = category; 
    }

    try {
      if (query.isNotEmpty) {
        _list = await api.search(query); 
      } else {
        _list = await api.fetchRestaurants(); 
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  Widget _item(Restaurant r) {
    final thumb = r.pictureId.isNotEmpty
        ? 'https://restaurant-api.dicoding.dev/images/medium/${r.pictureId}'
        : '';

    return ListTile(
      leading: thumb.isNotEmpty
          ? Image.network(thumb, width: 60, fit: BoxFit.cover)
          : null,
      title: Text(r.name),
      subtitle: Text('${r.city} • Rating ${r.rating.toStringAsFixed(1)}'),
      
      onTap: () {
      Navigator.pushNamed(
        context,
        '/detail',
        arguments: r.id,
      );
    },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Halo, $_username',
        style: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.bold,
          ),
          ), 
        backgroundColor: Colors.orange,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.white),
            onPressed: () => Navigator.pushNamed(context, '/favorites'),
          ),

          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('username');
              await prefs.remove('password');
              
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
          ),
        ],
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Cari restoran',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
               ElevatedButton(
                onPressed: () {
                  setState(() {
                    _selectedCategory = 'Semua';
                  });
                  _load(q: _searchCtrl.text.trim());
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                ),
                child: const Text(
                  'Cari',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              ],
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  final isSelected = category == _selectedCategory;
                  
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: isSelected,
                      selectedColor: Colors.orange,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedCategory = category;
                            _searchCtrl.clear(); 
                          });
                          _load(category: category); 
                        }
                      },
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                      onRefresh: () {
                        setState(() { 
                          _selectedCategory = 'Semua';
                          _searchCtrl.clear();
                        });
                        return _load();
                      },
                      child: _list.isEmpty
                          ? const Center(child: Text('Tidak ada restoran ditemukan.'))
                          : ListView.builder(
                              itemCount: _list.length,
                              itemBuilder: (_, i) => _item(_list[i]),
                            ),
                  ),
          ),
        ],
      ),
    );
  }
}