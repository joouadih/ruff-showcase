import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ruff/colors.dart';
import 'package:ruff/https/dogRequests.dart';
import 'package:ruff/models/User.dart';
import 'package:ruff/providers/UserProvider.dart';
import 'package:ruff/views/LoginPage.dart';
import 'package:ruff/controllers/auth_controller.dart';
import 'package:ruff/providers/DogProvider.dart';
import 'package:ruff/widgets/create/createDog.dart';
import 'package:ruff/widgets/menu/DrawerMenu.dart';
import 'package:ruff/widgets/swipe/CreateButton.dart';
import 'package:ruff/widgets/swipe/DogSwiper.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchDogs();
  }

  Future<void> _fetchDogs() async {
    final token = context.read<AuthController>().token;

    if (token == null) {
      return;
    }

    final dogs = await DogRequest.fetchNearby(-73.935242, 40.73061, token);

    // Update provider
    Provider.of<DogProvider>(context, listen: false).setDogs(dogs);

    setState(() {
      _loading = false;
    });
  }

  void _logout() async {
    context.read<AuthController>().logout();
    if (mounted) {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginPage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final dogProvider = Provider.of<DogProvider>(context);
    User? user = Provider.of<UserProvider>(context, listen: false).user;

    return Scaffold(
      endDrawer: DrawerMenu(onLogout: _logout),
      appBar: AppBar(
        elevation: 0,
        title: Image.asset(
          'assets/images/logo.png',
          width: MediaQuery.of(context).size.width / 4,
          fit: BoxFit.cover,
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, color: Colors.black),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : dogProvider.dogs.isEmpty
          ? const Center(child: Text("No pups left 😎"))
          : Stack(
              children: [
                DogSwiper(),
                if (user != null)
                  if (user.isSeller)
                    CreateButton(
                      icon: Icons.add,
                      opacity: 0.3,
                      size: 64,
                      iconSize: 42,
                      color: RuffColors.forest,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CreateDogPage(),
                          ),
                        );
                      },
                    ),
              ],
            ),
    );
  }
}
