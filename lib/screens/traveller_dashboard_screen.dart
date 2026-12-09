
import 'package:material_ui/material_ui.dart';
import 'traveller_profile_screen.dart';

// --------------------------------------------------
// TRAVEL TOGETHER - PREMIUM BLUE THEME
// --------------------------------------------------

const Color primaryBlue = Color(0xFF1769AA);
const Color secondaryBlue = Color(0xFF398ED1);
const Color lightBlue = Color(0xFFEAF4FF);
const Color pageBackground = Color(0xFFF5F8FC);
const Color darkNavy = Color(0xFF172D46);
const Color mutedText = Color(0xFF718096);

// --------------------------------------------------
// HOME SCREEN WITH BOTTOM NAVIGATION
// --------------------------------------------------

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  void changeTab(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      body: IndexedStack(
        index: selectedIndex,
        children: [
          HomeDashboard(
            onExplore: () => changeTab(1),
            onConnect: () => changeTab(3),
          ),
          const ExploreTripsScreen(),
          const BookingsScreen(),
          const ConnectScreen(),
          TravellerProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: changeTab,
        backgroundColor: Colors.white,
        indicatorColor: lightBlue,
        elevation: 8,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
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
            icon: Icon(Icons.luggage_outlined),
            selectedIcon: Icon(Icons.luggage, color: primaryBlue),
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
        ],
      ),
    );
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

class HomeDashboard extends StatelessWidget {
  final VoidCallback onExplore;
  final VoidCallback onConnect;

  const HomeDashboard({
    super.key,
    required this.onExplore,
    required this.onConnect,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
        children: [
          // Header
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'TRAVEL TOGETHER',
                      style: TextStyle(
                        color: primaryBlue,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        fontSize: 12,
                      ),
                    ),
                    SizedBox(height: 7),
                    Text(
                      'Explore the world 🌍',
                      style: TextStyle(
                        color: darkNavy,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Your next adventure starts here.',
                      style: TextStyle(
                        color: mutedText,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: lightBlue,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.notifications_none,
                  color: primaryBlue,
                  size: 27,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Search bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: primaryBlue, size: 25),
                const SizedBox(width: 12),
                const Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Where do you want to go?',
                      border: InputBorder.none,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: lightBlue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.tune,
                    color: primaryBlue,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 23),

          // Promotional banner
          Container(
            padding: const EdgeInsets.all(21),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [primaryBlue, secondaryBlue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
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
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: onExplore,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: primaryBlue,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  child: const Text(
                    'Explore Trips',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // Popular destinations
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
                  color: Color(0xFFDAF0FF),
                ),
                DestinationCard(
                  name: 'Manali',
                  subtitle: 'Mountains',
                  icon: Icons.landscape,
                  color: Color(0xFFE3EFFF),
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
                  color: Color(0xFFE1F3E7),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // Recommended trips
          SectionTitle(
            title: 'Recommended Trips',
            actionText: 'Explore all',
            onAction: onExplore,
          ),

          const SizedBox(height: 12),

          const TripCard(
            name: 'Explore the beauty of Manali',
            location: 'Himachal Pradesh',
            duration: '5 Days / 4 Nights',
            price: '₹8,999',
            icon: Icons.landscape,
            tag: 'Mountain Escape',
            color: Color(0xFFE5F0FF),
          ),

          const TripCard(
            name: 'Discover Goa beaches',
            location: 'Goa, India',
            duration: '4 Days / 3 Nights',
            price: '₹6,499',
            icon: Icons.beach_access,
            tag: 'Beach Holiday',
            color: Color(0xFFFFF0E1),
          ),

          const TripCard(
            name: 'Experience Kerala',
            location: 'Kerala, India',
            duration: '6 Days / 5 Nights',
            price: '₹10,999',
            icon: Icons.forest,
            tag: 'Nature Escape',
            color: Color(0xFFE3F5E9),
          ),

          const SizedBox(height: 25),

          // Travel community
          SectionTitle(
            title: 'Find Your Travel Buddies',
            actionText: 'Connect',
            onAction: onConnect,
          ),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE5EDF5)),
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
                  child: const Icon(
                    Icons.groups,
                    color: primaryBlue,
                    size: 30,
                  ),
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
                        style: TextStyle(
                          color: mutedText,
                          fontSize: 12,
                        ),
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

          // Safety reminder
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF5F0),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.shield_outlined,
                  color: Color(0xFF23845B),
                  size: 29,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Travel smart. Stay connected. Look out for each other.',
                    style: TextStyle(
                      color: Color(0xFF28684E),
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
                style: const TextStyle(
                  color: mutedText,
                  fontSize: 11,
                ),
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8EEF5)),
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
                  style: const TextStyle(
                    color: mutedText,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule,
                      color: mutedText,
                      size: 13,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      duration,
                      style: const TextStyle(
                        color: mutedText,
                        fontSize: 10,
                      ),
                    ),
                    const Spacer(),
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
// EXPLORE TRIPS SCREEN
// --------------------------------------------------

class ExploreTripsScreen extends StatefulWidget {
  const ExploreTripsScreen({super.key});

  @override
  State<ExploreTripsScreen> createState() => _ExploreTripsScreenState();
}

class _ExploreTripsScreenState extends State<ExploreTripsScreen> {
  final List<String> categories = [
    'All',
    'Adventure',
    'Weekend',
    'Solo',
    'Budget',
    'Pilgrimage',
    'Nature',
  ];

  String selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final trips = [
      {
        'name': 'Manali Mountain Escape',
        'place': 'Himachal Pradesh',
        'price': '₹8,999',
        'category': 'Adventure',
        'icon': Icons.landscape,
      },
      {
        'name': 'Goa Beach Holiday',
        'place': 'Goa',
        'price': '₹6,499',
        'category': 'Weekend',
        'icon': Icons.beach_access,
      },
      {
        'name': 'Rishikesh Adventure',
        'place': 'Uttarakhand',
        'price': '₹5,999',
        'category': 'Adventure',
        'icon': Icons.kayaking,
      },
      {
        'name': 'Kerala Nature Tour',
        'place': 'Kerala',
        'price': '₹10,999',
        'category': 'Nature',
        'icon': Icons.forest,
      },
      {
        'name': 'Varanasi Spiritual Journey',
        'place': 'Uttar Pradesh',
        'price': '₹4,999',
        'category': 'Pilgrimage',
        'icon': Icons.temple_hindu,
      },
      {
        'name': 'Jaipur City Experience',
        'place': 'Rajasthan',
        'price': '₹3,999',
        'category': 'Budget',
        'icon': Icons.account_balance,
      },
    ];

    final filteredTrips = selectedCategory == 'All'
        ? trips
        : trips.where((trip) {
            return trip['category'] == selectedCategory;
          }).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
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
            'Find a journey that matches your interests.',
            style: TextStyle(color: mutedText),
          ),
          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const TextField(
              decoration: InputDecoration(
                icon: Icon(Icons.search, color: primaryBlue),
                hintText: 'Search destinations or trips',
                border: InputBorder.none,
              ),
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

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories.map((category) {
              return ChoiceChip(
                label: Text(category),
                selected: selectedCategory == category,
                selectedColor: lightBlue,
                onSelected: (_) {
                  setState(() {
                    selectedCategory = category;
                  });
                },
                labelStyle: TextStyle(
                  color: selectedCategory == category
                      ? primaryBlue
                      : darkNavy,
                  fontWeight: FontWeight.w600,
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 22),

          Text(
            selectedCategory == 'All'
                ? 'Discover destinations'
                : '$selectedCategory trips',
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: darkNavy,
            ),
          ),

          const SizedBox(height: 13),

          if (filteredTrips.isEmpty)
            const EmptyState(
              icon: Icons.explore_off,
              title: 'No trips found',
              subtitle: 'Try choosing another travel category.',
            )
          else
            ...filteredTrips.map((trip) {
              return TripCard(
                name: trip['name'] as String,
                location: trip['place'] as String,
                duration: 'Explore package',
                price: trip['price'] as String,
                tag: trip['category'] as String,
                icon: trip['icon'] as IconData,
                color: lightBlue,
              );
            }),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// BOOKINGS SCREEN
// --------------------------------------------------

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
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
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.confirmation_number_outlined,
                        color: primaryBlue),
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
                SizedBox(height: 20),
                EmptyState(
                  icon: Icons.luggage_outlined,
                  title: 'No bookings yet',
                  subtitle:
                      'Your confirmed trips and upcoming journeys will appear here.',
                ),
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
        padding: const EdgeInsets.all(18),
        children: [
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
            title: 'Find Travel Buddies',
            subtitle: 'Discover travellers heading to your destination.',
          ),
          const FeatureTile(
            icon: Icons.groups,
            title: 'Public Travel Groups',
            subtitle: 'Join groups and plan journeys together.',
          ),
          const FeatureTile(
            icon: Icons.woman,
            title: 'Women Travellers',
            subtitle: 'Discover women-focused travel communities.',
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
                Icon(Icons.verified_user_outlined,
                    color: primaryBlue, size: 27),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Connect thoughtfully. Check traveller profiles and use safety features when meeting new people.',
                    style: TextStyle(
                      color: darkNavy,
                      fontSize: 12,
                    ),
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EEF5)),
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
                  style: const TextStyle(
                    color: mutedText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios,
            color: mutedText,
            size: 15,
          ),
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
            style: const TextStyle(
              color: mutedText,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
