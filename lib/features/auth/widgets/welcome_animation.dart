import 'dart:math' as math;

import 'package:flutter/material.dart';

const double sceneHeightFactor = 0.36;
const double roadOffset = 0;
const double scrollSpeed = 90;
const double scooterWidthFactor = 0.36;
const double minimumSceneHeight = 180;
const double cityRoadCropFraction = 850 / 3500;
const double roadHeightFactor = 0.2;
const double cityStartSeconds = 8;
const double cityEndSeconds = 11;
const Color welcomeBackgroundColor = Color(0xFF1C4139);

class WelcomeAnimation extends StatefulWidget {
  const WelcomeAnimation({super.key});

  @override
  State<WelcomeAnimation> createState() => _WelcomeAnimationState();
}

class _WelcomeAnimationState extends State<WelcomeAnimation>
    with TickerProviderStateMixin {
  static const _cityAsset = 'assets/images/city_background.jpg';
  static const _villageAsset = 'assets/images/greenery_background.jpg';
  static const _scooterAsset = 'assets/images/Scooter.png';

  late final AnimationController _cityController;
  late final AnimationController _villageController;
  late final AnimationController _scooterController;
  late final AnimationController _bounceController;

  bool _preloadStarted = false;
  bool _imagesReady = false;
  bool _animationsStarted = false;
  bool _scooterStarted = false;
  double _cityTravelDistance = 0;
  Size? _sceneSize;

  @override
  void initState() {
    super.initState();
    _cityController = AnimationController(vsync: this)
      ..addStatusListener(_onCityStatusChanged)
      ..addListener(_onCityProgressChanged);
    _villageController = AnimationController(vsync: this);
    _scooterController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_preloadStarted) return;
    _preloadStarted = true;
    _preloadImages();
  }

  Future<void> _preloadImages() async {
    await Future.wait([
      precacheImage(const AssetImage(_cityAsset), context),
      precacheImage(const AssetImage(_villageAsset), context),
      precacheImage(const AssetImage(_scooterAsset), context),
    ]);
    if (!mounted) return;
    setState(() => _imagesReady = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final size = _sceneSize;
      if (size != null) _startAnimations(size);
    });
  }

  void _onCityProgressChanged() {
    if (_scooterStarted || !_animationsStarted || _sceneSize == null) return;
    final scrollOffset = _cityTravelDistance * _cityController.value;
    if (scrollOffset < _sceneSize!.width) return;
    _scooterStarted = true;
    _scooterController.forward();
    _bounceController.repeat();
  }

  void _onCityStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      _villageController.repeat();
    }
  }

  double _cityCropWidth(Size size) {
    final fullCityWidth = size.height / cityRoadCropFraction * 1.5;
    final cropStart = math.max(0, cityStartSeconds * scrollSpeed - size.width);
    final cropEnd = math.min(
      fullCityWidth,
      math.max(cityEndSeconds * scrollSpeed, cropStart + size.width),
    );
    return (cropEnd - cropStart).ceilToDouble();
  }

  double _cityCropStart(Size size) {
    return math.max(0, cityStartSeconds * scrollSpeed - size.width);
  }

  double _villageImageWidth(double sceneHeight) {
    return (sceneHeight * 1.5).roundToDouble();
  }

  int _villageStride(double sceneHeight) {
    return math.max(1, _villageImageWidth(sceneHeight).round() - 1);
  }

  void _startAnimations(Size size) {
    if (!_imagesReady || _animationsStarted || size.isEmpty) return;
    _animationsStarted = true;

    final cityWidth = _cityCropWidth(size);
    _cityTravelDistance = cityWidth + size.width;
    final villageStride = _villageStride(size.height);
    _cityController.duration = Duration(
      milliseconds: (_cityTravelDistance / scrollSpeed * 1000).round(),
    );
    _villageController.duration = Duration(
      milliseconds: (villageStride / scrollSpeed * 1000).round(),
    );
    _cityController.forward();
  }

  @override
  void dispose() {
    _cityController
      ..removeStatusListener(_onCityStatusChanged)
      ..removeListener(_onCityProgressChanged)
      ..dispose();
    _villageController.dispose();
    _scooterController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Animated healthcare delivery scooter scene',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          final size = Size(width, height);
          _sceneSize = size;

          final fullCityWidth = height / cityRoadCropFraction * 1.5;
          final cityImageHeight = height / cityRoadCropFraction;
          final cityCropStart = _cityCropStart(size);
          final cityCropWidth = _cityCropWidth(size);
          final villageWidth = _villageImageWidth(height);
          final villageStride = _villageStride(height);
          final villageTileWidth = villageStride + 1.0;
          final tileCount = (width / villageStride).ceil() + 2;
          final villageStripWidth = tileCount * villageStride + 1.0;
          final introWidth = cityCropWidth + villageStripWidth;
          final scooterWidth = width * scooterWidthFactor;
          final scooterHeight = scooterWidth * 340 / 370;

          if (!_imagesReady) {
            return ClipRect(
              key: const ValueKey('welcome-scene'),
              child: const ColoredBox(color: welcomeBackgroundColor),
            );
          }

          return ClipRect(
            key: const ValueKey('welcome-scene'),
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                const Positioned.fill(
                  child: ColoredBox(color: welcomeBackgroundColor),
                ),
                AnimatedBuilder(
                  animation: Listenable.merge([
                    _cityController,
                    _villageController,
                  ]),
                  builder: (context, _) {
                    if (_cityController.status != AnimationStatus.completed) {
                      final scrollOffset =
                          _cityTravelDistance * _cityController.value;
                      return _introBackground(
                        left: width - scrollOffset,
                        viewportWidth: width,
                        viewportHeight: height,
                        sequenceWidth: introWidth,
                        cityCropWidth: cityCropWidth,
                        cityCropStart: cityCropStart,
                        fullCityWidth: fullCityWidth,
                        cityImageHeight: cityImageHeight,
                        villageWidth: villageWidth,
                        villageStride: villageStride,
                        villageTileWidth: villageTileWidth,
                        villageCount: tileCount,
                      );
                    }

                    final loopOffset =
                        (_villageController.value * villageStride)
                            .roundToDouble();
                    return _villageBackground(
                      left: -loopOffset,
                      viewportWidth: width,
                      viewportHeight: height,
                      sequenceWidth: villageStripWidth,
                      villageWidth: villageWidth,
                      villageStride: villageStride,
                      villageTileWidth: villageTileWidth,
                      villageCount: tileCount,
                    );
                  },
                ),
                AnimatedBuilder(
                  animation: Listenable.merge([
                    _cityController,
                    _villageController,
                  ]),
                  builder: (context, _) {
                    final scrollDistance =
                        _cityController.status == AnimationStatus.completed
                        ? _cityTravelDistance +
                              _villageController.value * villageStride
                        : _cityTravelDistance * _cityController.value;
                    final revealLeft =
                        _cityController.status == AnimationStatus.completed
                        ? 0.0
                        : math.max(0.0, width - scrollDistance);
                    return Positioned.fill(
                      child: ClipRect(
                        clipper: _SceneRevealClipper(left: revealLeft),
                        child: CustomPaint(
                          key: const ValueKey('welcome-road'),
                          painter: _RoadPainter(scrollDistance: scrollDistance),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    );
                  },
                ),
                AnimatedBuilder(
                  animation: Listenable.merge([
                    _scooterController,
                    _bounceController,
                  ]),
                  builder: (context, _) {
                    final elapsed = _scooterController.value * 12;
                    final left = _scooterLeft(
                      elapsed: elapsed,
                      viewportWidth: width,
                      scooterWidth: scooterWidth,
                    );
                    final bounce = math.sin(
                      _bounceController.value * math.pi * 2,
                    );
                    return Positioned(
                      left: left,
                      bottom: roadOffset + bounce,
                      width: scooterWidth,
                      height: scooterHeight,
                      child: Image.asset(
                        _scooterAsset,
                        key: const ValueKey('welcome-scooter'),
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomCenter,
                        excludeFromSemantics: true,
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  double _scooterLeft({
    required double elapsed,
    required double viewportWidth,
    required double scooterWidth,
  }) {
    if (elapsed < 2) return -scooterWidth;
    if (elapsed < 4) {
      return _lerp(-scooterWidth, viewportWidth * 0.05, (elapsed - 2) / 2);
    }
    return _lerp(
      viewportWidth * 0.05,
      viewportWidth * 0.28,
      ((elapsed - 4) / 8).clamp(0, 1),
    );
  }

  double _lerp(double start, double end, double progress) {
    return start + (end - start) * progress;
  }

  Widget _introBackground({
    required double left,
    required double viewportWidth,
    required double viewportHeight,
    required double sequenceWidth,
    required double cityCropWidth,
    required double cityCropStart,
    required double fullCityWidth,
    required double cityImageHeight,
    required double villageWidth,
    required int villageStride,
    required double villageTileWidth,
    required int villageCount,
  }) {
    return Positioned(
      left: left,
      top: 0,
      child: SizedBox(
        width: viewportWidth,
        height: viewportHeight,
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: sequenceWidth,
          maxWidth: sequenceWidth,
          minHeight: viewportHeight,
          maxHeight: viewportHeight,
          child: SizedBox(
            width: sequenceWidth,
            height: viewportHeight,
            child: Row(
              children: [
                SizedBox(
                  width: cityCropWidth,
                  height: viewportHeight,
                  child: ClipRect(
                    child: OverflowBox(
                      alignment: Alignment.topLeft,
                      minWidth: fullCityWidth,
                      maxWidth: fullCityWidth,
                      minHeight: cityImageHeight,
                      maxHeight: cityImageHeight,
                      child: Transform.translate(
                        offset: Offset(-cityCropStart, 0),
                        child: Image.asset(
                          _cityAsset,
                          key: const ValueKey('welcome-city-background'),
                          width: fullCityWidth,
                          height: cityImageHeight,
                          fit: BoxFit.fitHeight,
                          alignment: Alignment.topLeft,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ),
                ),
                _villageStrip(
                  villageWidth,
                  villageTileWidth,
                  villageStride,
                  viewportHeight,
                  villageCount,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _villageBackground({
    required double left,
    required double viewportWidth,
    required double viewportHeight,
    required double sequenceWidth,
    required double villageWidth,
    required int villageStride,
    required double villageTileWidth,
    required int villageCount,
  }) {
    return Positioned(
      left: left,
      top: 0,
      child: SizedBox(
        width: viewportWidth,
        height: viewportHeight,
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: sequenceWidth,
          maxWidth: sequenceWidth,
          minHeight: viewportHeight,
          maxHeight: viewportHeight,
          child: _villageStrip(
            villageWidth,
            villageTileWidth,
            villageStride,
            viewportHeight,
            villageCount,
          ),
        ),
      ),
    );
  }

  Widget _villageStrip(
    double villageWidth,
    double tileWidth,
    int tileStride,
    double height,
    int count,
  ) {
    return SizedBox(
      width: count * tileStride + 1.0,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var index = 0; index < count; index++)
            Positioned(
              left: (index * tileStride).toDouble(),
              top: 0,
              width: tileWidth,
              height: height,
              child: _villageTile(villageWidth, tileWidth, height, index),
            ),
        ],
      ),
    );
  }

  Widget _villageTile(
    double imageWidth,
    double tileWidth,
    double height,
    int index,
  ) {
    return Image.asset(
      _villageAsset,
      key: ValueKey('welcome-village-$index'),
      width: imageWidth,
      height: height,
      fit: BoxFit.fitHeight,
      alignment: Alignment.bottomLeft,
      excludeFromSemantics: true,
    );
  }
}

class _SceneRevealClipper extends CustomClipper<Rect> {
  const _SceneRevealClipper({required this.left});

  final double left;

  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(left, 0, size.width, size.height);
  }

  @override
  bool shouldReclip(covariant _SceneRevealClipper oldClipper) {
    return oldClipper.left != left;
  }
}

class _RoadPainter extends CustomPainter {
  const _RoadPainter({required this.scrollDistance});

  final double scrollDistance;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final roadTop = size.height * (1 - roadHeightFactor);
    canvas.drawRect(
      Rect.fromLTWH(0, roadTop, size.width, size.height - roadTop),
      Paint()..color = const Color(0xFF465A5A),
    );

    const dashLength = 24.0;
    const dashGap = 18.0;
    const dashPeriod = dashLength + dashGap;
    final phase = scrollDistance % dashPeriod;
    final centerY = roadTop + (size.height - roadTop) / 2;
    final dashPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.square;
    for (var x = -phase; x < size.width; x += dashPeriod) {
      canvas.drawLine(
        Offset(x, centerY),
        Offset(x + dashLength, centerY),
        dashPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RoadPainter oldDelegate) {
    return oldDelegate.scrollDistance != scrollDistance;
  }
}
