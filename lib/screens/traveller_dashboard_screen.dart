import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'traveller_profile_screen.dart';
import 'booking_checkout_screen.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'dart:ui' show ImageFilter;

import '../widgets/app_background.dart';

// --------------------------------------------------
// TRAVEL TOGETHER - PREMIUM BLUE THEME
// --------------------------------------------------

const Color primaryBlue = Color(0xFF087A45);
const Color secondaryBlue = Color(0xFF123D2B);
const Color lightBlue = Color(0xFFEAF5EC);
const Color pageBackground = Color(0xFFFAFBF7);
const Color darkNavy = Color(0xFF123D2B);
const Color mutedText = Color(0xFF718477);

/// Slightly translucent white so the illustrated background shows through.
const Color cardGlass = Color(0xE6FFFFFF);

// --------------------------------------------------
// HOME SCREEN WITH RESPONSIVE NAVIGATION
// --------------------------------------------------

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.isGuest = false, this.onLoginRequired});

  /// True when opened from the welcome screen's Skip button (not signed in).
  final bool isGuest;

  /// Called when a guest taps something that needs an account.
  final VoidCallback? onLoginRequired;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  void changeTab(int index) {
    if (index < 0 || index > 4) return;

    // Guests can only browse Home and Explore.
    if (widget.isGuest && index > 1) {
      widget.onLoginRequired?.call();
      return;
    }

    setState(() {
      selectedIndex = index;
    });
  }

  Widget getCurrentScreen() {
    switch (selectedIndex) {
      case 0:
        return HomeDashboard(
          onExplore: () => changeTab(1),
          onConnect: () => changeTab(3),
          onLoginRequired: widget.isGuest ? widget.onLoginRequired : null,
        );
      case 1:
        return ExploreTripsScreen(
          onLoginRequired: widget.isGuest ? widget.onLoginRequired : null,
        );
      case 2:
        return const BookingsScreen();
      case 3:
        return const ConnectScreen();
      case 4:
        return const TravellerProfileScreen();
      default:
        return HomeDashboard(
          onExplore: () => changeTab(1),
          onConnect: () => changeTab(3),
          onLoginRequired: widget.isGuest ? widget.onLoginRequired : null,
        );
    }
  }

  Widget _withGuestBanner(Widget child) {
    if (!widget.isGuest) return child;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: const Color(0xFFEAF5EC),
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
            child: Row(
              children: [
                const Icon(Icons.explore_outlined, size: 18, color: primaryBlue),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'You are browsing as a guest.',
                    style: TextStyle(
                      color: darkNavy,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: widget.onLoginRequired,
                  child: const Text('Login'),
                ),
              ],
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }

  final List<NavigationDestination> destinations = const [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home, color: primaryBlue),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(Icons.explore_outlined),
      selectedIcon: Icon(Icons.explore, color: primaryBlue),
      label: 'Explore',
    ),
    NavigationDestination(
      icon: Icon(Icons.calendar_month_outlined),
      selectedIcon: Icon(Icons.calendar_month, color: primaryBlue),
      label: 'Bookings',
    ),
    NavigationDestination(
      icon: Icon(Icons.people_outline),
      selectedIcon: Icon(Icons.people, color: primaryBlue),
      label: 'Connect',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person, color: primaryBlue),
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      asset: AppBackground.defaultAsset,
      child: Scaffold(
      backgroundColor: Colors.transparent,
      body: _withGuestBanner(LayoutBuilder(
        builder: (context, constraints) {
          final bool wideScreen = constraints.maxWidth >= 600;

          if (wideScreen) {
            return Row(
              children: [
                NavigationRail(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: changeTab,
                  backgroundColor: Colors.white,
                  indicatorColor: lightBlue,
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home, color: primaryBlue),
                      label: Text('Home'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.explore_outlined),
                      selectedIcon: Icon(Icons.explore, color: primaryBlue),
                      label: Text('Explore'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.calendar_month_outlined),
                      selectedIcon: Icon(Icons.luggage, color: primaryBlue),
                      label: Text('Bookings'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.people_outline),
                      selectedIcon: Icon(Icons.people, color: primaryBlue),
                      label: Text('Connect'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person, color: primaryBlue),
                      label: Text('Profile'),
                    ),
                  ],
                ),
                const VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: Color(0xFFE2EBE3),
                ),
                Expanded(child: getCurrentScreen()),
              ],
            );
          }

          return getCurrentScreen();
        },
      )),
      bottomNavigationBar: LayoutBuilder(
        builder: (context, constraints) {
          if (MediaQuery.of(context).size.width >= 600) {
            return const SizedBox.shrink();
          }

          return GlassNavBar(
            selectedIndex: selectedIndex,
            onChanged: changeTab,
          );
        },
      ),
    ));
  }
}

// --------------------------------------------------
// REUSABLE SECTION TITLE
// --------------------------------------------------

class SectionTitle extends StatelessWidget {
  final String title;
  final String? actionText;
  final VoidCallback? onAction;

  const SectionTitle({
    super.key,
    required this.title,
    this.actionText,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: darkNavy,
            ),
          ),
        ),
        if (actionText != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              actionText!,
              style: const TextStyle(
                color: primaryBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

// --------------------------------------------------
// HOME DASHBOARD
// --------------------------------------------------

/// Greets the signed-in traveller by their saved name, e.g. Hello, Mohan Sai.
/// Guests (not signed in) just see "Hello! 👋".
class _GreetingName extends StatelessWidget {
  const _GreetingName();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      color: darkNavy,
      fontSize: 17,
      fontWeight: FontWeight.w600,
    );

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Text('Hello! 👋', style: style);

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        final stored =
            snapshot.data?.data()?['fullName']?.toString().trim() ?? '';
        final name = stored.isNotEmpty ? stored : (user.displayName ?? '').trim();

        return Text(
          name.isEmpty ? 'Hello! 👋' : 'Hello, $name! 👋',
          style: style,
        );
      },
    );
  }
}

class HomeDashboard extends StatelessWidget {
  final VoidCallback onExplore;
  final VoidCallback onConnect;
  final VoidCallback? onLoginRequired;

  const HomeDashboard({
    super.key,
    required this.onExplore,
    required this.onConnect,
    this.onLoginRequired,
  });

  @override
  Widget build(BuildContext context) {
    // No SafeArea here: the hero photo should reach the very top of the
    // screen, so the status-bar height is added to the top padding instead.
    final topInset = MediaQuery.paddingOf(context).top;

    return ListView(
      padding: EdgeInsets.fromLTRB(18, 18 + topInset, 18, 28),
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            // Scrolls with the content, so it moves away as you scroll down.
            Positioned(
              top: -(18 + topInset),
              left: -18,
              right: -18,
              height: HomeHeroBackdrop.height,
              child: const HomeHeroBackdrop(),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
          const BrandHeader(),
          const _GreetingName(),
          const Text(
            'Where do you \nwant to explore?',
            style: TextStyle(
              color: darkNavy,
              fontSize: 25,
              height: 1.2,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),

          InkWell(
            onTap: onExplore,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 17),
              decoration: BoxDecoration(
                color: cardGlass,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Row(
                children: [
                  Icon(Icons.search, color: primaryBlue, size: 25),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Search destinations, packages...',
                      style: TextStyle(color: mutedText, fontSize: 14),
                    ),
                  ),
                  Icon(Icons.tune, color: primaryBlue),
                ],
              ),
            ),
          ),

          const SizedBox(height: 23),

          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(
            padding: const EdgeInsets.all(21),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  primaryBlue.withValues(alpha: 0.82),
                  secondaryBlue.withValues(alpha: 0.68),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white.withValues(alpha: 0.30)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MAKE MEMORIES TOGETHER',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Discover places.\nMeet travel buddies.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Find your next journey and the people to share it with.',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: onExplore,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: primaryBlue,
                  ),
                  child: const Text(
                    'Explore Trips',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
            ),
          ),

          const SizedBox(height: 12),
          Row(
            children: [
              QuickAction(
                icon: Icons.edit_calendar_outlined,
                title: 'Create a Trip',
                onTap:
                    onLoginRequired ??
                    () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Create a Trip is coming soon.'),
                      ),
                    ),
              ),
              const SizedBox(width: 10),
              QuickAction(
                icon: Icons.groups_outlined,
                title: 'Find Travel Buddies',
                onTap: onConnect,
              ),
            ],
          ),
          const SizedBox(height: 25),

          SectionTitle(
            title: 'Popular Destinations',
            actionText: 'See all',
            onAction: onExplore,
          ),
          const SizedBox(height: 12),

          SizedBox(
            height: 155,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: const [
                DestinationCard(
                  name: 'Goa',
                  subtitle: 'Beaches & fun',
                  icon: Icons.beach_access,
                  color: Color(0xFFEAF5EC),
                ),
                DestinationCard(
                  name: 'Manali',
                  subtitle: 'Mountains',
                  icon: Icons.landscape,
                  color: Color(0xFFEAF5EC),
                ),
                DestinationCard(
                  name: 'Jaipur',
                  subtitle: 'Royal heritage',
                  icon: Icons.account_balance,
                  color: Color(0xFFFFEBDD),
                ),
                DestinationCard(
                  name: 'Kerala',
                  subtitle: 'Nature & backwaters',
                  icon: Icons.forest,
                  color: Color(0xFFEAF5EC),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          SectionTitle(
            title: 'Recommended Trips',
            actionText: 'Explore all',
            onAction: onExplore,
          ),
          const SizedBox(height: 12),

          const RecommendedPackages(),

          const SizedBox(height: 25),

          SectionTitle(
            title: 'Find Your Travel Buddies',
            actionText: 'Connect',
            onAction: onConnect,
          ),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cardGlass,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2EBE3)),
            ),
            child: Row(
              children: [
                Container(
                  height: 55,
                  width: 55,
                  decoration: BoxDecoration(
                    color: lightBlue,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.groups, color: primaryBlue, size: 30),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Travel is better together',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: darkNavy,
                          fontSize: 15,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Meet people travelling to the same destination.',
                        style: TextStyle(color: mutedText, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onConnect,
                  icon: const Icon(
                    Icons.arrow_forward_ios,
                    color: primaryBlue,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF5EC),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                Icon(Icons.shield_outlined, color: Color(0xFF087A45), size: 29),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Travel smart. Stay connected. Look out for each other.',
                    style: TextStyle(
                      color: Color(0xFF087A45),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

// --------------------------------------------------
// DESTINATION CARD
// --------------------------------------------------

class DestinationCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final IconData icon;
  final Color color;

  const DestinationCard({
    super.key,
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 135,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, size: 36, color: primaryBlue),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: darkNavy,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(color: mutedText, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// TRIP CARD
// --------------------------------------------------


class RecommendedPackages extends StatelessWidget {
  const RecommendedPackages({super.key});

  String _price(dynamic value, dynamic currency) {
    final amount = value is num ? value.toStringAsFixed(0) : '—';
    final code = currency?.toString() ?? 'INR';
    final symbol = code == 'INR' ? '₹' : '$code ';
    return '$symbol$amount';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('travel_packages')
          .where('status', isEqualTo: 'published')
          .limit(6)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const EmptyState(
            icon: Icons.cloud_off_outlined,
            title: 'Packages unavailable',
            subtitle: 'Please try again in a little while.',
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(22),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final packages = snapshot.data?.docs ?? [];
        if (packages.isEmpty) {
          return const EmptyState(
            icon: Icons.luggage_outlined,
            title: 'No trips published yet',
            subtitle: 'New partner packages will appear here.',
          );
        }
        return Column(
          children: packages.map((doc) {
            final data = doc.data();
            final days = data['durationDays'] is num
                ? (data['durationDays'] as num).toInt()
                : 0;
            final nights = data['durationNights'] is num
                ? (data['durationNights'] as num).toInt()
                : 0;
            return TripCard(
              name: data['title']?.toString() ?? 'Travel Package',
              location: data['destination']?.toString() ?? '',
              duration: '$days Days / $nights Nights',
              price: _price(data['price'], data['currency']),
              icon: Icons.landscape_outlined,
              tag: data['category']?.toString() ?? 'Featured trip',
              color: const Color(0xFFEAF5EC),
            );
          }).toList(),
        );
      },
    );
  }
}

class TripCard extends StatelessWidget {
  final String name;
  final String location;
  final String duration;
  final String price;
  final String tag;
  final IconData icon;
  final Color color;

  const TripCard({
    super.key,
    required this.name,
    required this.location,
    required this.duration,
    required this.price,
    required this.icon,
    required this.tag,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: cardGlass,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2EBE3)),
      ),
      child: Row(
        children: [
          Container(
            height: 100,
            width: 94,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, size: 42, color: primaryBlue),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tag.toUpperCase(),
                  style: const TextStyle(
                    color: primaryBlue,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  name,
                  style: const TextStyle(
                    color: darkNavy,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  location,
                  style: const TextStyle(color: mutedText, fontSize: 11),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.schedule, color: mutedText, size: 13),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        duration,
                        style: const TextStyle(color: mutedText, fontSize: 10),
                      ),
                    ),
                    Text(
                      price,
                      style: const TextStyle(
                        color: primaryBlue,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// EXPLORE TRIPS SCREEN WITH WORKING SEARCH
// --------------------------------------------------

// --------------------------------------------------
// EXPLORE TRIPS SCREEN - FIRESTORE PACKAGES
// --------------------------------------------------

class ExploreTripsScreen extends StatefulWidget {
  const ExploreTripsScreen({super.key, this.onLoginRequired});

  /// Set for guests: opening a package asks them to log in first.
  final VoidCallback? onLoginRequired;

  @override
  State<ExploreTripsScreen> createState() => _ExploreTripsScreenState();
}

class _ExploreTripsScreenState extends State<ExploreTripsScreen> {
  final TextEditingController searchController = TextEditingController();

  final List<String> categories = [
    'All',
    'Adventure',
    'Trekking',
    'Beach',
    'Cultural',
    'Wildlife',
    'Family Holiday',
    'Honeymoon',
    'Group Tour',
    'Other',
  ];

  String selectedCategory = 'All';
  String searchQuery = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  String formatPrice(dynamic price, dynamic currency) {
    final amount = price is num ? price : 0;
    final currencyCode = currency?.toString() ?? 'INR';

    final symbols = {'INR': '₹', 'USD': '\$', 'EUR': '€', 'GBP': '£'};

    final symbol = symbols[currencyCode] ?? '$currencyCode ';

    return '$symbol${amount.toStringAsFixed(2)}';
  }

  String formatDuration(dynamic days, dynamic nights) {
    final dayCount = days is num ? days.toInt() : 0;
    final nightCount = nights is num ? nights.toInt() : 0;

    return '$dayCount Days / $nightCount Nights';
  }

  void showPackageDetails(BuildContext context, Map<String, dynamic> package) {
    if (widget.onLoginRequired != null) {
      widget.onLoginRequired!();
      return;
    }

    final title = package['title']?.toString() ?? 'Travel Package';
    final destination = package['destination']?.toString() ?? '';
    final description = package['description']?.toString() ?? '';
    final businessName =
        package['businessName']?.toString() ?? 'Travel Partner';
    final category = package['category']?.toString() ?? 'Other';

    final price = formatPrice(package['price'], package['currency']);

    final duration = formatDuration(
      package['durationDays'],
      package['durationNights'],
    );

    final groupSize = package['groupSize']?.toString() ?? 'Not specified';

    final inclusions = package['inclusions'] is List
        ? (package['inclusions'] as List)
              .map((item) => item.toString())
              .toList()
        : <String>[];

    final exclusions = package['exclusions'] is List
        ? (package['exclusions'] as List)
              .map((item) => item.toString())
              .toList()
        : <String>[];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    height: 5,
                    width: 45,
                    decoration: BoxDecoration(
                      color: const Color(0xFF718477),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: darkNavy,
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, color: primaryBlue),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        destination,
                        style: const TextStyle(color: mutedText, fontSize: 14),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: lightBlue,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      _detailRow('Category', category),
                      _detailRow('Duration', duration),
                      _detailRow('Group size', groupSize),
                      _detailRow('Price', price),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Travel Partner',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: darkNavy,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  businessName,
                  style: const TextStyle(color: mutedText, fontSize: 14),
                ),

                const SizedBox(height: 20),

                const Text(
                  'About this trip',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: darkNavy,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  description.isEmpty
                      ? 'No description provided.'
                      : description,
                  style: const TextStyle(color: mutedText, height: 1.5),
                ),

                if (inclusions.isNotEmpty) ...[
                  const SizedBox(height: 20),

                  const Text(
                    'What is included',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: darkNavy,
                    ),
                  ),

                  const SizedBox(height: 8),

                  ...inclusions.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            color: Color(0xFF087A45),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(item)),
                        ],
                      ),
                    ),
                  ),
                ],

                if (exclusions.isNotEmpty) ...[
                  const SizedBox(height: 20),

                  const Text(
                    'What is not included',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: darkNavy,
                    ),
                  ),

                  const SizedBox(height: 8),

                  ...exclusions.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.remove_circle_outline,
                            color: Colors.redAccent,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(item)),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 22),

                // UPDATED CONTINUE TO BOOKING BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      final packageId = package['packageId']?.toString() ?? '';

                      if (packageId.isEmpty) {
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Package ID is missing. Please try again.',
                            ),
                          ),
                        );
                        return;
                      }

                      // Close the package details panel.
                      Navigator.pop(sheetContext);

                      // Open the checkout screen.
                      Navigator.push(
                        this.context,
                        MaterialPageRoute(
                          builder: (context) => BookingCheckoutScreen(
                            packageId: packageId,
                            package: package,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text('Continue to Booking'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: mutedText, fontSize: 13),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: darkNavy,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = searchQuery.trim().toLowerCase();

    return SafeArea(
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('travel_packages')
            .where('status', isEqualTo: 'published')
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.redAccent,
                      size: 45,
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Unable to load travel packages',
                      style: TextStyle(
                        color: darkNavy,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: mutedText, fontSize: 12),
                    ),
                  ],
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primaryBlue),
            );
          }

          final allPackages = snapshot.data?.docs ?? [];

          final filteredPackages = allPackages.where((document) {
            final package = document.data();

            final category = package['category']?.toString() ?? '';

            final title = package['title']?.toString() ?? '';

            final destination = package['destination']?.toString() ?? '';

            final businessName = package['businessName']?.toString() ?? '';

            final matchesCategory =
                selectedCategory == 'All' ||
                category.toLowerCase() == selectedCategory.toLowerCase();

            final matchesSearch =
                query.isEmpty ||
                title.toLowerCase().contains(query) ||
                destination.toLowerCase().contains(query) ||
                category.toLowerCase().contains(query) ||
                businessName.toLowerCase().contains(query);

            return matchesCategory && matchesSearch;
          }).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
            children: [
              const BrandHeader(),
              const Text(
                'Explore Trips',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: darkNavy,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Discover packages offered by our travel partners.',
                style: TextStyle(color: mutedText),
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: cardGlass,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: const Color(0xFFE2EBE3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: primaryBlue),

                    const SizedBox(width: 10),

                    Expanded(
                      child: TextField(
                        controller: searchController,
                        onChanged: (value) {
                          setState(() {
                            searchQuery = value;
                          });
                        },
                        decoration: const InputDecoration(
                          hintText: 'Search destinations or trips',
                          border: InputBorder.none,
                        ),
                      ),
                    ),

                    if (searchQuery.isNotEmpty)
                      IconButton(
                        onPressed: () {
                          searchController.clear();

                          setState(() {
                            searchQuery = '';
                          });
                        },
                        icon: const Icon(Icons.close, color: mutedText),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Choose your travel style',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: darkNavy,
                ),
              ),

              const SizedBox(height: 12),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: categories.map((category) {
                    final selected = selectedCategory == category;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: selected,
                        selectedColor: primaryBlue,
                        backgroundColor: Colors.white,
                        checkmarkColor: Colors.white,
                        shape: const StadiumBorder(),
                        onSelected: (_) =>
                            setState(() => selectedCategory = category),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : darkNavy,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 22),

              Text(
                selectedCategory == 'All'
                    ? 'Published Travel Packages'
                    : '$selectedCategory Packages',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: darkNavy,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                '${filteredPackages.length} packages available',
                style: const TextStyle(color: mutedText, fontSize: 12),
              ),

              const SizedBox(height: 13),

              if (filteredPackages.isEmpty)
                EmptyState(
                  icon: Icons.travel_explore,
                  title: allPackages.isEmpty
                      ? 'No packages available yet'
                      : 'No matching packages found',
                  subtitle: allPackages.isEmpty
                      ? 'Travel partner packages will appear here once they are published.'
                      : 'Try another destination or choose a different category.',
                )
              else
                ...filteredPackages.map((document) {
                  final package = document.data();

                  return PublishedPackageCard(
                    title: package['title']?.toString() ?? 'Travel Package',

                    destination: package['destination']?.toString() ?? '',

                    category: package['category']?.toString() ?? 'Other',

                    duration: formatDuration(
                      package['durationDays'],
                      package['durationNights'],
                    ),

                    price: formatPrice(package['price'], package['currency']),

                    businessName:
                        package['businessName']?.toString() ?? 'Travel Partner',

                    onTap: () {
                      showPackageDetails(context, {
                        ...package,
                        'packageId': document.id,
                      });
                    },
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}

// --------------------------------------------------
// PUBLISHED PACKAGE CARD
// --------------------------------------------------

class PublishedPackageCard extends StatelessWidget {
  final String title;
  final String destination;
  final String category;
  final String duration;
  final String price;
  final String businessName;
  final VoidCallback onTap;

  const PublishedPackageCard({
    super.key,
    required this.title,
    required this.destination,
    required this.category,
    required this.duration,
    required this.price,
    required this.businessName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      decoration: BoxDecoration(
        color: cardGlass,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2EBE3)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Container(
                height: 105,
                width: 95,
                decoration: BoxDecoration(
                  color: lightBlue,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.travel_explore,
                  size: 42,
                  color: primaryBlue,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.toUpperCase(),
                      style: const TextStyle(
                        color: primaryBlue,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      title,
                      style: const TextStyle(
                        color: darkNavy,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: mutedText,
                          size: 13,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            destination,
                            style: const TextStyle(
                              color: mutedText,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      duration,
                      style: const TextStyle(color: mutedText, fontSize: 10),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'By $businessName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: mutedText, fontSize: 10),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            price,
                            style: const TextStyle(
                              color: primaryBlue,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: onTap,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBlue,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: const Text(
                            'View Details',
                            style: TextStyle(fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------
// BOOKINGS SCREEN
// --------------------------------------------------

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  String formatDate(dynamic value) {
    if (value == null) return 'Date not available';

    DateTime date;

    if (value is Timestamp) {
      date = value.toDate();
    } else if (value is DateTime) {
      date = value;
    } else {
      return 'Date not available';
    }

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String formatAmount(dynamic amount, String currency) {
    final value = (amount as num?)?.toStringAsFixed(2) ?? '0.00';
    return '$currency $value';
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(child: Text('Please log in to view your bookings.'));
    }

    return SafeArea(
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('bookings')
            .where('travellerId', isEqualTo: user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load your bookings.'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final bookings = snapshot.data?.docs ?? [];

          bookings.sort((a, b) {
            final aDate = a.data()['createdAt'];
            final bDate = b.data()['createdAt'];

            final aTime = aDate is Timestamp ? aDate.millisecondsSinceEpoch : 0;
            final bTime = bDate is Timestamp ? bDate.millisecondsSinceEpoch : 0;

            return bTime.compareTo(aTime);
          });

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              const BrandHeader(),
              const Text(
                'My Bookings',
                style: TextStyle(
                  color: darkNavy,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Manage your journeys in one place.',
                style: TextStyle(color: mutedText),
              ),
              const SizedBox(height: 22),

              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: cardGlass,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.confirmation_number_outlined,
                          color: primaryBlue,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Your travel plans',
                          style: TextStyle(
                            color: darkNavy,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    if (bookings.isEmpty)
                      const EmptyState(
                        icon: Icons.luggage_outlined,
                        title: 'No bookings yet',
                        subtitle: 'Your saved bookings will appear here.',
                      )
                    else
                      ...bookings.map((document) {
                        final booking = document.data();

                        final currency =
                            booking['currency']?.toString() ?? 'INR';

                        final status =
                            booking['status']?.toString() ?? 'pending';

                        final paymentStatus =
                            booking['paymentStatus']?.toString() ?? 'pending';

                        final people =
                            booking['numberOfPeople']?.toString() ?? '1';

                        return Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAFBF7),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFEAF5EC)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                booking['packageTitle']?.toString() ??
                                    'Travel Package',
                                style: const TextStyle(
                                  color: darkNavy,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                booking['destination']?.toString() ??
                                    'Destination not available',
                                style: const TextStyle(color: mutedText),
                              ),
                              const Divider(height: 22),
                              _bookingInfo(
                                Icons.calendar_month,
                                'Travel date',
                                formatDate(booking['travelDate']),
                              ),
                              _bookingInfo(
                                Icons.people_outline,
                                'Travellers',
                                people,
                              ),
                              _bookingInfo(
                                Icons.payments_outlined,
                                'Total amount',
                                formatAmount(booking['totalAmount'], currency),
                              ),
                              _bookingInfo(
                                Icons.info_outline,
                                'Booking status',
                                status,
                              ),
                              _bookingInfo(
                                Icons.credit_card,
                                'Payment status',
                                paymentStatus,
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Your booking features',
                style: TextStyle(
                  color: darkNavy,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 13),

              const FeatureTile(
                icon: Icons.calendar_month,
                title: 'Upcoming Trips',
                subtitle: 'View your scheduled journeys.',
              ),
              const FeatureTile(
                icon: Icons.receipt_long,
                title: 'Payment History',
                subtitle: 'Keep track of your travel payments.',
              ),
              const FeatureTile(
                icon: Icons.route,
                title: 'Travel Itinerary',
                subtitle: 'Your trip plans and activities.',
              ),
              const FeatureTile(
                icon: Icons.cancel_outlined,
                title: 'Cancellation Requests',
                subtitle: 'Manage cancellation requests.',
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _bookingInfo(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: primaryBlue),
          const SizedBox(width: 9),
          Expanded(
            child: Text(label, style: const TextStyle(color: mutedText)),
          ),
          Flexible(
            child: Container(
              padding: label.endsWith('status')
                  ? const EdgeInsets.symmetric(horizontal: 10, vertical: 3)
                  : EdgeInsets.zero,
              decoration: BoxDecoration(
                color: label.endsWith('status') ? lightBlue : null,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: const TextStyle(
                  color: darkNavy,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// CONNECT SCREEN
// --------------------------------------------------

class ConnectScreen extends StatelessWidget {
  const ConnectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
        children: [
          const BrandHeader(),
          const Text(
            'Travel Community',
            style: TextStyle(
              color: darkNavy,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Meet people, make friends and explore together.',
            style: TextStyle(color: mutedText),
          ),
          const SizedBox(height: 22),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [primaryBlue, secondaryBlue],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.people_alt, color: Colors.white, size: 37),
                SizedBox(height: 12),
                Text(
                  'Your next travel buddy is waiting!',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 21,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Connect with travellers who share your destination and interests.',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Find your community',
            style: TextStyle(
              color: darkNavy,
              fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
          ),
          const SizedBox(height: 13),

          const FeatureTile(
            icon: Icons.person_search,
            title: '1. Find Travel Buddies',
            subtitle:
                'Find people travelling to your destination on similar dates.',
          ),
          const FeatureTile(
            icon: Icons.groups,
            title: '2. Public Travel Groups',
            subtitle: 'Join groups for weekend trips, trekking and adventures.',
          ),
          const FeatureTile(
            icon: Icons.woman,
            title: '3. Women Travellers',
            subtitle: 'Women-focused communities and group trips.',
          ),
          const FeatureTile(
            icon: Icons.hiking,
            title: '4. Solo Travellers',
            subtitle: 'Connect with backpackers and independent explorers.',
          ),
          const FeatureTile(
            icon: Icons.family_restroom,
            title: '5. Family Travel Communities',
            subtitle: 'Families planning similar destinations.',
          ),
          const FeatureTile(
            icon: Icons.landscape,
            title: '6. Adventure Communities',
            subtitle: 'Camping, biking, hiking and rafting enthusiasts.',
          ),
          const FeatureTile(
            icon: Icons.chat_bubble_outline,
            title: 'Private Chats',
            subtitle: 'Chat with your travel connections.',
          ),
          const FeatureTile(
            icon: Icons.person_add_alt_1,
            title: 'Connection Requests',
            subtitle: 'Manage invitations from other travellers.',
          ),
          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: lightBlue,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  color: primaryBlue,
                  size: 27,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Connect thoughtfully. Check traveller profiles and use safety features when meeting new people.',
                    style: TextStyle(color: darkNavy, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// REUSABLE FEATURE TILE
// --------------------------------------------------

class FeatureTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const FeatureTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: cardGlass,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2EBE3)),
      ),
      child: Row(
        children: [
          Container(
            height: 45,
            width: 45,
            decoration: BoxDecoration(
              color: lightBlue,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: primaryBlue, size: 24),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: darkNavy,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: mutedText, fontSize: 11),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, color: mutedText, size: 15),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// EMPTY STATE
// --------------------------------------------------

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 22),
      child: Column(
        children: [
          Icon(icon, size: 52, color: secondaryBlue),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: darkNavy,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: mutedText, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Image.asset(
            'assets/images/travico_logo_transparent.png',
            height: 80,
            semanticLabel: 'Travico',
            errorBuilder: (_, _, _) =>
                Image.asset('assets/images/travico_logo.png', height: 48),
          ),
          const Spacer(),
          const Icon(Icons.notifications_none, color: primaryBlue),
        ],
      ),
    );
  }
}

class QuickAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const QuickAction({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 20),
        label: Text(title, style: const TextStyle(fontSize: 11)),
        style: OutlinedButton.styleFrom(
          foregroundColor: darkNavy,
          backgroundColor: Colors.white,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          side: const BorderSide(color: Color(0xFFE2EBE3)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
