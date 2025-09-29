import 'package:flutter/material.dart';
import 'package:ruff/colors.dart';
import 'package:ruff/models/Owner.dart';
import 'package:ruff/widgets/utils/AttributeChip.dart';

class UserDetailPage extends StatefulWidget {
  final Owner user;

  const UserDetailPage({super.key, required this.user});

  @override
  State<UserDetailPage> createState() => _UserDetailPageState();
}

class _UserDetailPageState extends State<UserDetailPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final imageList = user.headerImage != null ? [user.headerImage!] : [];

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Handle contact
        },
        backgroundColor: RuffColors.muddyPaws,
        child: const Icon(
          Icons.chat_outlined,
          color: RuffColors.furnado,
        ), // outline chat icon
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Header Images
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
                          tag: '${user.id}_${imageList[index]}',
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
                            Icons.arrow_back,
                            color: RuffColors.furnado,
                          ),
                          onPressed: () => Navigator.pop(context),
                          splashColor:
                              Colors.transparent, // removes splash effect
                          highlightColor:
                              Colors.transparent, // removes highlight effect
                          hoverColor: Colors
                              .transparent, // removes hover effect on web/desktop
                          splashRadius: null, // optionally reduce splash radius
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
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // User Info
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundImage: NetworkImage(user.profileImage),
                            radius: 30,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              user.username,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: user.attributes
                            .map((attr) => AttributeChip(label: attr))
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        user.bio ?? 'No bio provided.',
                        style: TextStyle(fontSize: 16, color: Colors.grey[800]),
                      ),
                      const SizedBox(height: 120), // Space for FAB
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
