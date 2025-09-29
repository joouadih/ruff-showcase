import 'package:flutter/material.dart';
import 'package:ruff/colors.dart';
import 'package:ruff/models/Dog.dart';
import 'package:ruff/widgets/profile/DogDetailPage.dart';
import 'package:ruff/widgets/utils/AttributeChip.dart';

class DogCard extends StatelessWidget {
  final Dog dog;

  const DogCard({super.key, required this.dog});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 400),
            pageBuilder: (_, animation, __) => FadeTransition(
              opacity: animation,
              child: DogDetailPage(dog: dog),
            ),
          ),
        );
      },
      child: Card(
        color: RuffColors.furnado,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 6,
        child: Stack(
          children: [
            Hero(
              tag: '${dog.name}_${dog.imageUrl}',
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                child: Image.network(
                  dog.imageUrl,
                  width: double.infinity,
                  height: 320,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              bottom: MediaQuery.of(context).size.height * 0.01,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      dog.name,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(color: RuffColors.muddyPaws, fontSize: 24),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        AttributeChip(label: dog.breed), // always show breed
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
