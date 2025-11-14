import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:movies_app/repositories/local_storage_repository.dart'; // ✅ أضف هذا
import '../../core/theme/colors.dart';
import '../home_screen.dart';
import '../../blocs/auth/register_bloc.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final phoneController = TextEditingController();

  int selectedAvatarId = 1;
  bool isPasswordVisible = false;
  bool isConfirmVisible = false;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return BlocProvider(
      create: (_) => RegisterBloc(
        dio: Dio(
          BaseOptions(
            baseUrl: 'https://route-movie-apis.vercel.app/',
            headers: {'Content-Type': 'application/json'},
          ),
        ),
      ),
      child: BlocListener<RegisterBloc, RegisterState>(
        listener: (context, state) async {
          if (state is RegisterSuccess) {

            await LocalStorageRepository.saveUser({
              "name": nameController.text.trim(),
              "email": emailController.text.trim(),
              "phone": phoneController.text.trim(),
              "avatarId": selectedAvatarId,
            });



            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تم التسجيل بنجاح 🎉'),
                backgroundColor: Colors.green,
              ),
            );


            Future.delayed(const Duration(seconds: 1), () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const HomeScreen()),
              );
            });
          } else if (state is RegisterFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.error),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.black,
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.amber),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(height: 10),
                Text(loc.registerTitle,
                    style: const TextStyle(
                        color: Colors.amber, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _avatarWidget(1, 'assets/icons/gamer1.png', width: 70, height: 70),
                    const SizedBox(width: 20),
                    _avatarWidget(2, 'assets/icons/gamer2.png', width: 90, height: 90),
                    const SizedBox(width: 20),
                    _avatarWidget(3, 'assets/icons/gamer3.png', width: 70, height: 70),
                  ],
                ),
                const SizedBox(height: 10),
                Text("Avatar", style: TextStyle(color: Colors.grey.shade400)),
                const SizedBox(height: 30),
                _buildTextField(controller: nameController, hint: loc.name, icon: Icons.person_outline),
                const SizedBox(height: 16),
                _buildTextField(controller: emailController, hint: loc.email, icon: Icons.email_outlined),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: passwordController,
                  hint: loc.password,
                  icon: Icons.lock_outline,
                  obscure: !isPasswordVisible,
                  suffix: IconButton(
                    icon: Icon(isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                        color: Colors.white70),
                    onPressed: () => setState(() => isPasswordVisible = !isPasswordVisible),
                  ),
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: confirmPasswordController,
                  hint: loc.confirmPassword,
                  icon: Icons.lock_outline,
                  obscure: !isConfirmVisible,
                  suffix: IconButton(
                    icon: Icon(isConfirmVisible ? Icons.visibility_off : Icons.visibility,
                        color: Colors.white70),
                    onPressed: () => setState(() => isConfirmVisible = !isConfirmVisible),
                  ),
                ),
                const SizedBox(height: 16),
                _buildTextField(controller: phoneController, hint: loc.phoneNumber, icon: Icons.phone),
                const SizedBox(height: 30),
                BlocBuilder<RegisterBloc, RegisterState>(
                  builder: (context, state) {
                    final isLoading = state is RegisterLoading;
                    return SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: isLoading
                            ? null
                            : () {
                          context.read<RegisterBloc>().add(RegisterSubmitted(
                            name: nameController.text.trim(),
                            email: emailController.text.trim(),
                            password: passwordController.text.trim(),
                            confirmPassword: confirmPasswordController.text.trim(),
                            phone: phoneController.text.trim(),
                            avaterId: selectedAvatarId,
                          ));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: isLoading
                            ? const CircularProgressIndicator(color: Colors.black)
                            : Text(loc.createAccount,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _avatarWidget(int id, String asset, {double width = 70, double height = 70}) {
    final isSelected = selectedAvatarId == id;
    return GestureDetector(
      onTap: () => setState(() => selectedAvatarId = id),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          border: isSelected ? Border.all(color: Colors.amber, width: 3) : null,
          borderRadius: BorderRadius.circular(50),
        ),
        child: Image.asset(asset, width: width, height: height),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.white70),
        suffixIcon: suffix,
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.grey.shade900,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }
}
