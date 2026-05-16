import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/payment_service.dart';
import 'payment_success_screen.dart';

// =============================================
// MAIN PAYMENT SCREEN
// =============================================
class PaymentScreen extends StatefulWidget {
  final String propertyId;
  final String propertyTitle;
  final String propertyLocation;
  final String propertyImage;
  final double monthlyRent;
  final String moveInDate;
  final String duration;
  final double securityDeposit;
  final double serviceFee;

  const PaymentScreen({
    super.key,
    required this.propertyId,
    required this.propertyTitle,
    required this.propertyLocation,
    required this.propertyImage,
    required this.monthlyRent,
    required this.moveInDate,
    required this.duration,
    required this.securityDeposit,
    required this.serviceFee,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _cardholderController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  final TextEditingController _billingAddressController =
      TextEditingController();

  bool _isProcessing = false;

  double get _totalAmount =>
      widget.monthlyRent + widget.securityDeposit + widget.serviceFee;

  @override
  void dispose() {
    _cardNumberController.dispose();
    _cardholderController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _billingAddressController.dispose();
    super.dispose();
  }

  String _formatCurrency(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }

  Future<void> _handlePayment() async {
    // Basic validation
    if (_cardNumberController.text.trim().isEmpty ||
        _cardholderController.text.trim().isEmpty ||
        _expiryController.text.trim().isEmpty ||
        _cvvController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all card details'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isProcessing = true);

    try {
      // Get property details to find the landlord
      final propertyDoc = await FirebaseFirestore.instance
          .collection('properties')
          .doc(widget.propertyId)
          .get();

      if (!propertyDoc.exists) {
        throw Exception('Property not found');
      }

      final landlordId = propertyDoc.data()?['landlord_id'] ?? '';
      final landlordName = propertyDoc.data()?['landlord_name'] ?? 'Landlord';

      if (landlordId.isEmpty) {
        throw Exception('Landlord information not found');
      }

      // Process payment through the payment service
      final result = await PaymentService.processPayment(
        propertyId: widget.propertyId,
        propertyTitle: widget.propertyTitle,
        receiverId: landlordId,
        receiverName: landlordName,
        amount: _totalAmount,
        type: 'rent',
        description:
            'Monthly rent for ${widget.propertyTitle} - ${widget.moveInDate}',
      );

      if (!mounted) return;

      if (result['success'] == true) {
        // Navigate to success screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentSuccessScreen(
              bookingId: result['transaction_id'] ?? 'N/A',
              propertyTitle: widget.propertyTitle,
              amount: _totalAmount,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Payment failed'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF8FAFC);
    const textDark = Color(0xFF1F2937);
    const textMuted = Color(0xFF6B7280);
    const borderColor = Color(0xFFE5E7EB);
    const blue = Color(0xFF2563EB);
    const green = Color(0xFF16A34A);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
                children: [
                  // Top Bar
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, color: textDark),
                      ),
                      const Expanded(
                        child: Center(
                          child: Text('Payment',
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: textDark)),
                        ),
                      ),
                      const Row(children: [
                        Icon(Icons.lock_rounded, size: 17, color: green),
                        SizedBox(width: 4),
                        Text('Secure',
                            style: TextStyle(
                                fontSize: 14,
                                color: green,
                                fontWeight: FontWeight.w600)),
                      ]),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Divider(height: 1),
                  const SizedBox(height: 16),

                  // Property Info Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: borderColor)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: 74,
                            height: 74,
                            child: widget.propertyImage.isNotEmpty
                                ? Image.network(widget.propertyImage,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                        color: const Color(0xFFE5E7EB),
                                        child: const Icon(
                                            Icons.home_work_rounded,
                                            size: 30,
                                            color: Color(0xFF94A3B8))))
                                : Container(
                                    color: const Color(0xFFE5E7EB),
                                    child: const Icon(Icons.home_work_rounded,
                                        size: 30, color: Color(0xFF94A3B8))),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(widget.propertyTitle,
                                  style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: textDark)),
                              const SizedBox(height: 6),
                              Row(children: [
                                const Icon(Icons.location_on_outlined,
                                    size: 16, color: textMuted),
                                const SizedBox(width: 4),
                                Expanded(
                                    child: Text(widget.propertyLocation,
                                        style: const TextStyle(
                                            fontSize: 14, color: textMuted))),
                              ]),
                              const SizedBox(height: 10),
                              Row(children: [
                                const Icon(Icons.calendar_today_outlined,
                                    size: 15, color: textMuted),
                                const SizedBox(width: 6),
                                Text(widget.moveInDate,
                                    style: const TextStyle(
                                        fontSize: 14, color: textMuted)),
                                const SizedBox(width: 14),
                                const Text('•',
                                    style: TextStyle(
                                        fontSize: 16, color: textMuted)),
                                const SizedBox(width: 14),
                                Text(widget.duration,
                                    style: const TextStyle(
                                        fontSize: 14, color: textMuted)),
                              ]),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Payment Summary
                  _sectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle('Payment Summary'),
                        const SizedBox(height: 20),
                        _priceRow('Monthly Rent',
                            '₱${_formatCurrency(widget.monthlyRent)}'),
                        const SizedBox(height: 16),
                        _priceRow('Security Deposit',
                            '₱${_formatCurrency(widget.securityDeposit)}'),
                        const SizedBox(height: 16),
                        _priceRow('Service Fee',
                            '₱${_formatCurrency(widget.serviceFee)}'),
                        const SizedBox(height: 18),
                        const Divider(),
                        const SizedBox(height: 18),
                        Row(children: [
                          const Expanded(
                              child: Text('Total',
                                  style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: textDark))),
                          Text('₱${_formatCurrency(_totalAmount)}',
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: textDark)),
                        ]),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Card Details
                  _sectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle('Card Details'),
                        const SizedBox(height: 18),
                        _fieldLabel('Card Number'),
                        const SizedBox(height: 8),
                        _textField(
                            controller: _cardNumberController,
                            hint: '1234 5678 9012 3456',
                            suffixIcon: const Icon(Icons.credit_card_rounded,
                                color: textMuted)),
                        const SizedBox(height: 16),
                        _fieldLabel('Cardholder Name'),
                        const SizedBox(height: 8),
                        _textField(
                            controller: _cardholderController,
                            hint: 'Juan Dela Cruz'),
                        const SizedBox(height: 16),
                        Row(children: [
                          Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _fieldLabel('Expiry Date'),
                                  const SizedBox(height: 8),
                                  _textField(
                                      controller: _expiryController,
                                      hint: 'MM/YY'),
                                ]),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _fieldLabel('CVV'),
                                  const SizedBox(height: 8),
                                  _textField(
                                      controller: _cvvController, hint: '123'),
                                ]),
                          ),
                        ]),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Security Notice
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFBBF7D0))),
                    child: const Row(children: [
                      Icon(Icons.shield_rounded, color: green, size: 22),
                      SizedBox(width: 12),
                      Expanded(
                          child: Text(
                              'Your payment is encrypted and securely processed.',
                              style: TextStyle(
                                  fontSize: 14.5,
                                  color: Color(0xFF166534),
                                  fontWeight: FontWeight.w500))),
                    ]),
                  ),
                ],
              ),
            ),

            // Pay Button
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: borderColor))),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : _handlePayment,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: blue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14))),
                  child: _isProcessing
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : Text('Pay ₱${_formatCurrency(_totalAmount)}',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE5E7EB))),
        child: child);
  }

  Widget _sectionTitle(String text) {
    return Text(text,
        style: const TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1F2937)));
  }

  Widget _fieldLabel(String text) {
    return Text(text,
        style: const TextStyle(
            fontSize: 14.5,
            color: Color(0xFF1F2937),
            fontWeight: FontWeight.w500));
  }

  Widget _textField(
      {required TextEditingController controller,
      required String hint,
      Widget? suffixIcon}) {
    return TextField(
      controller: controller,
      style: const TextStyle(fontSize: 15.5, color: Color(0xFF1F2937)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 15, color: Color(0xFF9CA3AF)),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFD1D5DB))),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFD1D5DB))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.3)),
      ),
    );
  }

  Widget _priceRow(String label, String value) {
    return Row(children: [
      Expanded(
          child: Text(label,
              style:
                  const TextStyle(fontSize: 15.5, color: Color(0xFF4B5563)))),
      Text(value,
          style: const TextStyle(
              fontSize: 15.5,
              color: Color(0xFF1F2937),
              fontWeight: FontWeight.w600)),
    ]);
  }
}
