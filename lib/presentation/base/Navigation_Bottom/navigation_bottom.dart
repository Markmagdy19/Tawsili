import 'package:flutter/material.dart';

class NavigationBottom extends StatelessWidget {
  final int selectedIndex;

  final Function(int) onItemTapped;

  const NavigationBottom({
    Key? key,

    required this.selectedIndex,

    required this.onItemTapped,
  }) : super(key: key);

  final List<String> _iconImagePaths = const [
    'assets/images/png/home.png',

    'assets/images/png/person_icon.png',

    'assets/images/png/notification.png',

    'assets/images/png/brand-hipchat.png',

    'assets/images/png/list-search.png',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72.0,

      // Height of the navigation bar
      width: 324,

      // Consider making this dynamic based on screen width
      margin: const EdgeInsets.only(left: 54, right: 54, bottom: 26),

      // Margin from edges
      decoration: BoxDecoration(
        color: Colors.black87, // Dark background color

        borderRadius: BorderRadius.circular(30.0), // Rounded corners
      ),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,

        children: List.generate(_iconImagePaths.length, (index) {
          return GestureDetector(
            onTap: () {
              onItemTapped(index);
            },

            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),

              curve: Curves.easeInOut,

              padding:
                  selectedIndex == index
                      ? const EdgeInsets.all(
                        16,
                      ) // Increased padding for a larger circle
                      : const EdgeInsets.symmetric(horizontal: 8, vertical: 0),

              // Original padding for unselected
              decoration:
                  selectedIndex == index
                      ? const BoxDecoration(
                        color: Colors.white,

                        shape: BoxShape.circle,
                      )
                      : null,

              child: Image.asset(
                _iconImagePaths[index],

                color: selectedIndex == index ? Colors.blue : Colors.white,

                // White for selected, lighter white for unselected
                width: 26,

                height: 26,
              ),
            ),
          );
        }),
      ),
    );
  }




}

