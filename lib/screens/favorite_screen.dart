import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/candi_data.dart';
import '../models/candi.dart';
import 'detail_screen.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  List<Candi> _favoriteCandis = [];
  bool _isSignedIn = false;

  @override
  void initState() {
    super.initState();
    _loadFavoriteCandis();
  }

  Future<void> _loadFavoriteCandis() async {
    final prefs = await SharedPreferences.getInstance();
    final signedIn = prefs.getBool('isSignedIn') ?? false;

    if (!signedIn) {
      setState(() {
        _isSignedIn = false;
        _favoriteCandis = [];
      });
      return;
    }

    final List<Candi> favorites = [];
    for (final candi in candiList) {
      final isFav = prefs.getBool('favorite_${candi.name}') ?? false;
      if (isFav) {
        favorites.add(candi);
      }
    }

    setState(() {
      _isSignedIn = true;
      _favoriteCandis = favorites;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Candi Favorit'),
      ),
      body: !_isSignedIn
          ? const Center(
        child: Text(
          'Silakan Sign In terlebih dahulu untuk melihat daftar favorit.',
          textAlign: TextAlign.center,
        ),
      )
          : _favoriteCandis.isEmpty
          ? const Center(
        child: Text('Belum ada candi favorit.'),
      )
          : ListView.builder(
        itemCount: _favoriteCandis.length,
        itemBuilder: (context, index) {
          final candi = _favoriteCandis[index];
          return Card(
            margin: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            child: ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  candi.imageAsset,
                  width: 70,
                  height: 70,
                  fit: BoxFit.cover,
                ),
              ),
              title: Text(
                candi.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(candi.location),
              trailing: const Icon(
                Icons.favorite,
                color: Colors.red,
              ),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailScreen(candi: candi),
                  ),
                );
                _loadFavoriteCandis();
              },
            ),
          );
        },
      ),
    );
  }
}