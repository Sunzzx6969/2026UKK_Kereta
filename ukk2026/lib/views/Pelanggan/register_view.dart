import 'package:flutter/material.dart';
import 'package:ukk2026/services/auth_services.dart';
import 'package:ukk2026/widgets/custom_text_field.dart';
import 'package:ukk2026/widgets/gradient_scaffold.dart';
import 'package:ukk2026/utils/app_colors.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  bool _isObscure = true;
  bool _isLoading = false;
  final AuthService _authService = AuthService();

  // Controllers
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _namaPenumpangController =
      TextEditingController();
  final TextEditingController _nikController = TextEditingController();
  final TextEditingController _telpController = TextEditingController();
  final TextEditingController _alamatController = TextEditingController();

  void _handleRegister() async {
    // 1. Ambil Data
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    final nama = _namaPenumpangController.text.trim();
    final nik = _nikController.text.trim();
    final telp = _telpController.text.trim();
    final alamat = _alamatController.text.trim();

    // 2. Validasi
    if (username.isEmpty ||
        password.isEmpty ||
        nama.isEmpty ||
        nik.isEmpty ||
        telp.isEmpty ||
        alamat.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Mohon lengkapi semua data!"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    // 3. Kirim ke API
    final result = await _authService.register({
      'username': username,
      'password': password,
      'nama_penumpang': nama,
      'nik': nik,
      'telp': telp,
      'alamat': alamat,
    });

    if (!mounted) return;

    setState(() => _isLoading = false);

    // 4. Cek Hasil
    if (result['success'] == true) {
      // SUKSES -> Tampilkan Pesan -> Kembali ke Login
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      // GAGAL
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message']), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              // TITLE
              const Text(
                "Create Account",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Bergabunglah dengan PEKERTA.IND",
                style: TextStyle(fontSize: 14, color: Colors.white70),
              ),
              const SizedBox(height: 32),

              // GLASSMORPHISM CARD
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // SECTION: DATA PRIBADI
                    const Text(
                      "DATA PRIBADI",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.accentOrange,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 16),

                    CustomTextField(
                      label: "Nama Lengkap",
                      prefixIcon: Icons.person_outline,
                      controller: _namaPenumpangController,
                    ),
                    CustomTextField(
                      label: "Nomor NIK",
                      prefixIcon: Icons.credit_card,
                      keyboardType: TextInputType.number,
                      controller: _nikController,
                    ),
                    CustomTextField(
                      label: "Nomor Telepon",
                      prefixIcon: Icons.phone_android,
                      keyboardType: TextInputType.phone,
                      controller: _telpController,
                    ),
                    CustomTextField(
                      label: "Alamat Lengkap",
                      prefixIcon: Icons.home_outlined,
                      controller: _alamatController,
                    ),

                    const SizedBox(height: 24),

                    // SECTION: AKUN & KEAMANAN
                    const Text(
                      "AKUN & KEAMANAN",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.accentOrange,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 16),

                    CustomTextField(
                      label: "Username",
                      prefixIcon: Icons.person_outline,
                      controller: _usernameController,
                    ),
                    CustomTextField(
                      label: "Password",
                      prefixIcon: Icons.lock_outline,
                      isPassword: true,
                      isObscure: _isObscure,
                      controller: _passwordController,
                      onToggleVisibility: () =>
                          setState(() => _isObscure = !_isObscure),
                    ),

                    const SizedBox(height: 8),

                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleRegister,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentOrange,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                "REGISTER NOW",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Login Link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Already have an account? ",
                    style: TextStyle(color: Colors.white70),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Text(
                      "Login Here",
                      style: TextStyle(
                        color: AppColors.accentOrange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
