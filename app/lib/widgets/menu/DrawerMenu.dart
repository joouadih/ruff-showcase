import 'package:flutter/material.dart';
import 'package:ruff/colors.dart';
import 'package:ruff/models/User.dart';
import 'package:ruff/providers/DogProvider.dart';
import 'package:ruff/providers/UserProvider.dart';
import 'package:provider/provider.dart';
import 'package:ruff/widgets/utils/DogMotivation.dart';

class DrawerMenu extends StatelessWidget {
  final VoidCallback onLogout;

  const DrawerMenu({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    User? user = Provider.of<UserProvider>(context).user;

    int howManySwipes = Provider.of<DogProvider>(context).howManySwiped();
    final String howManySwipesToday = '$howManySwipes swipes today!';
    final String swipeMotivation = DogMotivation.getMessage(howManySwipes);

    return Drawer(
      backgroundColor: RuffColors.furnado,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // User info header (no background color)
          SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (user != null)
                  CircleAvatar(
                    radius: 29,
                    backgroundImage: NetworkImage(
                      user.profileImage,
                    ), // Replace with your image
                  ),
                SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (user != null)
                      Text(
                        user.username,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: RuffColors.muddyPaws,
                              fontSize: 16,
                            ),
                      ),
                    SizedBox(height: 10),
                    Text(
                      howManySwipesToday,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: RuffColors.muddyPaws,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      swipeMotivation,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: RuffColors.muddyPaws,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Divider(),

          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profile'),
            onTap: () {
              Navigator.pop(context);
              // Add profile navigation if needed
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: onLogout,
          ),
        ],
      ),
    );
  }
}
