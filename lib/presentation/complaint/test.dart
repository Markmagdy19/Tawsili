import 'package:flutter/material.dart';

import '../resources/color_manager.dart';
class TCustomIndicatorPainter extends CustomPainter {
  TCustomIndicatorPainter();

  @override
  void paint(Canvas canvas, Size drawingArea) {
    var indicatorPaint = Paint()..color = Colors.white;
    double calculateDx(double percentage) => drawingArea.width * percentage;
    double calculateDy(double percentage) => drawingArea.height * percentage;

    var indicatorPath =
    Path()
      ..moveTo(calculateDx(0), calculateDy(1))
      ..lineTo(calculateDx(1), calculateDy(1))
      ..arcToPoint(
        Offset(calculateDx(0.9), calculateDy(0.5)),
        radius: Radius.circular(35.0),
        clockwise: true,
      )
      ..arcToPoint(
        Offset(calculateDx(0.8), calculateDy(0)),
        radius: Radius.circular(35.0),
        clockwise: false,
      )
      ..lineTo(calculateDx(0.2), calculateDy(0))
      ..arcToPoint(
        Offset(calculateDx(0.1), calculateDy(0.5)),
        radius: Radius.circular(35.0),
        clockwise: false,
      )
      ..arcToPoint(
        Offset(calculateDx(0), calculateDy(1)),
        radius: Radius.circular(35.0),
        clockwise: true,
      );

    canvas.drawPath(indicatorPath, indicatorPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class TSelectedCategoryPainter extends CustomPainter {
  final bool isCategorySelected;

  TSelectedCategoryPainter({this.isCategorySelected = false});

  @override
  void paint(Canvas canvas, Size drawingArea) {
    var shapePaint = Paint()..color = Colors.transparent; // Assuming ColorManager.transparent is equivalent to Colors.transparent

    double calculateDx(double percentage) => drawingArea.width * percentage;
    double calculateDy(double percentage) => drawingArea.height * percentage;

    var categoryShapePath =
    Path()
      ..moveTo(calculateDx(0), calculateDy(1))
      ..lineTo(calculateDx(1), calculateDy(1))
      ..arcToPoint(
        Offset(calculateDx(0.75), calculateDy(0.75)),
        radius: Radius.circular(30.0),
        clockwise: true,
      )
      ..lineTo(calculateDx(0.75), calculateDy(0.35))
      ..arcToPoint(
        Offset(calculateDx(0.25), calculateDy(0.35)),
        radius: Radius.circular(10.0),
        clockwise: false,
      )
      ..lineTo(calculateDx(0.25), calculateDy(0.75))
      ..arcToPoint(
        Offset(calculateDx(0), calculateDy(1)),
        radius: Radius.circular(30.0),
        clockwise: true,
      );

    canvas.drawPath(categoryShapePath, shapePaint);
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

    path.moveTo(0, size.height);
    path.lineTo(0, radius);
    path.quadraticBezierTo(0, 0, radius, 0);
    path.lineTo(size.width - radius, 0);
    path.quadraticBezierTo(size.width, 0, size.width, radius);
    path.lineTo(size.width, size.height);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}