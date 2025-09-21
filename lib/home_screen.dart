import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final AnimationController _expandController;
  late final Animation<double> _sizeAnimation;
  late final Animation<double> _fadeAnimation;
  bool _isExpanded = false;
  int _selectedSegment = 0;
  late final TextEditingController _priceController;
  late final AnimationController _progressController;
  late Animation<double> _progressAnimation;
  final double _minPrice = 0;
  final double _maxPrice = 10000;
  double _currentProgress = 0;
  late final AnimationController _ctaPressController;
  late final Animation<double> _ctaPressScale;

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _sizeAnimation = CurvedAnimation(
      parent: _expandController,
      curve: Curves.easeInOutCubic,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _expandController,
      curve: const Interval(0.35, 1.0, curve: Curves.easeIn),
    );
    _priceController = TextEditingController(
      text: _minPrice.toStringAsFixed(0),
    );
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _progressAnimation = AlwaysStoppedAnimation(_currentProgress);

    _ctaPressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      reverseDuration: const Duration(milliseconds: 140),
    );
    _ctaPressScale = Tween<double>(
      begin: 1.0,
      end: 0.94,
    ).chain(CurveTween(curve: Curves.easeOut)).animate(_ctaPressController);
  }

  void _toggle() {
    setState(() => _isExpanded = !_isExpanded);
    if (_isExpanded) {
      _expandController.forward();
    } else {
      _expandController.reverse();
    }
  }

  @override
  void dispose() {
    _expandController.dispose();
    _priceController.dispose();
    _progressController.dispose();
    _ctaPressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          'Smart Hotel Booking',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: _toggle,
              child: AnimatedBuilder(
                animation: _expandController,
                builder: (context, _) {
                  final collapsedImageHeight = 200.0;
                  final expandedImageHeight = 240.0;

                  final imageHeight =
                      collapsedImageHeight +
                      (expandedImageHeight - collapsedImageHeight) *
                          _sizeAnimation.value;

                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: Colors.black12, blurRadius: 10),
                      ],
                      color: Colors.white,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        SizedBox(
                          height: imageHeight,
                          width: double.infinity,
                          child: Image.asset(
                            'assets/images/hotel.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                        // SizeTransition for details
                        ClipRect(
                          child: Align(
                            heightFactor: _sizeAnimation.value,
                            alignment: Alignment.topCenter,
                            child: FadeTransition(
                              opacity: _fadeAnimation,
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: _buildHotelDetails(),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            _buildSegmentedControl(),
            const SizedBox(height: 20),
            if (_selectedSegment == 0) _buildOffersContent(),
            if (_selectedSegment == 1) _buildReviewsContent(),
            _buildPriceRange(),
            const SizedBox(height: 24),
            _buildBookNowButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHotelDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'Grand Hyatt Manila',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            Row(
              children: List.generate(5, (index) {
                return Icon(
                  Icons.star_border,
                  color: Colors.amber[600],
                  size: 20,
                );
              }),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Deluxe King Room',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Deluxe King Room with amazing city view',
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildSegmentedControl() {
    final List<String> segments = ['Offers', 'Guest Reviews'];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: List.generate(segments.length, (index) {
            final isSelected = _selectedSegment == index;
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedSegment = index;
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow:
                        isSelected
                            ? [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ]
                            : null,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    segments[index],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected ? Colors.black87 : Colors.grey[600],
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildOffersContent() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.asset(
            'assets/images/image2.png',
            fit: BoxFit.cover,
            width: double.infinity,
            height: 200,
          ),
        ),
        Positioned(
          bottom: 10,
          right: 10,
          left: 10,
          child: Column(
            children: [
              Text(
                '20% off this weekend!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Book now and save big on your stay.',
                style: TextStyle(color: Colors.white70, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReviewsContent() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildReviewItem(
            'John D.',
            'Amazing stay, highly recommend the spa!',
            3,
          ),
          const Divider(height: 24),
          _buildReviewItem(
            'Sarah K.',
            'Great service, room was very clean.',
            4,
          ),
        ],
      ),
    );
  }

  Widget _buildReviewItem(String name, String review, int rating) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: Colors.grey[300],
          child: Text(
            name[0],
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  Row(
                    children: List.generate(rating, (index) {
                      return Icon(
                        Icons.star_border,
                        color: Colors.green,
                        size: 14,
                      );
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                review,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRange() {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Price Range',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _priceController,
            decoration: InputDecoration(
              hintText: 'Enter your budget',
              prefixIcon: const Icon(Icons.attach_money),

              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            keyboardType: TextInputType.number,
            onChanged: _onBudgetChanged,
          ),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: _progressAnimation,
            builder: (context, _) {
              return Semantics(
                label: 'Budget progress',
                value:
                    '${(_progressAnimation.value * 100).toStringAsFixed(0)} percent',
                child: LinearProgressIndicator(
                  value: _progressAnimation.value,
                  minHeight: 8,
                  backgroundColor: Colors.grey[200],
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
              );
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                '\$0',
                style: TextStyle(fontSize: 14, color: Colors.black87),
              ),
              Text(
                '\$10k',
                style: TextStyle(fontSize: 14, color: Colors.black87),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _onBudgetChanged(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    double parsed = digits.isEmpty ? _minPrice : double.parse(digits);
    parsed = parsed.clamp(_minPrice, _maxPrice);

    final targetProgress = (parsed - _minPrice) / (_maxPrice - _minPrice);

    _progressController.stop();
    final tween = Tween<double>(
      begin: _currentProgress,
      end: targetProgress,
    ).chain(CurveTween(curve: Curves.easeInOut));
    _progressAnimation = tween.animate(_progressController)..addListener(() {
      setState(() {});
    });
    _progressController
      ..reset()
      ..forward();

    _currentProgress = targetProgress;

    final sanitized = parsed.toStringAsFixed(0);
    if (_priceController.text != sanitized) {
      _priceController.value = TextEditingValue(
        text: sanitized,
        selection: TextSelection.collapsed(offset: sanitized.length),
      );
    }
  }

  Widget _buildBookNowButton() {
    final bool enabled =
        _currentProgress > 0 || _priceController.text.isNotEmpty;

    return Center(
      child: GestureDetector(
        onTapDown: (d) {
          if (enabled) _ctaPressController.forward();
        },
        onTapCancel: () {
          if (enabled) _ctaPressController.reverse();
        },
        onTapUp: (d) {
          if (enabled) _ctaPressController.reverse();
        },
        child: AnimatedBuilder(
          animation: _ctaPressScale,
          builder: (context, child) {
            return Transform.scale(
              scale: _ctaPressScale.value,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                width: double.infinity,
                height: 64,
                decoration: BoxDecoration(
                  gradient:
                      enabled
                          ? const LinearGradient(
                            colors: [Color(0xFF0D6EFD), Color(0xFF0A58CA)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                          : LinearGradient(
                            colors: [
                              Colors.blueGrey.shade200,
                              Colors.blueGrey.shade300,
                            ],
                          ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow:
                      enabled
                          ? [
                            BoxShadow(
                              color: const Color(0xFF0D6EFD).withOpacity(0.35),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ]
                          : [],
                ),
                clipBehavior: Clip.antiAlias,
                child: Center(
                  child: Text(
                    'Book Now',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
