
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const Color bookingBlue = Color(0xFF1769AA);
const Color bookingLightBlue = Color(0xFFEAF4FF);
const Color bookingNavy = Color(0xFF172D46);
const Color bookingMuted = Color(0xFF718096);

class BookingCheckoutScreen extends StatefulWidget {
  final String packageId;
  final Map<String, dynamic> package;

  const BookingCheckoutScreen({
    super.key,
    required this.packageId,
    required this.package,
  });

  @override
  State<BookingCheckoutScreen> createState() =>
      _BookingCheckoutScreenState();
}

class _BookingCheckoutScreenState
    extends State<BookingCheckoutScreen> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();

  DateTime? selectedTravelDate;
  int numberOfPeople = 1;
  bool isSaving = false;

  double get pricePerPerson {
    final value = widget.package['price'];
    return value is num ? value.toDouble() : 0;
  }

  int get maximumPeople {
    final value = widget.package['groupSize'];
    return value is num && value > 0 ? value.toInt() : 20;
  }

  double get totalAmount => pricePerPerson * numberOfPeople;

  String get currency {
    return widget.package['currency']?.toString() ?? 'INR';
  }

  String get currencySymbol {
    switch (currency) {
      case 'INR':
        return '₹';
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      default:
        return '$currency ';
    }
  }

  String get formattedTotal {
    return '$currencySymbol${totalAmount.toStringAsFixed(2)}';
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> chooseTravelDate() async {
    final today = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: selectedTravelDate ??
          today.add(const Duration(days: 7)),
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: today.add(const Duration(days: 730)),
      helpText: 'Select your travel date',
    );

    if (selected != null) {
      setState(() {
        selectedTravelDate = selected;
      });
    }
  }

  Future<void> saveBooking() async {
    if (isSaving) return;

    if (!formKey.currentState!.validate()) return;

    if (selectedTravelDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your travel date.'),
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to continue.'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final firestore = FirebaseFirestore.instance;

      final userDoc = await firestore
          .collection('users')
          .doc(user.uid)
          .get();

      if (!userDoc.exists ||
          userDoc.data()?['accountType'] != 'traveller') {
        throw Exception('Only traveller accounts can make bookings.');
      }

      final packageDoc = await firestore
          .collection('travel_packages')
          .doc(widget.packageId)
          .get();

      if (!packageDoc.exists ||
          packageDoc.data()?['status'] != 'published') {
        throw Exception(
          'This travel package is no longer available.',
        );
      }

      final currentPackage = packageDoc.data()!;

      final currentPrice = currentPackage['price'];
      final currentGroupSize = currentPackage['groupSize'];

      if (currentPrice is! num ||
          currentGroupSize is! num ||
          currentPrice <= 0 ||
          numberOfPeople > currentGroupSize.toInt()) {
        throw Exception(
          'The package details have changed. Please try again.',
        );
      }


      final partnerId =
          currentPackage['partnerId']?.toString() ?? '';

      if (partnerId.isEmpty) {
        throw Exception('Travel partner information is missing.');
      }

      final bookingData = {
        'travellerId': user.uid,
        'packageId': widget.packageId,
        'packageTitle':
            currentPackage['title']?.toString() ?? '',
        'destination':
            currentPackage['destination']?.toString() ?? '',
        'partnerId': partnerId,
        'businessName':
            currentPackage['businessName']?.toString() ?? '',
        'travellerName': nameController.text.trim(),
        'travellerEmail': emailController.text.trim(),
        'travellerPhone': phoneController.text.trim(),
        'numberOfPeople': numberOfPeople,
        'travelDate': Timestamp.fromDate(selectedTravelDate!),
        'pricePerPerson': currentPrice.toDouble(),
        'currency':
            currentPackage['currency']?.toString() ?? 'INR',
        'totalAmount':
            currentPrice.toDouble() * numberOfPeople,
        'status': 'pendingPayment',
        'paymentStatus': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final bookingRef = await firestore
          .collection('bookings')
          .add(bookingData);

      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            icon: const Icon(
              Icons.check_circle_outline,
              color: bookingBlue,
              size: 48,
            ),
            title: const Text('Booking details saved'),
            content: const Text(
              'Your booking details have been saved. '
              'Your booking is not confirmed yet. '
              'Continue to payment when the payment gateway is available.',
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('OK'),
              ),
            ],
          );
        },
      );

      if (!mounted) return;

      Navigator.pop(context);
      debugPrint('Booking created: ${bookingRef.id}');
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to save booking: $error',
          ),
        ),
      );
    }
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: bookingNavy,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title =
        widget.package['title']?.toString() ?? 'Travel Package';

    final destination =
        widget.package['destination']?.toString() ?? '';

    final durationDays =
        widget.package['durationDays']?.toString() ?? '0';

    final durationNights =
        widget.package['durationNights']?.toString() ?? '0';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
        title: const Text('Book Your Trip'),
        backgroundColor: Colors.white,
        foregroundColor: bookingNavy,
        elevation: 0,
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(17),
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
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: bookingNavy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: bookingBlue,
                        size: 18,
                      ),
                      const SizedBox(width: 5),
                      Expanded(child: Text(destination)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$durationDays Days / $durationNights Nights',
                    style: const TextStyle(
                      color: bookingMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '$currencySymbol${pricePerPerson.toStringAsFixed(2)} per person',
                    style: const TextStyle(
                      color: bookingBlue,
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 23),

            sectionTitle('1. Select travel date'),

            InkWell(
              onTap: chooseTravelDate,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFE5EDF5),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_month,
                      color: bookingBlue,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        selectedTravelDate == null
                            ? 'Choose your travel date'
                            : '${selectedTravelDate!.day}/${selectedTravelDate!.month}/${selectedTravelDate!.year}',
                        style: const TextStyle(
                          color: bookingNavy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 15,
                      color: bookingMuted,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 23),

            sectionTitle('2. Number of travellers'),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'People travelling',
                          style: TextStyle(
                            color: bookingNavy,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Choose the total number of people.',
                          style: TextStyle(
                            color: bookingMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: numberOfPeople > 1
                        ? () {
                            setState(() {
                              numberOfPeople--;
                            });
                          }
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                    color: bookingBlue,
                  ),
                  Text(
                    '$numberOfPeople',
                    style: const TextStyle(
                      color: bookingNavy,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: numberOfPeople < maximumPeople
                        ? () {
                            setState(() {
                              numberOfPeople++;
                            });
                          }
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                    color: bookingBlue,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 7),

            Text(
              'Maximum group size: $maximumPeople people',
              style: const TextStyle(
                color: bookingMuted,
                fontSize: 11,
              ),
            ),

            const SizedBox(height: 23),

            sectionTitle('3. Lead traveller details'),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full name',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email address',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null ||
                          !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch(value.trim())) {
                        return 'Enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone number',
                      prefixIcon: Icon(Icons.phone_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null ||
                          value.trim().length < 7) {
                        return 'Enter a valid phone number';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 23),

            sectionTitle('4. Booking price'),

            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: bookingLightBlue,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _priceRow(
                    'Price per person',
                    '$currencySymbol${pricePerPerson.toStringAsFixed(2)}',
                  ),
                  const SizedBox(height: 10),
                  _priceRow(
                    'Number of people',
                    '$numberOfPeople',
                  ),
                  const Divider(height: 24),
                  _priceRow(
                    'Total amount',
                    formattedTotal,
                    bold: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: isSaving ? null : saveBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: bookingBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: isSaving
                    ? const SizedBox(
                        height: 23,
                        width: 23,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Save Booking Details',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Your booking is not confirmed until payment has been successfully completed and verified.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: bookingMuted,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _priceRow(
    String label,
    String value, {
    bool bold = false,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: bookingNavy,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              fontSize: bold ? 15 : 13,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: bookingBlue,
            fontWeight: FontWeight.bold,
            fontSize: bold ? 18 : 14,
          ),
        ),
      ],
    );
  }
}
