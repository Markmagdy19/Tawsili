import 'package:flutter/material.dart';

import '../resources/color_manager.dart';

class TCustomIndicatorPainter extends CustomPainter {
  TCustomIndicatorPainter();

  @override
  void paint(Canvas canvas, Size size) {
    var pathPaint = Paint()..color = Colors.white;
    double dx(double percentage) => size.width * percentage;
    double dy(double percentage) => size.height * percentage;

    var path =
    Path()
      ..moveTo(dx(0), dy(1))
      ..lineTo(dx(1), dy(1))
      ..arcToPoint(
        Offset(dx(0.875), dy(0.5)),
        radius: Radius.circular(30.0),
        clockwise: true,
      )
      ..arcToPoint(
        Offset(dx(0.75), dy(0)),
        radius: Radius.circular(30.0),
        clockwise: false,
      )
      ..lineTo(dx(0.25), dy(0))
      ..arcToPoint(
        Offset(dx(0.125), dy(0.5)),
        radius: Radius.circular(30.0),
        clockwise: false,
      )
      ..arcToPoint(
        Offset(dx(0), dy(1)),
        radius: Radius.circular(30.0),
        clockwise: true,
      );


    canvas.drawPath(path, pathPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class TSelectedCategoryPainter extends CustomPainter {
  final bool isSelected;

  TSelectedCategoryPainter({this.isSelected = false});

  @override
  void paint(Canvas canvas, Size size) {
    var pathPaint = Paint()..color = ColorManager.transparent;

    double dx(double percentage) => size.width * percentage;
    double dy(double percentage) => size.height * percentage;

    var path =
    Path()
      ..moveTo(dx(0), dy(1))
      ..lineTo(dx(1), dy(1))
      ..arcToPoint(
        Offset(dx(0.75), dy(0.75)),
        radius: Radius.circular(30.0),
        clockwise: true,
      )
      ..lineTo(dx(0.75), dy(0.35))
      ..arcToPoint(
        Offset(dx(0.25), dy(0.35)),
        radius: Radius.circular(10.0),
        clockwise: false,
      )
      ..lineTo(dx(0.25), dy(0.75))
      ..arcToPoint(
        Offset(dx(0), dy(1)),
        radius: Radius.circular(30.0),
        clockwise: true,
      );

    canvas.drawPath(path, pathPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}





class TCustomCurvedEdges extends CustomClipper<Path>{
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height);

    final firstCurve = Offset(0, size.height - 20);
    final lastCurve = Offset(50, size.height - 20);
    path.quadraticBezierTo(firstCurve.dx, firstCurve.dy, lastCurve.dx, lastCurve.dy);

    final secondFirstCurve = Offset(0, size.height-20);
    final secondLastCurve = Offset(size.width-30, size.height-20);
    path.quadraticBezierTo(secondFirstCurve.dx, secondFirstCurve.dy, secondLastCurve.dx, secondLastCurve.dy);



    final thirdFirstCurve = Offset(size.width, size.height-20);
    final thirdLastCurve = Offset(size.width, size.height);
    path.quadraticBezierTo(thirdFirstCurve.dx, thirdFirstCurve.dy, thirdLastCurve.dx, thirdLastCurve.dy);

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return true;
  }
}


class TopCurvedEdgesClipper extends CustomClipper<Path> {
  final double radius;

  TopCurvedEdgesClipper({this.radius = 30.0}); // You can adjust this radius

  @override
  Path getClip(Size size) {
    Path path = Path();

    // Start from bottom-left
    path.moveTo(0, size.height);
    // Line to top-left curve start
    path.lineTo(0, radius);
    // Top-left curve
    path.quadraticBezierTo(0, 0, radius, 0);
    // Line across top
    path.lineTo(size.width - radius, 0);
    // Top-right curve
    path.quadraticBezierTo(size.width, 0, size.width, radius);
    // Line to bottom-right
    path.lineTo(size.width, size.height);
    // Close the path back to bottom-left
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}