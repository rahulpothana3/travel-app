
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

const Color forestGreen = Color(0xFF155C9A);
const Color softGreen = Color(0xFFE8F2FF);
const Color pageBackground = Color(0xFFF1F6FD);
const Color darkText = Color(0xFF152D4D);

class TravellerProfileScreen extends StatelessWidget {
  const TravellerProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: forestGreen),
            SizedBox(width: 10),
            Text('Logout'),
          ],
        ),
        content: const Text(
          'Are you sure you want to logout from Travel Together?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: darkText),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: forestGreen,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logout failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please log in to view your profile.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        title: const Text(
          'My Traveller Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: darkText,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => _logout(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: forestGreen),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 45,
                    ),
                    const SizedBox(height: 12),
                    const Text('Could not load your profile.'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {},
                      child: const Text('Please check your connection'),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snapshot.data?.data() ?? {};

          final name =
              data['fullName']?.toString().trim().isNotEmpty == true
                  ? data['fullName'].toString()
                  : user.displayName ?? 'Traveller';

          final city = data['city']?.toString() ?? '';
          final bio = data['bio']?.toString() ?? '';

          final interests = List<String>.from(
            data['interests'] ?? [],
          );

          final trips = data['tripsCompleted'] ?? 0;
          final buddies = data['travelBuddyCount'] ?? 0;
          final rating = data['rating']?.toString() ?? '—';

          // Verification must be controlled by an authorized administrator.
          final isVerified = data['profileVerified'] == true;

          return ListView(
            padding: const EdgeInsets.only(bottom: 30),
            children: [
              _profileHeader(
                context,
                name: name,
                email: user.email ?? '',
                city: city,
                photoUrl: data['photoUrl']?.toString(),
                coverUrl: data['coverUrl']?.toString(),
                isVerified: isVerified,
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  children: [
                    const SizedBox(height: 18),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  EditTravellerProfileScreen(
                                profile: data,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text(
                          'Edit Profile',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: forestGreen,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    Row(
                      children: [
                        Expanded(
                          child: _statCard(
                            Icons.flight_takeoff,
                            trips.toString(),
                            'Trips',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _statCard(
                            Icons.people_outline,
                            buddies.toString(),
                            'Travel Buddies',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _statCard(
                            Icons.star_outline,
                            rating,
                            'Rating',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    _sectionCard(
                      title: 'About Me',
                      icon: Icons.person_outline,
                      child: Text(
                        bio.isEmpty
                            ? 'You have not added an introduction yet. Tell fellow travellers a little about yourself.'
                            : bio,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.6,
                          color: bio.isEmpty
                              ? Colors.black45
                              : darkText,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    _sectionCard(
                      title: 'Travel Interests',
                      icon: Icons.explore_outlined,
                      child: interests.isEmpty
                          ? const Text(
                              'No travel interests added yet. Edit your profile to add some.',
                              style: TextStyle(
                                color: Colors.black45,
                                height: 1.5,
                              ),
                            )
                          : Wrap(
                              spacing: 9,
                              runSpacing: 10,
                              children: interests.map((interest) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 9,
                                  ),
                                  decoration: BoxDecoration(
                                    color: softGreen,
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  child: Text(
                                    interest,
                                    style: const TextStyle(
                                      color: forestGreen,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                    ),

                    const SizedBox(height: 16),

                    _verificationCard(isVerified),

                    const SizedBox(height: 20),

                    Text(
                      'Travel Together • Explore Together, Travel Safely',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _profileHeader(
    BuildContext context, {
    required String name,
    required String email,
    required String city,
    String? photoUrl,
    String? coverUrl,
    required bool isVerified,
  }) {
    return Column(
      children: [
        SizedBox(
          height: 205,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 170,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: forestGreen,
                  image: DecorationImage(
                    image: coverUrl != null && coverUrl.isNotEmpty
                        ? NetworkImage(coverUrl)
                        : const NetworkImage(
                            'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=1200',
                          ),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.05),
                        Colors.black.withValues(alpha: 0.35),
                      ],
                    ),
                  ),
                  padding: const EdgeInsets.all(20),
                  alignment: Alignment.topLeft,
                  child: const Text(
                    'TRAVEL TOGETHER',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),

              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: CircleAvatar(
                      radius: 53,
                      backgroundColor: softGreen,
                      backgroundImage:
                          photoUrl != null && photoUrl.isNotEmpty
                              ? NetworkImage(photoUrl)
                              : null,
                      child: photoUrl == null || photoUrl.isEmpty
                          ? const Icon(
                              Icons.person,
                              size: 55,
                              color: forestGreen,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: darkText,
                      ),
                    ),
                  ),
                  if (isVerified) ...[
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.verified,
                      color: forestGreen,
                      size: 21,
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 5),

              Text(
                email,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 13,
                ),
              ),

              if (city.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.location_on,
                      color: forestGreen,
                      size: 17,
                    ),
                    Text(
                      city,
                      style: const TextStyle(
                        color: forestGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _statCard(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: forestGreen.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: forestGreen, size: 23),
          const SizedBox(height: 9),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: forestGreen.withValues(alpha: 0.045),
            blurRadius: 13,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: forestGreen, size: 21),
              const SizedBox(width: 9),
              Text(
                title,
                style: const TextStyle(
                  color: darkText,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _verificationCard(bool isVerified) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: softGreen,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isVerified
                ? Icons.verified_user
                : Icons.shield_outlined,
            color: forestGreen,
            size: 31,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isVerified
                      ? 'Verified Traveller'
                      : 'Verification Pending',
                  style: const TextStyle(
                    color: forestGreen,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isVerified
                      ? 'Your profile is verified and ready for new travel experiences.'
                      : 'Your traveller profile has not yet been verified.',
                  style: const TextStyle(
                    color: darkText,
                    fontSize: 12,
                    height: 1.5,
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

class EditTravellerProfileScreen extends StatefulWidget {
  final Map<String, dynamic> profile;

  const EditTravellerProfileScreen({
    super.key,
    required this.profile,
  });

  @override
  State<EditTravellerProfileScreen> createState() =>
      _EditTravellerProfileScreenState();
}

class _EditTravellerProfileScreenState
    extends State<EditTravellerProfileScreen> {
  final user = FirebaseAuth.instance.currentUser!;
  final picker = ImagePicker();

  late final TextEditingController nameController;
  late final TextEditingController cityController;
  late final TextEditingController bioController;
  late final TextEditingController emailController;

  final List<String> allInterests = [
    'Adventure',
    'Photography',
    'Beaches',
    'Culture',
    'Food',
    'Nature',
    'Camping',
    'History',
    'Wildlife',
    'Shopping',
  ];

  final List<String> travelStyles = [
    'Adventure',
    'Solo Travel',
    'Family Travel',
    'Budget Travel',
    'Luxury Travel',
    'Food and Culture',
    'Pilgrimage',
    'Nature and Wildlife',
  ];

  late List<String> selectedInterests;
  late String travelStyle;

  File? selectedPhoto;
  File? selectedCover;
  bool saving = false;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.profile['fullName']?.toString() ??
          user.displayName ??
          '',
    );

    cityController = TextEditingController(
      text: widget.profile['city']?.toString() ?? '',
    );

    bioController = TextEditingController(
      text: widget.profile['bio']?.toString() ?? '',
    );

    emailController = TextEditingController(
      text: user.email ?? '',
    );

    selectedInterests = List<String>.from(
      widget.profile['interests'] ?? [],
    );

    final savedStyle = widget.profile['travelStyle']?.toString();

    travelStyle = travelStyles.contains(savedStyle)
        ? savedStyle!
        : 'Adventure';
  }

  @override
  void dispose() {
    nameController.dispose();
    cityController.dispose();
    bioController.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<void> chooseImage({required bool cover}) async {
    try {
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (image == null || !mounted) return;

      setState(() {
        if (cover) {
          selectedCover = File(image.path);
        } else {
          selectedPhoto = File(image.path);
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Image selected. Permanent cloud upload is not configured yet.',
          ),
        ),
      );
    } catch (e) {
      message('Could not select image: $e');
    }
  }

  Future<void> saveChanges() async {
    if (saving) return;

    final name = nameController.text.trim();
    final city = cityController.text.trim();

    if (name.isEmpty || city.isEmpty) {
      message('Please enter your name and city.');
      return;
    }

    setState(() => saving = true);

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
        'uid': user.uid,
        'fullName': name,
        'email': user.email ?? '',
        'city': city,
        'bio': bioController.text.trim(),
        'interests': selectedInterests,
        'travelStyle': travelStyle,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await user.updateDisplayName(name);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: forestGreen,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      message('Could not save profile: $e');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  void message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Widget inputField(
    String label,
    TextEditingController controller, {
    int lines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        maxLines: lines,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: pageBackground,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: Colors.white,
        foregroundColor: darkText,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Update your travel identity',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Help fellow travellers get to know you.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 22),

          _imagePickerTile(
            title: 'Profile Photo',
            file: selectedPhoto,
            existingUrl: widget.profile['photoUrl']?.toString(),
            onTap: () => chooseImage(cover: false),
            isCover: false,
          ),

          const SizedBox(height: 15),

          _imagePickerTile(
            title: 'Cover Photo',
            file: selectedCover,
            existingUrl: widget.profile['coverUrl']?.toString(),
            onTap: () => chooseImage(cover: true),
            isCover: true,
          ),

          const SizedBox(height: 24),

          _editCard(
            title: 'Personal Information',
            child: Column(
              children: [
                inputField('Full Name', nameController),
                TextField(
                  readOnly: true,
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: 'Email Address',
                    helperText:
                        'Email changes require authentication.',
                    filled: true,
                    fillColor: pageBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                inputField('Current City', cityController),
                inputField(
                  'About Me',
                  bioController,
                  lines: 4,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          _editCard(
            title: 'Travel Preferences',
            child: DropdownButtonFormField<String>(
              initialValue: travelStyle,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Preferred Travel Style',
                filled: true,
                fillColor: pageBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13),
                  borderSide: BorderSide.none,
                ),
              ),
              items: travelStyles.map((style) {
                return DropdownMenuItem(
                  value: style,
                  child: Text(style),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => travelStyle = value);
                }
              },
            ),
          ),

          const SizedBox(height: 16),

          _editCard(
            title: 'Travel Interests',
            child: Wrap(
              spacing: 9,
              runSpacing: 10,
              children: allInterests.map((interest) {
                final selected =
                    selectedInterests.contains(interest);

                return FilterChip(
                  label: Text(interest),
                  selected: selected,
                  selectedColor: softGreen,
                  checkmarkColor: forestGreen,
                  side: BorderSide(
                    color: selected
                        ? forestGreen
                        : Colors.black12,
                  ),
                  onSelected: (value) {
                    setState(() {
                      if (value) {
                        selectedInterests.add(interest);
                      } else {
                        selectedInterests.remove(interest);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 25),

          SizedBox(
            height: 53,
            child: ElevatedButton(
              onPressed: saving ? null : saveChanges,
              style: ElevatedButton.styleFrom(
                backgroundColor: forestGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: saving
                  ? const CircularProgressIndicator(
                      color: Colors.white,
                    )
                  : const Text(
                      'Save Changes',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: saving
                  ? null
                  : () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: forestGreen,
                side: const BorderSide(color: forestGreen),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Cancel'),
            ),
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  Widget _imagePickerTile({
    required String title,
    required File? file,
    required String? existingUrl,
    required VoidCallback onTap,
    required bool isCover,
  }) {
    ImageProvider? image;

    if (file != null) {
      image = FileImage(file);
    } else if (existingUrl != null && existingUrl.isNotEmpty) {
      image = NetworkImage(existingUrl);
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        height: isCover ? 135 : 100,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Row(
          children: [
            if (isCover)
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: softGreen,
                    borderRadius: BorderRadius.circular(12),
                    image: image != null
                        ? DecorationImage(
                            image: image,
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: image == null
                      ? const Icon(
                          Icons.landscape,
                          color: forestGreen,
                          size: 38,
                        )
                      : null,
                ),
              )
            else
              CircleAvatar(
                radius: 36,
                backgroundColor: softGreen,
                backgroundImage: image,
                child: image == null
                    ? const Icon(
                        Icons.person,
                        color: forestGreen,
                        size: 36,
                      )
                    : null,
              ),
            const SizedBox(width: 15),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: darkText,
                  ),
                ),
                const SizedBox(height: 6),
                const Row(
                  children: [
                    Icon(
                      Icons.camera_alt_outlined,
                      size: 15,
                      color: forestGreen,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Choose image',
                      style: TextStyle(
                        color: forestGreen,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Spacer(),
            const Icon(
              Icons.chevron_right,
              color: Colors.black45,
            ),
          ],
        ),
      ),
    );
  }

  Widget _editCard({
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: darkText,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 17),
          child,
        ],
      ),
    );
  }
}
