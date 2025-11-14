import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../repositories/local_storage_repository.dart';
import 'auth/login_screen.dart';

class UpdateProfileScreen extends StatefulWidget {
  const UpdateProfileScreen({super.key});

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  int avatarId = 1;
  String? name;
  String? email;
  String? phone;
  String token = '';
  final baseUrl = 'https://route-movie-apis.vercel.app/profile';

  final nameController = TextEditingController();
  final phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserAndProfile();
  }

  Future<void> _loadUserAndProfile() async {
    final savedUser = await LocalStorageRepository.getUser();
    final savedToken = await LocalStorageRepository.getToken();

    setState(() {
      token = savedToken ?? '';
      email = savedUser['email'];
    });

    await _getProfile();
  }

  Future<void> _getProfile() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        setState(() {
          name = data['name'] ?? '';
          phone = data['phone'] ?? '';
          avatarId = data['avaterId'] ?? 1;

          nameController.text = name ?? '';
          phoneController.text = phone ?? '';
        });
      } else {
        _showSnack('Failed to fetch profile');
      }
    } catch (e) {
      _showSnack('Error: $e');
    }
  }

  Future<void> _updateProfile() async {
    final body = {
      'name': nameController.text,
      'phone': phoneController.text,
      'avaterId': avatarId,
    };

    try {
      final response = await http.patch(
        Uri.parse(baseUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        _showSnack('✅ Profile Updated Successfully');


        await LocalStorageRepository.saveUser({
          'name': nameController.text,
          'email': email,
          'phone': phoneController.text,
          'avatarId': avatarId,
        });

        Navigator.pop(context, true);
      } else {
        _showSnack('❌ Update Failed');
      }
    } catch (e) {
      _showSnack('Error: $e');
    }
  }

  Future<void> _deleteProfile() async {
    try {
      final response = await http.delete(
        Uri.parse(baseUrl),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        _showSnack('🗑️ Profile Deleted');
        await LocalStorageRepository.clearUser();
        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
          );
        }
      } else {
        _showSnack('Delete Failed');
      }
    } catch (e) {
      _showSnack('Error: $e');
    }
  }

  void _selectAvatar(int id) {
    setState(() => avatarId = id);
  }

  String _getAvatarAsset() {
    switch (avatarId) {
      case 1:
        return 'assets/icons/gamer1.png';
      case 2:
        return 'assets/icons/gamer2.png';
      case 3:
        return 'assets/icons/gamer3.png';
      default:
        return 'assets/icons/gamer1.png';
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Update Profile', style: TextStyle(color: Colors.white)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              Center(
                child: CircleAvatar(
                  radius: 75, // 150 width & height
                  backgroundImage: AssetImage(_getAvatarAsset()),
                ),
              ),
              const SizedBox(height: 20),


              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int i = 1; i <= 3; i++)
                    GestureDetector(
                      onTap: () => _selectAvatar(i),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: CircleAvatar(
                          radius: 30,
                          backgroundColor: avatarId == i ? Colors.amber : Colors.grey[800],
                          child: CircleAvatar(
                            radius: 27,
                            backgroundImage: AssetImage('assets/icons/gamer$i.png'),
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 30),

              // الاسم
              TextField(
                controller: nameController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.person, color: Colors.white54),
                  hintText: 'Name',
                  hintStyle: const TextStyle(color: Colors.white54),
                  filled: true,
                  fillColor: Colors.grey.shade900,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // الهاتف
              TextField(
                controller: phoneController,
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.phone, color: Colors.white54),
                  hintText: 'Phone',
                  hintStyle: const TextStyle(color: Colors.white54),
                  filled: true,
                  fillColor: Colors.grey.shade900,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // أزرار
              ElevatedButton(
                onPressed: _updateProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text(
                  'Update Data',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _deleteProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Delete Account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
