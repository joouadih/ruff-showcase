import 'package:flutter/material.dart';
import 'package:ruff/colors.dart';
import 'package:ruff/controllers/auth_controller.dart';
import 'package:ruff/https/user_requests.dart';
import 'package:ruff/providers/UserProvider.dart';
import 'package:ruff/views/HomePage.dart';
import 'package:provider/provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isLoading = false;
  String? _error;

  Future<void> _submit() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Login returns a UserLogin object on success
      UserLogin? userLogin = await UserRequest.login(
        _emailCtrl.text,
        _passCtrl.text,
      );

      if (userLogin == null) {
        setState(() => _error = 'Invalid credentials');
        return;
      }

      // Save token in AuthController
      await context.read<AuthController>().setToken(userLogin.token);

      // Save user in UserProvider
      context.read<UserProvider>().setUser(userLogin.user);

      // Navigate to HomePage
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    } catch (e) {
      setState(() => _error = 'Login failed: ${e.toString()}');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: Container(
          alignment: Alignment.topCenter,
          padding: const EdgeInsets.only(top: 8),
          child: Image.asset(
            'assets/images/logo.png',
            width: MediaQuery.of(context).size.width / 4,
            fit: BoxFit.cover,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(left: 24, right: 24),
            child: Column(
              children: [
                Text(
                  'Welcome',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _emailCtrl,
                  decoration: const InputDecoration(labelText: 'Username'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passCtrl,
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: RuffColors.muddyPaws,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 85,
                      vertical: 12,
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(
                          color: RuffColors.muddyPaws,
                        )
                      : const Text(
                          'Login',
                          style: TextStyle(color: RuffColors.furnado),
                        ),
                ),
                const SizedBox(height: 12),
                if (_error != null)
                  Text(
                    _error!,
                    style: const TextStyle(
                      color: RuffColors.muddyPaws,
                      fontSize: 10.0,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
