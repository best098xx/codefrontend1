import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../services/api_service.dart';
import '../widgets/custom_widgets.dart';
import 'note_list_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _apiService = ApiService();
  final _storage = const FlutterSecureStorage();
  String _errorMessage = '';
  bool _isLoading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    // ... (ส่วน Logic การ Login เหมือนเดิมเป๊ะ ไม่ต้องแก้ไข) ...
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });
      final result =
          await _apiService.login(_emailCtrl.text, _passwordCtrl.text);

      setState(() => _isLoading = false);

      if (result != null &&
          result['token'] != null &&
          result['user'] != null) {
        await _storage.write(key: 'jwt_token', value: result['token']);
        await _storage.write(key: 'user_name', value: result['user']['name']);

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const NoteListPage()),
          );
        }
      } else {
        setState(() => _errorMessage = 'อีเมลหรือรหัสผ่านไม่ถูกต้อง');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- ✨ Creative Change: ใช้ Container และ Gradient เป็นพื้นหลัง ---
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue.shade200,
              Colors.purple.shade200,
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            // --- ✨ Creative Change: ใช้ Card เพื่อทำให้ฟอร์มดูลอยเด่น ---
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // --- ✨ Creative Change: ปรับสไตล์ Title และ Tagline ---
                      Icon(Icons.edit_note_outlined,
                          size: 60, color: Theme.of(context).primaryColorDark),
                      const SizedBox(height: 16),
                      const Text(
                        "NoteApp",
                        style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5),
                      ),
                      const Text(
                        "Capture Your Ideas",
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      const SizedBox(height: 32),  //fef
                      CustomTextField(
                        controller: _emailCtrl,
                        labelText: 'อีเมล',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) => v!.isEmpty ? 'กรุณากรอกอีเมล' : null,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: _passwordCtrl,
                        labelText: 'รหัสผ่าน',
                        prefixIcon: Icons.lock_outline,
                        isObscure: true,
                        validator: (v) => v!.isEmpty ? 'กรุณากรอกรหัสผ่าน' : null,
                      ),
                      const SizedBox(height: 24),
                      if (_errorMessage.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            _errorMessage,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.red, fontSize: 14),
                          ),
                        ),
                      PrimaryButton(
                        text: 'เข้าสู่ระบบ',
                        onPressed: _login,
                        isLoading: _isLoading,
                      ),
                      const SizedBox(height: 20),
                      // --- ✨ Creative Change: ใช้ RichText เพื่อให้ลิงก์สวยงามขึ้น ---
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(color: Colors.black87, fontSize: 14),
                          children: [
                            const TextSpan(text: 'ยังไม่มีบัญชีใช่ไหม? '),
                            TextSpan(
                              text: 'สมัครสมาชิก',
                              style: TextStyle(
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const RegisterPage()),
                                  );
                                },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}