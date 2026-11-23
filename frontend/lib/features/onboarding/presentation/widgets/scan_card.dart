import 'package:flutter/material.dart';

/// كارت صورة الوش مع خط scan بيروح ويرجع وزوايا السكنر
class ScanCard extends StatefulWidget {
  const ScanCard({super.key});

  @override
  State<ScanCard> createState() => _ScanCardState();
}

class _ScanCardState extends State<ScanCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scan;

  static const _violet = Color(0xFFA855F7);
  static const _pink = Color(0xFFEC5F8F);

  @override
  void initState() {
    super.initState();
    _scan = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scan.dispose();
    super.dispose();
  }

  // 👇 دالة بتعمل زاوية من زوايا السكنر (تم تعديلها عشان تقبل null) 👇
  Widget _buildCorner({
    double? top,
    double? left,
    double? right,
    double? bottom,
    required BorderSide topSide,
    required BorderSide leftSide,
    required BorderSide rightSide,
    required BorderSide bottomSide,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          border: Border(
            top: topSide,
            left: leftSide,
            right: rightSide,
            bottom: bottomSide,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: 250 / 266,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/images/onboarding1.png', fit: BoxFit.cover),

            // 👇 زوايا السكنر (Scanner Corners) 👇
            _buildCorner(
              top: 16,
              left: 16,
              right: null,
              bottom: null,
              topSide: const BorderSide(color: _violet, width: 3),
              leftSide: const BorderSide(color: _violet, width: 3),
              rightSide: BorderSide.none,
              bottomSide: BorderSide.none,
            ),
            _buildCorner(
              top: 16,
              left: null,
              right: 16,
              bottom: null,
              topSide: const BorderSide(color: _violet, width: 3),
              rightSide: const BorderSide(color: _violet, width: 3),
              leftSide: BorderSide.none,
              bottomSide: BorderSide.none,
            ),
            _buildCorner(
              top: null,
              left: 16,
              right: null,
              bottom: 16,
              bottomSide: const BorderSide(color: _violet, width: 3),
              leftSide: const BorderSide(color: _violet, width: 3),
              topSide: BorderSide.none,
              rightSide: BorderSide.none,
            ),
            _buildCorner(
              top: null,
              left: null,
              right: 16,
              bottom: 16,
              bottomSide: const BorderSide(color: _violet, width: 3),
              rightSide: const BorderSide(color: _violet, width: 3),
              topSide: BorderSide.none,
              leftSide: BorderSide.none,
            ),

            // خط السكنر المتحرك
            LayoutBuilder(
              builder: (context, box) {
                const glowHeight = 70.0;
                return AnimatedBuilder(
                  animation: _scan,
                  builder: (context, _) {
                    final curved = Curves.easeInOut.transform(_scan.value);
                    final y = curved * (box.maxHeight - glowHeight);
                    return Stack(
                      children: [
                        Positioned(
                          top: y,
                          left: 0,
                          right: 0,
                          height: glowHeight,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  _violet.withOpacity(0.0),
                                  _violet.withOpacity(0.35),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: y + glowHeight - 1.5,
                          left: 0,
                          right: 0,
                          height: 2,
                          child: const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [_violet, _pink],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
