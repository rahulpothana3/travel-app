import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

/// Full-screen illustrated backdrop used behind the traveller tabs and the
/// login / register screens.
///
/// If the image asset is missing, a soft sky-to-mint gradient is shown instead
/// so the app never breaks.
class AppBackground extends StatelessWidget {
  const AppBackground({
    super.key,
    required this.child,
    this.asset = defaultAsset,
  });

  static const String defaultAsset = 'assets/images/app_background.jpeg';
  static const String homeAsset = 'assets/images/home_background.jpeg';

  final Widget child;
  final String asset;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFD9EBF2), Color(0xFFF3F1E2), Color(0xFFCFE4D3)],
            ),
          ),
        ),
        Image.asset(
          asset,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
        child,
      ],
    );
  }
}

class _NavItem {
  const _NavItem(this.icon, this.selectedIcon, this.label);

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Floating frosted-glass bottom navigation bar with a green pill for the
/// selected tab.
class GlassNavBar extends StatelessWidget {
  const GlassNavBar({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  static const Color _selectedGreen = Color(0xFF06543A);

  static const List<_NavItem> _items = [
    _NavItem(Icons.home_outlined, Icons.home_rounded, 'Home'),
    _NavItem(Icons.explore_outlined, Icons.explore, 'Explore'),
    _NavItem(
      Icons.confirmation_number_outlined,
      Icons.confirmation_number,
      'Bookings',
    ),
    _NavItem(Icons.handshake_outlined, Icons.handshake, 'Connect'),
    _NavItem(Icons.person_outline, Icons.person, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(36),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              height: 72,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF3E5F52).withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(36),
                border: Border.all(color: Colors.white.withValues(alpha: 0.45)),
              ),
              child: Row(
                children: [
                  for (var i = 0; i < _items.length; i++)
                    Expanded(
                      flex: i == selectedIndex ? 6 : 4,
                      child: _buildItem(i),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItem(int index) {
    final item = _items[index];
    final selected = index == selectedIndex;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(index),
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            height: 58,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? _selectedGreen : Colors.transparent,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  selected ? item.selectedIcon : item.icon,
                  color: Colors.white,
                  size: 24,
                ),
                const SizedBox(height: 2),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sunset mountain photo for the top of the Home screen.
///
/// It is meant to scroll with the Home content. The photo stays sharp down to
/// the quick-action buttons, then blends into a blurred, hazy, cloudy fade so
/// the rest of the page sits on the soft pastel background.
///
/// Tune [height] and the stops in [build] to move where the fade happens.
class HomeHeroBackdrop extends StatelessWidget {
  const HomeHeroBackdrop({super.key});

  /// Total height of the photo plus its fade, in logical pixels.
  static const double height = 880;

  Widget _photo() {
    return Image.asset(
      AppBackground.homeAsset,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      errorBuilder: (_, _, _) => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF6B26B), Color(0xFFFBE3C2), Color(0x00FBE3C2)],
          ),
        ),
      ),
    );
  }

  Widget _fade(Widget child, List<Color> colors, List<double> stops) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
        stops: stops,
      ).createShader(bounds),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    const clear = Colors.transparent;

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Blurred copy: fades in as the sharp photo fades out.
          _fade(
            ClipRect(
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: _photo(),
              ),
            ),
            const [clear, clear, Colors.white, clear],
            const [0.0, 0.58, 0.82, 1.0],
          ),
          // Sharp photo: visible at the top, fading away lower down.
          _fade(
            _photo(),
            const [Colors.white, Colors.white, clear],
            const [0.0, 0.66, 0.9],
          ),
          // Soft white haze so the transition feels like clouds.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  clear,
                  clear,
                  Colors.white.withValues(alpha: 0.5),
                  clear,
                ],
                stops: const [0.0, 0.6, 0.85, 1.0],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
