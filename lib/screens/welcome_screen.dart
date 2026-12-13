import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';


const Color _primary = Color(0xFF087A45);
const Color _darkGreen = Color(0xFF06452D);
const Color _lime = Color(0xFF91C84E);

class _OnboardingPage {
  const _OnboardingPage(this.headline, this.subtitle);

  final String headline;
  final String subtitle;
}

/// Full-screen photo welcome / onboarding screen.
///
/// Navigation is passed in as callbacks so this file does not need to import
/// the login or register screens.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({
    super.key,
    required this.onLogin,
    required this.onRegister,
    required this.onSkip,
  });

  final VoidCallback onLogin;
  final VoidCallback onRegister;

  /// Skip opens the dashboard in guest mode.
  final VoidCallback onSkip;

  /// Clean background photo (no text or logo baked in).
  static const String backgroundAsset = 'assets/images/welcome_bg.png';

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  static const List<_OnboardingPage> _pages = [
    _OnboardingPage(
      'Your All-in-One Social\nTravel & Booking Platform',
      'Discover destinations, book verified packages,\nand never travel alone again.',
    ),
    _OnboardingPage(
      'Discover Amazing\nDestinations',
      'Browse trips from trusted travel partners\nand find your next adventure.',
    ),
    _OnboardingPage(
      'Meet Travel Buddies',
      'Connect with people who love the same\nplaces and travel styles as you.',
    ),
    _OnboardingPage(
      'Book With Confidence',
      'Choose verified packages and keep all\nyour bookings in one place.',
    ),
  ];

  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _darkGreen,
        body: Stack(
          fit: StackFit.expand,
          children: [
            _background(),
            _overlay(),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 480),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
                              child: Column(
                                children: [
                                  _topBar(),
                                  const SizedBox(height: 8),
                                  _welcomeChip(),
                                  const SizedBox(height: 14),
                                  _headline(),
                                  const Spacer(),
                                  _pager(),
                                  _dots(),
                                  const SizedBox(height: 18),
                                  _getStarted(),
                                  const SizedBox(height: 12),
                                  _signInRow(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _background() {
    return Image.asset(
      WelcomeScreen.backgroundAsset,
      fit: BoxFit.cover,
      alignment: Alignment.center,
      errorBuilder: (_, _, _) => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2E8B7A), _primary, _darkGreen],
          ),
        ),
      ),
    );
  }

  /// Teal haze at the top and dark green at the bottom keep text readable.
  Widget _overlay() {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.0, 0.38, 0.6, 1.0],
          colors: [
            const Color(0xFF1E6F6A).withValues(alpha: 0.55),
            Colors.transparent,
            _darkGreen.withValues(alpha: 0.35),
            _darkGreen.withValues(alpha: 0.92),
          ],
        ),
      ),
    );
  }

  Widget _topBar() {
    return SizedBox(
      height: 156,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 14),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.white.withValues(alpha: 0.65),
                  Colors.white.withValues(alpha: 0.0),
                ],
              ),
            ),
            child: Image.asset(
              'assets/images/travico_logo_transparent.png',
              height: 128,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Text(
                'TRAVICO',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topRight,
            child: TextButton(
              onPressed: widget.onSkip,
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: const Text(
                'Skip',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _welcomeChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.55)),
      ),
      child: const Text(
        'WELCOME TO TRAVICO',
        style: TextStyle(color: Colors.white, fontSize: 14, letterSpacing: 0.6),
      ),
    );
  }

  Widget _headline() {
    const style = TextStyle(
      fontSize: 42,
      height: 1.15,
      fontWeight: FontWeight.w800,
      color: Colors.white,
      shadows: [Shadow(color: Color(0x66000000), blurRadius: 12)],
    );

    return Column(
      children: [
        const Text('Explore.', style: style),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: _lime,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'Connect.',
            style: style.copyWith(
              color: _darkGreen,
              shadows: const [],
            ),
          ),
        ),
        const SizedBox(height: 4),
        const Text('Travel.', style: style),
      ],
    );
  }

  Widget _pager() {
    return SizedBox(
      height: 130,
      child: PageView.builder(
        controller: _controller,
        itemCount: _pages.length,
        onPageChanged: (index) => setState(() => _page = index),
        itemBuilder: (context, index) {
          final page = _pages[index];
          return Column(
            children: [
              Text(
                page.headline,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 23,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                page.subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14.5,
                  height: 1.4,
                  color: Colors.white,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _dots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pages.length, (i) {
        final active = i == _page;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 5),
          height: 10,
          width: active ? 30 : 10,
          decoration: BoxDecoration(
            color: active
                ? _lime
                : Colors.white.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(10),
          ),
        );
      }),
    );
  }

  Widget _getStarted() {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: widget.onRegister,
        style: ElevatedButton.styleFrom(
          backgroundColor: _primary,
          foregroundColor: Colors.white,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Get Started',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            SizedBox(width: 10),
            Icon(Icons.arrow_forward_rounded, size: 22),
          ],
        ),
      ),
    );
  }

  Widget _signInRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Already have an account?',
          style: TextStyle(color: Colors.white, fontSize: 15),
        ),
        TextButton(
          onPressed: widget.onLogin,
          child: const Text(
            'Sign In',
            style: TextStyle(
              color: _lime,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }
}
