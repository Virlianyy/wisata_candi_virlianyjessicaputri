import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:wisata_candi_virlianyjessicaputri/widgets/profile_info_item.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isSignedIn = false;
  String fullName = '';
  String username = '';
  int favoriteCandiCount = 0;

  // Variabel untuk Tugas PPT 26 (Integrasi Kamera & Galeri)
  String _imageFile = '';
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadProfileImage();
  }

  // Memuat & mendekripsi data pengguna dari SharedPreferences (Tugas PPT 24)
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final bool signedIn = prefs.getBool('isSignedIn') ?? false;

    String loadedName = '';
    String loadedUsername = '';

    if (signedIn) {
      final encryptedName = prefs.getString('fulname') ?? '';
      final encryptedUsername = prefs.getString('username') ?? '';
      final keyString = prefs.getString('key') ?? '';
      final ivString = prefs.getString('iv') ?? '';

      if (keyString.isNotEmpty && ivString.isNotEmpty) {
        final key = encrypt.Key.fromBase64(keyString);
        final iv = encrypt.IV.fromBase64(ivString);
        final encrypter = encrypt.Encrypter(encrypt.AES(key));

        if (encryptedName.isNotEmpty) {
          loadedName = encrypter.decrypt64(encryptedName, iv: iv);
        }
        if (encryptedUsername.isNotEmpty) {
          loadedUsername = encrypter.decrypt64(encryptedUsername, iv: iv);
        }
      }
    }

    // Menghitung jumlah candi favorit dari SharedPreferences
    int favCount = 0;
    for (String key in prefs.getKeys()) {
      if (key.startsWith('favorite_') && (prefs.getBool(key) ?? false)) {
        favCount++;
      }
    }

    setState(() {
      isSignedIn = signedIn;
      fullName = loadedName;
      username = loadedUsername;
      favoriteCandiCount = favCount;
    });
  }

  // Memuat path gambar profil dari SharedPreferences (Tugas PPT 26)
  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedPath = prefs.getString('profile_image_path');
    if (savedPath != null && savedPath.isNotEmpty) {
      setState(() {
        _imageFile = savedPath;
      });
    }
  }

  // Mengambil gambar dari kamera/galeri & simpan path ke SharedPreferences (Tugas PPT 26)
  Future<void> _getImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image_path', pickedFile.path);
      setState(() {
        _imageFile = pickedFile.path;
      });
    }
  }

  // Modal Bottom Sheet pilihan Gallery / Camera (Tugas PPT 26)
  void _showPicker() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text(
                'Image Source',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.of(context).pop();
                _getImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () {
                Navigator.of(context).pop();
                _getImage(ImageSource.camera);
              },
            ),
          ],
        );
      },
    );
  }

  // Sign In navigasi ke /signin
  void signIn() {
    Navigator.pushNamed(context, '/signin');
  }

  // Sign Out (Tugas PPT 24)
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', false);
    await prefs.setString('fulname', '');
    await prefs.setString('username', '');
    await prefs.setString('password', '');

    setState(() {
      isSignedIn = false;
      fullName = '';
      username = '';
      favoriteCandiCount = 0;
    });
  }

  // Edit Full Name dengan enkripsi sebelum disimpan (Tugas PPT 24)
  void editFullName() {
    final TextEditingController nameController =
    TextEditingController(text: fullName);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Nama'),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Nama Lengkap Baru',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final newName = nameController.text.trim();
                if (newName.isNotEmpty) {
                  final prefs = await SharedPreferences.getInstance();
                  final keyString = prefs.getString('key') ?? '';
                  final ivString = prefs.getString('iv') ?? '';

                  if (keyString.isNotEmpty && ivString.isNotEmpty) {
                    final key = encrypt.Key.fromBase64(keyString);
                    final iv = encrypt.IV.fromBase64(ivString);
                    final encrypter = encrypt.Encrypter(encrypt.AES(key));
                    final encryptedNewName =
                    encrypter.encrypt(newName, iv: iv);

                    await prefs.setString('fulname', encryptedNewName.base64);
                    setState(() {
                      fullName = newName;
                    });
                  }
                }
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: 200,
            width: double.infinity,
            color: Colors.deepPurple,
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 150),
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.deepPurple,
                                width: 2,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: CircleAvatar(
                              radius: 50,
                              backgroundImage: _imageFile.isNotEmpty &&
                                  File(_imageFile).existsSync()
                                  ? FileImage(File(_imageFile))
                              as ImageProvider
                                  : const AssetImage(
                                'images/placeholder_image.png',
                              ),
                            ),
                          ),
                          if (isSignedIn)
                            IconButton(
                              onPressed: _showPicker, // Pemicu kamera/galeri
                              icon: Icon(
                                Icons.camera_alt,
                                color: Colors.deepPurple[50],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  ProfileInfoItem(
                    icon: Icons.lock,
                    label: 'Pengguna',
                    value: username,
                    iconColor: Colors.amber,
                  ),
                  const SizedBox(height: 4),
                  Divider(color: Colors.deepPurple[100]),
                  const SizedBox(height: 4),
                  ProfileInfoItem(
                    icon: Icons.person,
                    label: 'Nama',
                    value: fullName,
                    showEditIcon: isSignedIn,
                    onEditPressed: editFullName,
                    iconColor: Colors.blue,
                  ),
                  const SizedBox(height: 4),
                  Divider(color: Colors.deepPurple[100]),
                  const SizedBox(height: 4),
                  ProfileInfoItem(
                    icon: Icons.favorite,
                    label: 'Favorit',
                    value: favoriteCandiCount > 0 ? '$favoriteCandiCount' : '',
                    iconColor: Colors.red,
                  ),
                  const SizedBox(height: 4),
                  Divider(color: Colors.deepPurple[100]),
                  const SizedBox(height: 20),
                  isSignedIn
                      ? TextButton(
                    onPressed: signOut,
                    child: const Text(
                      'Sign Out',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.deepPurple,
                      ),
                    ),
                  )
                      : TextButton(
                    onPressed: signIn,
                    child: const Text(
                      'Sign In',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}