import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Dem',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: TextWheel3D(
            texts: const ["LIVE TRAIN TRACKING", "ETA PREDICTION", "TRAIN ALERT", "COMMUNITY FEED", "FREE BOOKS"],
            height: 200,
            fontSize: 20,
            scrollDuration: const Duration(milliseconds: 600),
            pauseDuration: const Duration(milliseconds: 1500),
            textColor: Colors.black87,
            wheelRadius: 40,
          ),
        ),
      ),
    );
  }
}

/// A 3D scrolling text wheel widget with customizable appearance and timing
class TextWheel3D extends StatefulWidget {
  /// List of text items to display in the wheel
  final List<String> texts;

  /// Height of the wheel container
  final double height;

  /// Font size of the text
  final double fontSize;

  /// Duration of the scroll animation
  final Duration scrollDuration;

  /// Duration to pause when text is at front
  final Duration pauseDuration;

  /// Color of the text
  final Color textColor;

  /// Radius of the wheel (affects spacing between items)
  final double wheelRadius;

  /// Font weight of the text
  final FontWeight fontWeight;

  /// Letter spacing of the text
  final double letterSpacing;

  const TextWheel3D({
    super.key,
    required this.texts,
    this.height = 200,
    this.fontSize = 20,
    this.scrollDuration = const Duration(milliseconds: 600),
    this.pauseDuration = const Duration(milliseconds: 1500),
    this.textColor = Colors.black87,
    this.wheelRadius = 40,
    this.fontWeight = FontWeight.bold,
    this.letterSpacing = 1,
  });

  @override
  State<TextWheel3D> createState() => _TextWheel3DState();
}

class _TextWheel3DState extends State<TextWheel3D>
    with SingleTickerProviderStateMixin {
  late AnimationController animController;
  int currentStep = 0;

  @override
  void initState() {
    super.initState();
    animController = AnimationController(
      vsync: this,
      duration: widget.scrollDuration,
    );

    animController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Future.delayed(widget.pauseDuration, () {
          if (mounted) {
            setState(() {
              currentStep++;
            });
            animController.reset();
            animController.forward();
          }
        });
      }
    });

    animController.forward();
  }

  @override
  void dispose() {
    animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: AnimatedBuilder(
        animation: animController,
        builder: (context, child) {
          final curvedValue = Curves.easeInOut.transform(animController.value);
          final scrollOffset = currentStep + curvedValue;

          return Stack(
            alignment: Alignment.center,
            children: List.generate(widget.texts.length * 3, (i) {
              final index = i % widget.texts.length;
              double position = (i - scrollOffset) % widget.texts.length;

              if (position > widget.texts.length / 2) {
                position -= widget.texts.length;
              }

              return _buildWheelItem(widget.texts[index], position);
            }),
          );
        },
      ),
    );
  }

  Widget _buildWheelItem(String text, double position) {
    final angle = position * (pi / 3);
    final offsetY = sin(angle) * widget.wheelRadius;
    final depth = cos(angle);
    final scale = 0.6 + (depth * 0.4);
    final blur = (1 - depth.abs()) * 8;
    final opacity = depth > 0 ? (0.3 + (depth * 0.7)) : 0.0;

    if (depth < -0.1) {
      return const SizedBox.shrink();
    }

    return Transform.translate(
      offset: Offset(0, offsetY),
      child: Transform.scale(
        scale: scale.clamp(0.6, 1.0),
        child: Transform(
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(angle * 0.3),
          alignment: Alignment.center,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(
              sigmaX: blur.clamp(0, 10),
              sigmaY: blur.clamp(0, 10),
            ),
            child: Opacity(
              opacity: opacity.clamp(0.0, 1.0),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: widget.fontSize,
                  fontWeight: widget.fontWeight,
                  color: widget.textColor,
                  letterSpacing: widget.letterSpacing,
                  shadows: depth > 0.5
                      ? [
                    Shadow(
                      color: Colors.black.withOpacity(0.2),
                      offset: const Offset(0, 4),
                      blurRadius: 8,
                    ),
                  ]
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}