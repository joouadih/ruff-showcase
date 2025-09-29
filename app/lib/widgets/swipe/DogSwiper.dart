import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:provider/provider.dart';
import 'package:ruff/colors.dart';
import 'package:ruff/controllers/auth_controller.dart';
import 'package:ruff/https/dogRequests.dart';
import 'package:ruff/models/Dog.dart';
import 'package:ruff/providers/UserProvider.dart';
import 'package:ruff/widgets/swipe/ActionButtons.dart';
import 'package:ruff/widgets/swipe/DogCard.dart';
import 'package:ruff/providers/DogProvider.dart';

class DogSwiper extends StatefulWidget {
  const DogSwiper({super.key, this.onDataSent});

  final Function(String)? onDataSent;

  @override
  State<DogSwiper> createState() => _DogSwiperState();
}

class _DogSwiperState extends State<DogSwiper> {
  late CardSwiperController _swiperController;

  @override
  void initState() {
    super.initState();
    _swiperController = CardSwiperController();
  }

  @override
  Widget build(BuildContext context) {
    final token = context.read<AuthController>().token;
    final user = context.watch<UserProvider>().user;

    return Consumer<DogProvider>(
      builder: (context, dogProvider, child) {
        final dogs = dogProvider.dogs;

        if (dogs.isEmpty || token == null) {
          return Center(
            child: Text(
              "No pups left 😎",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: RuffColors.forest,
                fontSize: 24,
              ),
            ),
          );
        }

        bool onSwipe(
          int previousIndex,
          int? currentIndex,
          CardSwiperDirection direction,
        ) {
          if (user == null || user.isSeller) return true;

          final dog = dogs[previousIndex];
          _handleSwipe(dog, direction, token);
          return true;
        }

        return Stack(
          children: [
            Center(
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.6,
                width: MediaQuery.of(context).size.width * 0.9,
                child: CardSwiper(
                  controller: _swiperController,
                  cardsCount: dogs.length,
                  cardBuilder: (context, index, realIndex, totalCount) {
                    final dog = dogs[index];
                    return DogCard(dog: dog);
                  },
                  numberOfCardsDisplayed: dogs.length >= 3 ? 3 : dogs.length,
                  onSwipe: onSwipe,
                ),
              ),
            ),
            if (user != null && !user.isSeller)
              ActionButtons(
                onCancel: () =>
                    _swiperController.swipe(CardSwiperDirection.left),
                onLike: () =>
                    _swiperController.swipe(CardSwiperDirection.right),
              ),
          ],
        );
      },
    );
  }

  void _handleSwipe(Dog dog, CardSwiperDirection direction, String token) {
    final like = direction == CardSwiperDirection.right;
    debugPrint('Dog ${dog.id} swiped ${direction.name}, like=$like');

    DogRequest.swipeDog(dog.id, like, token);

    Provider.of<DogProvider>(context, listen: false).removeDog(dog);
  }
}
