import 'package:flutter/material.dart';
import '../resources/color_manager.dart'; //

class CommonHeader extends StatefulWidget implements PreferredSizeWidget {
  final String title; //
  final String subtitle; //
  final VoidCallback? onBackButtonPressed; //

  const CommonHeader({
    Key? key,
    required this.title,
    required this.subtitle,
    this.onBackButtonPressed,
  }) : super(key: key); //

  @override
  _CommonHeaderState createState() => _CommonHeaderState(); //

  @override
  Size get preferredSize => const Size.fromHeight(200); // Adjust this if header height changes significantly
}

class _CommonHeaderState extends State<CommonHeader> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose(); //
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width; //

    return SizedBox(
      height: widget.preferredSize.height, //
      child: Stack(
        children: [
          // This CustomPaint draws the main blue curved background of the header
          CustomPaint(
            size: Size(screenWidth, widget.preferredSize.height), //
            painter: HeaderCurvePainter(), //
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(51.0, 46.0, 16.0, 10.0),
            // Adjust padding for header content
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, //
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.black,
                      ), //
                      onPressed:
                      widget.onBackButtonPressed ??
                              () => Navigator.pop(context), //
                    ),
                    const SizedBox(width: 8), //
                    Text(
                      widget.title, //
                      style: const TextStyle(
                        color: ColorManager.darkGray,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                //
                Padding(
                  padding: const EdgeInsets.only(left: 40.0), //
                  child: Text(
                    widget.subtitle, //
                    style: const TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 10), // Space below the header content
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// This painter is for the large blue background of the header, not the tab indicator.
class HeaderCurvePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
    Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFEEF6FF),
          Color(0xFF1877F2),
        ], // Light blue gradient
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    // Draw a rectangle instead of a complex path to fill the area with the gradient
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false; // No need to repaint as it's static
}
