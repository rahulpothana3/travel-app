
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'add_travel_package_screen.dart';
import 'partner_business_profile_screen.dart';

class TravelPartnerDashboardScreen extends StatelessWidget {
  const TravelPartnerDashboardScreen({super.key});

  void openBusinessProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PartnerBusinessProfileScreen(),
      ),
    );
  }

  void openAddPackage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddTravelPackageScreen(),
      ),
    );
  }

  void openManagePackages(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ManageTravelPackagesScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please log in again.'),
        ),
      );
    }

    final profileStream = FirebaseFirestore.instance
        .collection('partner_profiles')
        .doc(user.uid)
        .snapshots();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FC),
      appBar: AppBar(
        title: const Text(
          'Partner Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF173B70),
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final shouldLogout = await showDialog<bool>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('Logout'),
                  content: const Text(
                    'Are you sure you want to log out?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(dialogContext, false);
                      },
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext, true);
                      },
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );

              if (shouldLogout == true) {
                await FirebaseAuth.instance.signOut();
              }
            },
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: profileStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load your business profile.'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final profileData = snapshot.data?.data();

          final profileCompleted =
              snapshot.data?.exists == true &&
              profileData?['profileCompleted'] == true;

          final businessName =
              profileData?['businessName'] ?? 'Your Travel Business';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF173B70),
                        Color(0xFF3979CE),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.travel_explore,
                        color: Colors.white,
                        size: 36,
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Welcome, Travel Partner!',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        businessName,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Manage your travel business and grow with Travel Together.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  'Business Setup',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF173B70),
                  ),
                ),

                const SizedBox(height: 15),

                // Business profile status card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: profileCompleted
                          ? Colors.green.shade200
                          : Colors.orange.shade200,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            profileCompleted
                                ? Icons.check_circle
                                : Icons.warning_amber_rounded,
                            color: profileCompleted
                                ? Colors.green
                                : Colors.orange,
                            size: 28,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              profileCompleted
                                  ? 'Business Profile Completed'
                                  : 'Business Profile Required',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        profileCompleted
                            ? 'Your business details are saved. You can edit them whenever needed.'
                            : 'Complete your business details to unlock travel package creation.',
                        style: const TextStyle(
                          color: Colors.black54,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              openBusinessProfile(context),
                          icon: Icon(
                            profileCompleted
                                ? Icons.edit
                                : Icons.business,
                          ),
                          label: Text(
                            profileCompleted
                                ? 'Edit Business Profile'
                                : 'Complete Business Profile',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2457A7),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                const Text(
                  'Package Management',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF173B70),
                  ),
                ),

                const SizedBox(height: 15),

                // Package management card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        profileCompleted
                            ? Icons.card_travel
                            : Icons.lock_outline,
                        size: 42,
                        color: profileCompleted
                            ? const Color(0xFF2457A7)
                            : Colors.grey,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        profileCompleted
                            ? 'Your business is ready!'
                            : 'Package Creation Locked',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        profileCompleted
                            ? 'Your Business Profile is complete. You can add and manage your travel packages.'
                            : 'Please complete your Business Profile first. Package creation will unlock automatically.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.black54,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Add package button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: profileCompleted
                              ? () => openAddPackage(context)
                              : () => openBusinessProfile(context),
                          icon: Icon(
                            profileCompleted
                                ? Icons.add
                                : Icons.lock,
                          ),
                          label: Text(
                            profileCompleted
                                ? 'Add Travel Package'
                                : 'Complete Profile to Unlock',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: profileCompleted
                                ? const Color(0xFF2457A7)
                                : Colors.grey.shade400,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Manage packages button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: profileCompleted
                              ? () => openManagePackages(context)
                              : null,
                          icon: const Icon(
                            Icons.inventory_2_outlined,
                          ),
                          label: const Text('Manage My Packages'),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                const Center(
                  child: Text(
                    'Travel Together • Partner Portal',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ==========================================
// MANAGE TRAVEL PACKAGES SCREEN
// ==========================================

class ManageTravelPackagesScreen extends StatelessWidget {
  const ManageTravelPackagesScreen({super.key});

  String formatPrice(dynamic price, dynamic currency) {
    final amount = price is num
        ? price.toStringAsFixed(2)
        : '0.00';

    return '${currency ?? 'INR'} $amount';
  }

  String formatDuration(dynamic days, dynamic nights) {
    return '${days ?? 0} Days / ${nights ?? 0} Nights';
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please log in again.'),
        ),
      );
    }

    final packagesStream = FirebaseFirestore.instance
        .collection('travel_packages')
        .where('partnerId', isEqualTo: user.uid)
        .snapshots();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FC),
      appBar: AppBar(
        title: const Text(
          'Manage Packages',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF173B70),
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: packagesStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load your packages.'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final packages = snapshot.data?.docs.toList() ?? [];

          packages.sort((a, b) {
            final aDate = a.data()['createdAt'];
            final bDate = b.data()['createdAt'];

            final aTime = aDate is Timestamp
                ? aDate.millisecondsSinceEpoch
                : 0;

            final bTime = bDate is Timestamp
                ? bDate.millisecondsSinceEpoch
                : 0;

            return bTime.compareTo(aTime);
          });

          final publishedCount = packages
              .where(
                (doc) => doc.data()['status'] == 'published',
              )
              .length;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Package summary
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF173B70),
                      Color(0xFF3979CE),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.inventory_2_outlined,
                      color: Colors.white,
                      size: 38,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'My Travel Packages',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${packages.length} Total Packages  •  '
                            '$publishedCount Published',
                            style: const TextStyle(
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Your Packages',
                style: TextStyle(
                  color: Color(0xFF173B70),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 14),

              // Empty state
              if (packages.isEmpty)
                Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.luggage_outlined,
                        size: 55,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 14),
                      Text(
                        'No packages added yet',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF173B70),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Your travel packages will appear here after you create them.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...packages.map((document) {
                  final package = document.data();

                  final isPublished =
                      package['status'] == 'published';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFE5EAF2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            const CircleAvatar(
                              radius: 23,
                              backgroundColor: Color(0xFFEAF1FF),
                              child: Icon(
                                Icons.card_travel,
                                color: Color(0xFF2457A7),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                package['title']?.toString() ??
                                    'Travel Package',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF173B70),
                                ),
                              ),
                            ),
                            Icon(
                              isPublished
                                  ? Icons.check_circle
                                  : Icons.visibility_off,
                              color: isPublished
                                  ? Colors.green
                                  : Colors.orange,
                            ),
                          ],
                        ),

                        const SizedBox(height: 13),

                        _packageInfo(
                          Icons.location_on_outlined,
                          package['destination']?.toString() ??
                              'Destination unavailable',
                        ),

                        _packageInfo(
                          Icons.schedule,
                          formatDuration(
                            package['durationDays'],
                            package['durationNights'],
                          ),
                        ),

                        _packageInfo(
                          Icons.payments_outlined,
                          formatPrice(
                            package['price'],
                            package['currency'],
                          ),
                        ),

                        const SizedBox(height: 13),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: isPublished
                                ? Colors.green.shade50
                                : Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isPublished
                                ? 'Published'
                                : 'Unpublished',
                            style: TextStyle(
                              color: isPublished
                                  ? Colors.green.shade800
                                  : Colors.orange.shade800,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }

  Widget _packageInfo(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: const Color(0xFF3979CE),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.black54,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
