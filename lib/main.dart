import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';
import 'screens/traveller_dashboard_screen.dart' as dashboard;
import 'screens/travel_partner_dashboard_screen.dart' as partner_dashboard;

// ==================================================
// APP COLOURS
// ==================================================

const Color primaryBlue = Color(0xFF087A45);
const Color secondaryBlue = Color(0xFF06452D);
const Color lightBlue = Color(0xFFEAF5EC);
const Color pageBackground = Color(0xFFFAFBF7);
const Color darkNavy = Color(0xFF123D2B);

// ==================================================
// MAIN
// ==================================================

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const TravelBuddyApp());
}

// ==================================================
// MAIN APP
// ==================================================

// Authentication and welcome screens use the shared Travico palette.
final ThemeData _welcomeTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF087A45),
    primary: const Color(0xFF087A45),
    secondary: const Color(0xFF789B68),
    surface: Colors.white,
  ),
  scaffoldBackgroundColor: const Color(0xFFFAFBF7),
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.white,
    foregroundColor: Color(0xFF123D2B),
    elevation: 0,
    centerTitle: false,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF087A45),
      foregroundColor: Colors.white,
      minimumSize: const Size(0, 50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFE2EBE3)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFE2EBE3)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFF087A45), width: 1.5),
    ),
  ),
);

class TravelBuddyApp extends StatelessWidget {
  const TravelBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Travico',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF087A45),
          primary: primaryBlue,
          secondary: const Color(0xFF789B68),
          surface: Colors.white,
          onPrimary: Colors.white,
          onSecondary: const Color(0xFF123D2B),
          primaryContainer: const Color(0xFFEAF5EC),
          onPrimaryContainer: const Color(0xFF123D2B),
          secondaryContainer: const Color(0xFFEAF5EC),
          onSecondaryContainer: const Color(0xFF123D2B),
          tertiary: const Color(0xFF91C84E),
          onSurface: const Color(0xFF123D2B),
          onSurfaceVariant: const Color(0xFF718477),
          outline: const Color(0xFF718477),
          outlineVariant: const Color(0xFFE2EBE3),
          surfaceTint: Colors.transparent,
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: Colors.white,
          surfaceContainer: Colors.white,
          surfaceContainerHigh: Colors.white,
          surfaceContainerHighest: const Color(0xFFFAFBF7),
        ),
        scaffoldBackgroundColor: pageBackground,
        navigationBarTheme: const NavigationBarThemeData(
          indicatorColor: Color(0xFF91C84E),
        ),
        navigationRailTheme: const NavigationRailThemeData(
          backgroundColor: Colors.white,
          indicatorColor: Color(0xFF91C84E),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: darkNavy,
          elevation: 0,
          centerTitle: false,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF087A45),
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE2EBE3)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE2EBE3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: primaryBlue, width: 1.5),
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

// ==================================================
// AUTHENTICATION GATE
// ==================================================

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const LoadingScreen();
        }

        if (authSnapshot.hasError) {
          return ErrorScreen(
            message: 'Authentication error: ${authSnapshot.error}',
          );
        }

        final user = authSnapshot.data;

        if (user == null) {
          return Theme(data: _welcomeTheme, child: const WelcomeScreen());
        }

        if (!user.emailVerified) {
          return const VerifyEmailScreen();
        }

        return UserRoleGate(user: user);
      },
    );
  }
}

// ==================================================
// USER ROLE AND PARTNER APPROVAL CHECK
// ==================================================

class UserRoleGate extends StatelessWidget {
  final User user;

  const UserRoleGate({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, profileSnapshot) {
        if (profileSnapshot.connectionState == ConnectionState.waiting) {
          return const LoadingScreen(message: 'Checking your account...');
        }

        if (profileSnapshot.hasError) {
          return ErrorScreen(
            message:
                'Could not load your profile: '
                '${profileSnapshot.error}',
          );
        }

        if (!profileSnapshot.hasData || !profileSnapshot.data!.exists) {
          return const MissingProfileScreen();
        }

        final data = profileSnapshot.data!.data();

        if (data == null) {
          return const MissingProfileScreen();
        }

        final accountType = data['accountType']?.toString();

        if (accountType == 'traveller') {
          if (data['partnerStatus'] != 'notApplicable') {
            return const AccountStatusErrorScreen();
          }

          return const dashboard.HomeScreen();
        }

        if (accountType == 'travelPartner') {
          final partnerStatus = data['partnerStatus']?.toString();

          switch (partnerStatus) {
            case 'pending':
              return const PartnerPendingScreen();

            case 'approved':
              return const partner_dashboard.TravelPartnerDashboardScreen();

            case 'rejected':
              return const PartnerRejectedScreen();

            default:
              return const AccountStatusErrorScreen();
          }
        }

        return const AccountStatusErrorScreen();
      },
    );
  }
}

// ==================================================
// LOADING SCREEN
// ==================================================

class LoadingScreen extends StatelessWidget {
  final String message;

  const LoadingScreen({super.key, this.message = 'Please wait...'});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: primaryBlue),
            const SizedBox(height: 18),
            Text(
              message,
              style: const TextStyle(color: darkNavy, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================================================
// ERROR SCREEN
// ==================================================

class ErrorScreen extends StatelessWidget {
  final String message;

  const ErrorScreen({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 60, color: Colors.red),
              const SizedBox(height: 18),
              const Text(
                'Something went wrong',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: darkNavy,
                ),
              ),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: () {
                  FirebaseAuth.instance.signOut();
                },
                child: const Text('Sign Out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================================================
// MISSING PROFILE SCREEN
// ==================================================

class MissingProfileScreen extends StatelessWidget {
  const MissingProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.person_off_outlined,
                size: 65,
                color: primaryBlue,
              ),
              const SizedBox(height: 18),
              const Text(
                'Profile not found',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: darkNavy,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Your authentication account exists, '
                'but your application profile could not '
                'be found. Please contact support.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: () {
                  FirebaseAuth.instance.signOut();
                },
                child: const Text('Sign Out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================================================
// ACCOUNT STATUS ERROR SCREEN
// ==================================================

class AccountStatusErrorScreen extends StatelessWidget {
  const AccountStatusErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 65,
                color: Colors.orange,
              ),
              const SizedBox(height: 18),
              const Text(
                'Account status unavailable',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: darkNavy,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Your account information is incomplete '
                'or invalid. Please contact support.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: () {
                  FirebaseAuth.instance.signOut();
                },
                child: const Text('Sign Out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================================================
// PARTNER PENDING APPROVAL SCREEN
// ==================================================

class PartnerPendingScreen extends StatelessWidget {
  const PartnerPendingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        title: const Text('Partner Approval'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () {
              FirebaseAuth.instance.signOut();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 115,
                width: 115,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF3D6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.hourglass_top_rounded,
                  size: 65,
                  color: Color(0xFFD99722),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Your application is under review',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: darkNavy,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Thank you for registering as a Travel Partner '
                'with Travel Together.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.6,
                  color: Color(0xFF718477),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Our admin team is reviewing your application. '
                'You will be able to access your partner dashboard '
                'after your account is approved.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: Color(0xFF718477),
                ),
              ),
              const SizedBox(height: 25),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: const Color(0xFFFFD98E)),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.pending_actions,
                      color: Color(0xFFD99722),
                      size: 28,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Approval status: Pending',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: darkNavy,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              Text(
                user?.email ?? '',
                style: const TextStyle(color: Color(0xFF718477)),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () {
                  FirebaseAuth.instance.signOut();
                },
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================================================
// PARTNER REJECTED SCREEN
// ==================================================

class PartnerRejectedScreen extends StatelessWidget {
  const PartnerRejectedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        title: const Text('Application Status'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () {
              FirebaseAuth.instance.signOut();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cancel_outlined,
                size: 85,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 22),
              const Text(
                'Application not approved',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: darkNavy,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Unfortunately, your Travel Partner application '
                'has not been approved.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.6,
                  color: Color(0xFF718477),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Please contact the Travel Together support '
                'team for further information.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Color(0xFF718477)),
              ),
              const SizedBox(height: 25),
              ElevatedButton.icon(
                onPressed: () {
                  FirebaseAuth.instance.signOut();
                },
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================================================
// TEMPORARY PARTNER DASHBOARD
// ==================================================

class TravelPartnerDashboardScreen extends StatelessWidget {
  const TravelPartnerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        title: const Text('Partner Dashboard'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () {
              FirebaseAuth.instance.signOut();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.business_center_outlined,
                size: 85,
                color: primaryBlue,
              ),
              const SizedBox(height: 22),
              const Text(
                'Welcome, Travel Partner!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: darkNavy,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Your account has been approved.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Color(0xFF718477)),
              ),
              const SizedBox(height: 12),
              const Text(
                'Your actual partner dashboard, package '
                'management and booking features will be '
                'developed in the next stage.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: Color(0xFF718477),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================================================
// WELCOME SCREEN (TRAVICO ONBOARDING)
// ==================================================

const Color travicoGreen = Color(0xFF0E5A3A);
const Color travicoLime = Color(0xFF8CD13F);
const Color travicoChip = Color(0xFFE3EBDD);
const Color travicoBackground = Color(0xFFFBFBF6);

class _OnboardingPage {
  final String headline;
  final String subtitle;

  const _OnboardingPage(this.headline, this.subtitle);
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController pageController = PageController();
  int currentPage = 0;

  // Add your own illustrations per page later if you want.
  static const List<_OnboardingPage> pages = [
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

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  void openLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void openRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: travicoBackground,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      child: Column(
                        children: [
                          // Logo + Skip
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              Image.asset(
                                'assets/images/travico_logo.png',
                                height: 62,
                                errorBuilder: (_, _, _) => const Text(
                                  'TRAVICO',
                                  style: TextStyle(
                                    color: travicoGreen,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                  ),
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: openLogin,
                                  child: const Text(
                                    'Skip',
                                    style: TextStyle(
                                      color: travicoGreen,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Welcome chip
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: travicoChip,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Text(
                              'WELCOME TO TRAVICO',
                              style: TextStyle(
                                color: Color(0xFF123D2B),
                                fontSize: 14,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Headline
                          const Text('Explore.', style: _headlineStyle),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            color: travicoLime,
                            child: const Text(
                              'Connect.',
                              style: _headlineStyle,
                            ),
                          ),
                          const Text('Travel.', style: _headlineStyle),
                          const SizedBox(height: 18),

                          // Illustration
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              'assets/images/welcome_illustration.png',
                              width: double.infinity,
                              fit: BoxFit.fitWidth,
                              errorBuilder: (_, _, _) => const SizedBox(
                                height: 200,
                                child: Icon(
                                  Icons.landscape,
                                  size: 80,
                                  color: travicoGreen,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Swipeable text
                          SizedBox(
                            height: 135,
                            child: PageView.builder(
                              controller: pageController,
                              itemCount: pages.length,
                              onPageChanged: (index) {
                                setState(() => currentPage = index);
                              },
                              itemBuilder: (context, index) {
                                final page = pages[index];

                                return Column(
                                  children: [
                                    Text(
                                      page.headline,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF0B3D2A),
                                        height: 1.25,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      page.subtitle,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        height: 1.45,
                                        color: Color(0xFF3A4A44),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),

                          // Page dots
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(pages.length, (i) {
                              final active = i == currentPage;

                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                height: 8,
                                width: active ? 12 : 8,
                                decoration: BoxDecoration(
                                  color: active
                                      ? travicoGreen
                                      : const Color(0xFFB7C9BD),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 20),

                          // Get Started
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: openRegister,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: travicoGreen,
                                foregroundColor: Colors.white,
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Get Started',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Icon(Icons.arrow_forward, size: 20),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Sign in
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Already have an account?',
                                style: TextStyle(color: Color(0xFF123D2B)),
                              ),
                              GestureDetector(
                                onTap: openLogin,
                                child: const Padding(
                                  padding: EdgeInsets.all(6),
                                  child: Text(
                                    'Sign In',
                                    style: TextStyle(
                                      color: travicoGreen,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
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

const TextStyle _headlineStyle = TextStyle(
  fontSize: 34,
  fontWeight: FontWeight.bold,
  color: Color(0xFF0B3D2A),
  height: 1.2,
);

// ==================================================
// LOGIN SCREEN
// ==================================================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String selectedLoginType = 'traveller';

  bool loading = false;
  bool obscurePassword = true;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Widget loginTypeOption({
    required String value,
    required String title,
    required String description,
    required IconData icon,
  }) {
    final bool selected = selectedLoginType == value;

    return InkWell(
      onTap: loading
          ? null
          : () {
              setState(() {
                selectedLoginType = value;
              });
            },
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: selected ? lightBlue : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected ? primaryBlue : const Color(0xFFE2EBE3),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 30, color: primaryBlue),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: darkNavy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF718477),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: selected ? primaryBlue : const Color(0xFF718477),
              size: 23,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> login() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your email and password')),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      final user = credential.user;

      if (user == null) {
        throw Exception('Could not sign in. Please try again.');
      }

      final profile = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!profile.exists) {
        await FirebaseAuth.instance.signOut();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Your account profile was not found. Please contact support.',
            ),
          ),
        );
        return;
      }

      final accountType = profile.data()?['accountType']?.toString();

      if (accountType != selectedLoginType) {
        await FirebaseAuth.instance.signOut();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              selectedLoginType == 'traveller'
                  ? 'This is not a Traveller account. Please select Travel Partner Login.'
                  : 'This is not a Travel Partner account. Please select Traveller Login.',
            ),
            duration: const Duration(seconds: 4),
          ),
        );
        return;
      }

      if (!mounted) return;

      Navigator.of(context).popUntil((route) => route.isFirst);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message ?? 'Login failed')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Something went wrong: $e')));
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  void openRegister() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => RegisterScreen(initialAccountType: selectedLoginType),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: ListView(
          children: [
            const SizedBox(height: 15),
            Image.asset(
              'assets/images/travico_logo.png',
              height: 62,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.travel_explore,
                size: 62,
                color: primaryBlue,
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'Welcome Back!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: darkNavy,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose your account type to continue.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Color(0xFF718477)),
            ),
            const SizedBox(height: 22),

            loginTypeOption(
              value: 'traveller',
              title: 'Traveller Login',
              description:
                  'Explore destinations, discover packages '
                  'and connect with travel buddies.',
              icon: Icons.travel_explore,
            ),
            const SizedBox(height: 12),
            loginTypeOption(
              value: 'travelPartner',
              title: 'Travel Partner Login',
              description:
                  'Manage your travel business and publish '
                  'travel packages after approval.',
              icon: Icons.business_center_outlined,
            ),

            const SizedBox(height: 25),

            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: passwordController,
              obscureText: obscurePassword,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(
                    obscurePassword ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      obscurePassword = !obscurePassword;
                    });
                  },
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: loading
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ForgotPasswordScreen(),
                          ),
                        );
                      },
                child: const Text('Forgot Password?'),
              ),
            ),
            const SizedBox(height: 15),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: loading ? null : login,
                child: loading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Login',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

            // REGISTER LINK
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Don't have an account?",
                  style: TextStyle(color: Color(0xFF718477)),
                ),
                TextButton(
                  onPressed: loading ? null : openRegister,
                  child: const Text(
                    'Register',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),
            const Text(
              'Your account type is checked securely before access is granted.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Color(0xFF718477)),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================================================
// REGISTER SCREEN
// ==================================================

class RegisterScreen extends StatefulWidget {
  final String initialAccountType;

  const RegisterScreen({super.key, this.initialAccountType = 'traveller'});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  late String selectedAccountType;

  bool loading = false;
  bool obscurePassword = true;

  @override
  void initState() {
    super.initState();
    selectedAccountType = widget.initialAccountType;
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> register() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    if (password != confirmPasswordController.text) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Passwords do not match')));
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password must be at least 6 characters')),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      final user = credential.user;

      if (user == null) {
        throw Exception('Could not create your account.');
      }

      final uid = user.uid;
      final String accountType = selectedAccountType;

      final String partnerStatus = accountType == 'travelPartner'
          ? 'pending'
          : 'notApplicable';

      await user.updateDisplayName(name);

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'uid': uid,
        'fullName': name,
        'email': email,
        'accountType': accountType,
        'partnerStatus': partnerStatus,
        'profileVerified': false,
        'city': '',
        'bio': '',
        'interests': <String>[],
        'travelStyle': <String>[],
        'tripsCompleted': 0,
        'travelBuddyCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await user.sendEmailVerification();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created! Please verify your email.'),
        ),
      );

      Navigator.of(context).popUntil((route) => route.isFirst);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'Registration failed')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registration error: $e'),
          duration: const Duration(seconds: 6),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Widget accountTypeOption({
    required String value,
    required String title,
    required String description,
    required IconData icon,
  }) {
    final bool selected = selectedAccountType == value;

    return InkWell(
      onTap: loading
          ? null
          : () {
              setState(() {
                selectedAccountType = value;
              });
            },
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: selected ? lightBlue : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected ? primaryBlue : const Color(0xFFE2EBE3),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 30, color: primaryBlue),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: darkNavy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF718477),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: selected ? primaryBlue : const Color(0xFF718477),
              size: 23,
            ),
          ],
        ),
      ),
    );
  }

  void openLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: ListView(
          children: [
            Image.asset(
              'assets/images/travico_logo.png',
              height: 62,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.person_add_alt_1,
                size: 62,
                color: primaryBlue,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Join TRAVICO',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: darkNavy,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose how you want to use TRAVICO.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF718477), fontSize: 13),
            ),
            const SizedBox(height: 22),
            const Text(
              'I want to register as',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: darkNavy,
              ),
            ),
            const SizedBox(height: 12),
            accountTypeOption(
              value: 'traveller',
              title: 'Traveller',
              description:
                  'Discover destinations, find travel buddies '
                  'and join exciting trips.',
              icon: Icons.travel_explore,
            ),
            const SizedBox(height: 12),
            accountTypeOption(
              value: 'travelPartner',
              title: 'Travel Partner',
              description:
                  'Register as a travel partner and connect '
                  'with people looking for travel assistance.',
              icon: Icons.people_alt_outlined,
            ),
            const SizedBox(height: 25),
            TextField(
              controller: nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: passwordController,
              obscureText: obscurePassword,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(
                    obscurePassword ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      obscurePassword = !obscurePassword;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: confirmPasswordController,
              obscureText: obscurePassword,
              decoration: const InputDecoration(
                labelText: 'Confirm Password',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: loading ? null : register,
                child: loading
                    ? const SizedBox(
                        height: 23,
                        width: 23,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Create Account',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
              ),
            ),

            // LOGIN LINK
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Already have an account?',
                  style: TextStyle(color: Color(0xFF718477)),
                ),
                TextButton(
                  onPressed: loading ? null : openLogin,
                  child: const Text(
                    'Login',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),
            const Text(
              'Your account category will be saved securely.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Color(0xFF718477)),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================================================
// VERIFY EMAIL SCREEN
// ==================================================

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  bool loading = false;

  Future<void> checkVerification() async {
    setState(() => loading = true);

    try {
      await FirebaseAuth.instance.currentUser?.reload();

      final user = FirebaseAuth.instance.currentUser;

      if (user != null && user.emailVerified) {
        await user.getIdToken(true);
      } else {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Email is not verified yet. Please check your inbox.',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not check verification: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Future<void> resendEmail() async {
    try {
      await FirebaseAuth.instance.currentUser?.sendEmailVerification();

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Verification email sent')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not send email: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Email'),
        actions: [
          IconButton(
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.mark_email_unread, size: 85, color: primaryBlue),
              const SizedBox(height: 20),
              const Text(
                'Verify your email address',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: darkNavy,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                FirebaseAuth.instance.currentUser?.email ?? '',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
              const Text(
                'Open the verification link sent to your email. '
                'After verifying, return here and tap the button below.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading ? null : checkVerification,
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('I Have Verified My Email'),
                ),
              ),
              TextButton(
                onPressed: resendEmail,
                child: const Text('Resend Verification Email'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================================================
// FORGOT PASSWORD SCREEN
// ==================================================

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final emailController = TextEditingController();

  bool loading = false;

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Future<void> resetPassword() async {
    if (emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter your email address')));
      return;
    }

    setState(() => loading = true);

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: emailController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password reset email sent')),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'Could not send reset email')),
      );
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Forgot Password')),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: ListView(
          children: [
            const SizedBox(height: 30),
            const Text(
              'Enter your registered email address. '
              'We will send you a password reset link.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 25),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : resetPassword,
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Send Reset Link'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
