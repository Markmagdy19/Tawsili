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
