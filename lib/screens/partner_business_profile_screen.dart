
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PartnerBusinessProfileScreen extends StatefulWidget {
  const PartnerBusinessProfileScreen({super.key});

  @override
  State<PartnerBusinessProfileScreen> createState() =>
      _PartnerBusinessProfileScreenState();
}

class _PartnerBusinessProfileScreenState
    extends State<PartnerBusinessProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final businessNameController = TextEditingController();
  final contactPersonController = TextEditingController();
  final businessEmailController = TextEditingController();
  final phoneController = TextEditingController();
  final cityController = TextEditingController();
  final addressController = TextEditingController();
  final descriptionController = TextEditingController();
  final websiteController = TextEditingController();

  String? selectedCategory;

  bool isLoading = true;
  bool isSaving = false;
  bool profileExists = false;

  final List<String> categories = [
    'Travel Agency',
    'Tour Operator',
    'Adventure Travel',
    'Trekking and Camping',
    'Holiday Packages',
    'Transportation',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    loadBusinessProfile();
  }

  @override
  void dispose() {
    businessNameController.dispose();
    contactPersonController.dispose();
    businessEmailController.dispose();
    phoneController.dispose();
    cityController.dispose();
    addressController.dispose();
    descriptionController.dispose();
    websiteController.dispose();
    super.dispose();
  }

  Future<void> loadBusinessProfile() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('Please log in again.');
      }

      final document = await FirebaseFirestore.instance
          .collection('partner_profiles')
          .doc(user.uid)
          .get();

      if (document.exists) {
        final data = document.data()!;

        businessNameController.text = data['businessName'] ?? '';
        contactPersonController.text = data['contactPerson'] ?? '';
        businessEmailController.text = data['businessEmail'] ?? '';
        phoneController.text = data['phone'] ?? '';
        cityController.text = data['city'] ?? '';
        addressController.text = data['address'] ?? '';
        descriptionController.text = data['description'] ?? '';
        websiteController.text = data['website'] ?? '';

        final savedCategory = data['category'];

        if (categories.contains(savedCategory)) {
          selectedCategory = savedCategory;
        }

        profileExists = true;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load profile: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  String? validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  Future<void> saveBusinessProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a business category.'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('Please log in again.');
      }

      // Check that this account is an approved travel partner.
      final userDocument = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final userData = userDocument.data();

      if (!userDocument.exists ||
          userData?['accountType'] != 'travelPartner' ||
          userData?['partnerStatus'] != 'approved') {
        throw Exception(
          'Only approved travel partners can manage business profiles.',
        );
      }

      final profileReference = FirebaseFirestore.instance
          .collection('partner_profiles')
          .doc(user.uid);

      final existingProfile = await profileReference.get();

      final profileData = <String, dynamic>{
        'partnerId': user.uid,
        'businessName': businessNameController.text.trim(),
        'contactPerson': contactPersonController.text.trim(),
        'businessEmail': businessEmailController.text.trim(),
        'phone': phoneController.text.trim(),
        'category': selectedCategory,
        'city': cityController.text.trim(),
        'address': addressController.text.trim(),
        'description': descriptionController.text.trim(),
        'website': websiteController.text.trim(),
        'profileCompleted': true,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (!existingProfile.exists) {
        profileData['createdAt'] = FieldValue.serverTimestamp();
      }

      await profileReference.set(
        profileData,
        SetOptions(merge: true),
      );

      if (!mounted) return;

      setState(() {
        profileExists = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Business profile saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save profile: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Widget buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    bool required = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: required ? validateRequired : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FC),
      appBar: AppBar(
        title: const Text('Business Profile'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF173B70),
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F0FF),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.business,
                            size: 36,
                            color: Color(0xFF2457A7),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            profileExists
                                ? 'Update your business details'
                                : 'Set up your travel business',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF173B70),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Complete your business profile before adding travel packages.',
                            style: TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    const Text(
                      'Business Information',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 18),

                    buildTextField(
                      label: 'Business Name',
                      controller: businessNameController,
                      icon: Icons.business,
                    ),

                    buildTextField(
                      label: 'Contact Person Name',
                      controller: contactPersonController,
                      icon: Icons.person,
                    ),

                    buildTextField(
                      label: 'Business Email',
                      controller: businessEmailController,
                      icon: Icons.email,
                      keyboardType: TextInputType.emailAddress,
                    ),

                    buildTextField(
                      label: 'Phone Number',
                      controller: phoneController,
                      icon: Icons.phone,
                      keyboardType: TextInputType.phone,
                    ),

                   DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      decoration: InputDecoration(
                        labelText: 'Business Category',
                        prefixIcon: const Icon(Icons.category),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: categories.map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCategory = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Please select a category';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    buildTextField(
                      label: 'City',
                      controller: cityController,
                      icon: Icons.location_city,
                    ),

                    buildTextField(
                      label: 'Business Address',
                      controller: addressController,
                      icon: Icons.location_on,
                      maxLines: 2,
                    ),

                    buildTextField(
                      label: 'Business Description',
                      controller: descriptionController,
                      icon: Icons.description,
                      maxLines: 4,
                    ),

                    buildTextField(
                      label: 'Website (Optional)',
                      controller: websiteController,
                      icon: Icons.language,
                      required: false,
                      keyboardType: TextInputType.url,
                    ),

                    const SizedBox(height: 10),

                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: isSaving ? null : saveBusinessProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2457A7),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isSaving
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : Text(
                                profileExists
                                    ? 'Update Business Profile'
                                    : 'Save Business Profile',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ),
    );
  }
}
