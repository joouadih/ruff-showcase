import 'package:flutter/material.dart';
import 'package:ruff/colors.dart';
import 'package:ruff/controllers/auth_controller.dart';
import 'package:ruff/https/profileRequests.dart';
import 'package:ruff/models/Dog.dart';
import 'package:ruff/models/Owner.dart';
import 'package:ruff/providers/UsersProvider%20.dart';
import 'package:ruff/widgets/utils/AttributeChip.dart';
import 'package:ruff/widgets/profile/UserDetailPage.dart';
import 'package:provider/provider.dart';

class DogDetailPage extends StatefulWidget {
  final Dog dog;

  const DogDetailPage({super.key, required this.dog});

  @override
  State<DogDetailPage> createState() => _DogDetailPageState();
}

class _DogDetailPageState extends State<DogDetailPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _loading = true;

  Owner? _owner;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    final token = context.read<AuthController>().token;

    if (token == null || widget.dog.ownerId == null) {
      // Better handling required
      return;
    }
    _loading = true;

    final usersProvider = context.read<UsersProvider>();

    final user = usersProvider.getUserById(widget.dog.ownerId!);

    if (user == null) {
      final user = await ProfileRequests.fetchProfile(
        widget.dog.ownerId!,
        token,
      );

      if (user == null) {
        // Better handling required
        return;
      }
      usersProvider.addUser(user);
      _owner = user;
    } else {
      _owner = user;
    }

    setState(() {
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dog = widget.dog;
    final imageList = dog.images ?? [dog.imageUrl];

    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              // HEADER IMAGES
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.4,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PageView.builder(
                      controller: _pageController,
                      itemCount: imageList.length,
                      onPageChanged: (index) =>
                          setState(() => _currentPage = index),
                      itemBuilder: (context, index) {
                        return Hero(
                          tag: '${dog.name}_${imageList[index]}',
                          child: Image.network(
                            imageList[index],
                            fit: BoxFit.cover,
                          ),
                        );
                      },
                    ),
                    if (imageList.length > 1)
                      Positioned(
                        left: 10,
                        top: MediaQuery.of(context).size.height * 0.18,
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios,
                            color: RuffColors.furnado,
                          ),
                          onPressed: () {
                            if (_currentPage > 0) {
                              _pageController.previousPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            }
                          },
                        ),
                      ),
                    if (imageList.length > 1)
                      Positioned(
                        right: 10,
                        top: MediaQuery.of(context).size.height * 0.18,
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_forward_ios,
                            color: RuffColors.furnado,
                          ),
                          onPressed: () {
                            if (_currentPage < imageList.length - 1) {
                              _pageController.nextPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            }
                          },
                        ),
                      ),
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 8,
                      left: 8,
                      child: CircleAvatar(
                        backgroundColor: RuffColors.muddyPaws,
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_back,
                            color: RuffColors.furnado,
                          ),
                          onPressed: () => Navigator.pop(context),
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          hoverColor: Colors.transparent,
                          splashRadius: null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // DOG INFO
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(top: 16),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                    ), // side margin
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dog.name,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: RuffColors.muddyPaws,
                                fontSize: 26,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            AttributeChip(
                              label: dog.breed,
                              color: RuffColors.puppyBelly,
                            ), // always show breed
                            if (dog.attributes != null &&
                                dog.attributes!.isNotEmpty)
                              ...dog.attributes!.map(
                                (attr) => AttributeChip(label: attr),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          dog.bio ??
                              'A loyal friend, playful spirit, and total cuddlebug!',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[800],
                          ),
                        ),
                        const SizedBox(height: 160), // For FAB space
                      ],
                    ),
                  ),
                ),
              ),
              if (_owner != null)
                // STICKY OWNER CARD (BOTTOM 30%)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: GestureDetector(
                    onTap: () {
                      if (_owner != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => UserDetailPage(user: _owner!),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Owner not found')),
                        );
                      }
                    },
                    child: Container(
                      height:
                          MediaQuery.of(context).size.height *
                          0.18, // Slimmer height
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: RuffColors.muddyPaws,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                        boxShadow: const [
                          BoxShadow(blurRadius: 10, color: Colors.black26),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            backgroundImage: NetworkImage(_owner!.profileImage),
                            radius: 28,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _owner!.username,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        color: RuffColors.furnado,
                                        fontSize: 16,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    if (_owner!.isCert)
                                      _buildOwnerTag("Verified Owner"),
                                    if (_owner!.sellerType != null)
                                      _buildOwnerTag(
                                        Owner.fromTypeToString(
                                          _owner!.sellerType!,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const Center(
                            child: Icon(
                              Icons.chevron_right,

                              color: RuffColors.furnado,
                              size: 56,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOwnerTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: RuffColors.furnado.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: const TextStyle(color: RuffColors.furnado, fontSize: 12),
      ),
    );
  }
}
