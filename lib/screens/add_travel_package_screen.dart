
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddTravelPackageScreen extends StatefulWidget {
  const AddTravelPackageScreen({super.key});

  @override
  State<AddTravelPackageScreen> createState() =>
      _AddTravelPackageScreenState();
}

class _AddTravelPackageScreenState
    extends State<AddTravelPackageScreen> {
  final formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final destinationController = TextEditingController();
  final descriptionController = TextEditingController();
  final daysController = TextEditingController();
  final nightsController = TextEditingController();
  final priceController = TextEditingController();
  final groupSizeController = TextEditingController();
  final inclusionsController = TextEditingController();
  final exclusionsController = TextEditingController();

  String? selectedCategory;
  String selectedCurrency = 'INR';

  bool isSaving = false;
  bool isLoading = true;

  String businessName = '';

  final categories = [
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

  @override
  void initState() {
    super.initState();
    loadBusinessProfile();
  }

  @override
  void dispose() {
    titleController.dispose();
    destinationController.dispose();
    descriptionController.dispose();
    daysController.dispose();
    nightsController.dispose();
    priceController.dispose();
    groupSizeController.dispose();
    inclusionsController.dispose();
    exclusionsController.dispose();
    super.dispose();
  }

  Future<void> loadBusinessProfile() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('Please log in again.');
      }

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!userDoc.exists ||
          userDoc.data()?['accountType'] != 'travelPartner' ||
          userDoc.data()?['partnerStatus'] != 'approved') {
        throw Exception('Your partner account is not approved.');
      }

      final profileDoc = await FirebaseFirestore.instance
          .collection('partner_profiles')
          .doc(user.uid)
          .get();

      if (!profileDoc.exists ||
          profileDoc.data()?['profileCompleted'] != true) {
        throw Exception('Please complete your Business Profile first.');
      }

      businessName = profileDoc.data()?['businessName'] ?? '';
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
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

  String? requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  String? positiveNumberValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }

    final number = num.tryParse(value);

    if (number == null || number <= 0) {
      return 'Enter a valid number greater than zero';
    }

    return null;
  }

  Future<void> savePackage() async {
    if (!formKey.currentState!.validate()) return;

    if (selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a package category.'),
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

      // Verify partner approval and profile completion again.
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final profileDoc = await FirebaseFirestore.instance
          .collection('partner_profiles')
          .doc(user.uid)
          .get();

      if (!userDoc.exists ||
          userDoc.data()?['accountType'] != 'travelPartner' ||
          userDoc.data()?['partnerStatus'] != 'approved') {
        throw Exception('Your partner account is not approved.');
      }

      if (!profileDoc.exists ||
          profileDoc.data()?['profileCompleted'] != true) {
        throw Exception('Complete your Business Profile first.');
      }

      final packageData = {
        'partnerId': user.uid,
        'businessName': profileDoc.data()?['businessName'] ?? '',
        'title': titleController.text.trim(),
        'destination': destinationController.text.trim(),
        'category': selectedCategory,
        'description': descriptionController.text.trim(),
        'durationDays': int.parse(daysController.text.trim()),
        'durationNights': int.parse(nightsController.text.trim()),
        'price': double.parse(priceController.text.trim()),
        'currency': selectedCurrency,
        'groupSize': int.parse(groupSizeController.text.trim()),
        'inclusions': inclusionsController.text
            .split('\n')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        'exclusions': exclusionsController.text
            .split('\n')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        'status': 'published',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance
          .collection('travel_packages')
          .add(packageData);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Travel package published successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not publish package: $e'),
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

  Widget textField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator ?? requiredValidator,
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
        title: const Text('Add Travel Package'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF173B70),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F0FF),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.card_travel,
                            size: 34,
                            color: Color(0xFF2457A7),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Create Your Travel Package',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF173B70),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text('Business: $businessName'),
                          const SizedBox(height: 8),
                          const Text(
                            'Your package will be published automatically after saving.',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    const Text(
                      'Package Information',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 18),

                    textField(
                      label: 'Package Title',
                      controller: titleController,
                      icon: Icons.title,
                    ),

                    textField(
                      label: 'Destination',
                      controller: destinationController,
                      icon: Icons.location_on,
                    ),

                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      decoration: InputDecoration(
                        labelText: 'Package Category',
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
                      validator: (value) =>
                          value == null ? 'Select a category' : null,
                    ),

                    const SizedBox(height: 18),

                    textField(
                      label: 'Package Description',
                      controller: descriptionController,
                      icon: Icons.description,
                      maxLines: 5,
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Duration and Group Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 18),

                    textField(
                      label: 'Duration (Days)',
                      controller: daysController,
                      icon: Icons.calendar_today,
                      keyboardType: TextInputType.number,
                      validator: positiveNumberValidator,
                    ),

                    textField(
                      label: 'Duration (Nights)',
                      controller: nightsController,
                      icon: Icons.nightlight,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter the number of nights';
                        }
                        final number = int.tryParse(value);
                        if (number == null || number < 0) {
                          return 'Enter a valid number of nights';
                        }
                        return null;
                      },
                    ),

                    textField(
                      label: 'Maximum Group Size',
                      controller: groupSizeController,
                      icon: Icons.groups,
                      keyboardType: TextInputType.number,
                      validator: positiveNumberValidator,
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Package Price',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 18),

                    DropdownButtonFormField<String>(
                      initialValue: selectedCurrency,
                      decoration: InputDecoration(
                        labelText: 'Currency',
                        prefixIcon: const Icon(Icons.currency_exchange),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'INR',
                          child: Text('INR - Indian Rupee'),
                        ),
                        DropdownMenuItem(
                          value: 'USD',
                          child: Text('USD - US Dollar'),
                        ),
                        DropdownMenuItem(
                          value: 'EUR',
                          child: Text('EUR - Euro'),
                        ),
                        DropdownMenuItem(
                          value: 'GBP',
                          child: Text('GBP - British Pound'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            selectedCurrency = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 18),

                    textField(
                      label: 'Price Per Person',
                      controller: priceController,
                      icon: Icons.payments,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      validator: positiveNumberValidator,
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Package Includes and Excludes',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 18),

                    textField(
                      label: 'Inclusions (one item per line)',
                      controller: inclusionsController,
                      icon: Icons.check_circle_outline,
                      maxLines: 4,
                      validator: (value) => null,
                    ),

                    textField(
                      label: 'Exclusions (one item per line)',
                      controller: exclusionsController,
                      icon: Icons.cancel_outlined,
                      maxLines: 4,
                      validator: (value) => null,
                    ),

                    const SizedBox(height: 10),

                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        onPressed: isSaving ? null : savePackage,
                        icon: const Icon(Icons.publish),
                        label: isSaving
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'Publish Travel Package',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2457A7),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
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
