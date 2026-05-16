import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/payment_service.dart';

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  late Future<Map<String, dynamic>> _earningsSummaryFuture;
  late Future<List<Transaction>> _earningsTransactionsFuture;
  late Future<List<Withdrawal>> _withdrawalsFuture;

  @override
  void initState() {
    super.initState();
    _refreshEarnings();
  }

  void _refreshEarnings() {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      _earningsSummaryFuture =
          PaymentService.getEarningsSummary(currentUser.uid);
      _earningsTransactionsFuture =
          PaymentService.getLandlordEarnings(landlordId: currentUser.uid);
      _withdrawalsFuture =
          PaymentService.getLandlordWithdrawals(landlordId: currentUser.uid);
    }
  }

  void _showWithdrawOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Select Withdrawal Method',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 20),
              _buildPaymentOption(
                  context, 'GCash', Colors.blue, Icons.account_balance_wallet),
              _buildPaymentOption(context, 'Maya', Colors.green, Icons.wallet),
              _buildPaymentOption(
                  context, 'BDO', Colors.indigo, Icons.account_balance),
              _buildPaymentOption(
                  context, 'BPI', Colors.red, Icons.account_balance),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPaymentOption(
      BuildContext context, String name, Color color, IconData icon) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(
        name,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      trailing:
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: () {
        Navigator.pop(context);
        _showWithdrawForm(context, name, color);
      },
    );
  }

  void _showWithdrawForm(BuildContext context, String method, Color color) {
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Withdraw to $method',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '₱ ',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _handleWithdraw(context, method, color, controller.text),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Confirm Withdrawal'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleWithdraw(
    BuildContext context,
    String method,
    Color color,
    String amountText,
  ) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final parsedAmount = double.tryParse(amountText.replaceAll(',', '')) ?? 0;

    final result = await PaymentService.requestWithdrawal(
      landlordId: currentUser.uid,
      method: method,
      amount: parsedAmount,
    );

    if (!mounted) return;

    final success = result['success'] == true;
    if (success) {
      setState(() => _refreshEarnings());
      Navigator.pop(context);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message']?.toString() ?? 'Withdrawal update'),
        backgroundColor: success ? color : Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _formatCurrency(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }

  String _formatDate(DateTime dateTime) {
    return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF3F4F6);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: const Text(
          'Earnings & Revenue',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back_ios, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _earningsSummaryFuture,
        builder: (context, summarySnapshot) {
          if (summarySnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (summarySnapshot.hasError) {
            return _buildErrorView();
          }

          final summary = summarySnapshot.data ?? {};

          return FutureBuilder<List<Transaction>>(
            future: _earningsTransactionsFuture,
            builder: (context, transactionsSnapshot) {
              return RefreshIndicator(
                onRefresh: () async {
                  setState(() => _refreshEarnings());
                  await Future.wait([
                    _earningsSummaryFuture,
                    _earningsTransactionsFuture,
                    _withdrawalsFuture,
                  ]);
                },
                child: _buildContent(
                    context, summary, transactionsSnapshot.data ?? []),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 12),
          const Text(
            'Something went wrong',
            style: TextStyle(color: Colors.red),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => setState(() => _refreshEarnings()),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, Map<String, dynamic> summary,
      List<Transaction> transactions) {
    const primaryBlue = Color(0xFF425E7A);
    final totalEarnings = ((summary['total_earnings'] as num?) ?? 0.0).toDouble();
    final availableBalance = ((summary['available_balance'] as num?) ?? 0.0).toDouble();
    final totalWithdrawn = ((summary['total_withdrawn'] as num?) ?? 0.0).toDouble();
    final netRevenue = ((summary['net_revenue'] as num?) ?? 0.0).toDouble();
    final rentEarnings = ((summary['rent_earnings'] as num?) ?? 0.0).toDouble();
    final depositEarnings = ((summary['deposit_earnings'] as num?) ?? 0.0).toDouble();
    final utilitiesEarnings =
      ((summary['utilities_earnings'] as num?) ?? 0.0).toDouble();
    final maintenanceEarnings =
      ((summary['maintenance_earnings'] as num?) ?? 0.0).toDouble();
    final otherEarnings = ((summary['other_earnings'] as num?) ?? 0.0).toDouble();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Balance Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [primaryBlue, Color(0xFF2B4CBF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Earnings',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Text(
                  '₱ ${_formatCurrency(totalEarnings)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildBalanceStat(
                        'Available',
                        '₱ ${_formatCurrency(availableBalance)}',
                        Colors.white),
                    _buildBalanceStat(
                        'Transactions',
                        '${summary['transaction_count'] ?? 0}',
                        Colors.white),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _showWithdrawOptions(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: primaryBlue,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Withdraw Funds',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Revenue Breakdown',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _buildRevenueRow('Net Revenue', netRevenue, isEmphasis: true),
                const SizedBox(height: 8),
                _buildRevenueRow('Total Withdrawn', totalWithdrawn),
                const Divider(height: 24),
                _buildRevenueRow('Rent', rentEarnings),
                _buildRevenueRow('Deposits', depositEarnings),
                _buildRevenueRow('Utilities', utilitiesEarnings),
                _buildRevenueRow('Maintenance', maintenanceEarnings),
                if (otherEarnings > 0)
                  _buildRevenueRow('Other', otherEarnings),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Recent Payments',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87),
          ),
          const SizedBox(height: 16),
          if (transactions.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: Text(
                  'No transactions yet',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ...transactions.map((transaction) {
              return _buildTransactionItem(transaction);
            }),
          const SizedBox(height: 24),
          const Text(
            'Recent Withdrawals',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87),
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<Withdrawal>>(
            future: _withdrawalsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final withdrawals = snapshot.data ?? [];
              if (withdrawals.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Text(
                      'No withdrawals yet',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                );
              }

              return Column(
                children: withdrawals
                    .map((withdrawal) => _buildWithdrawalItem(withdrawal))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueRow(String label, double amount,
      {bool isEmphasis = false}) {
    final textStyle = TextStyle(
      fontSize: isEmphasis ? 16 : 14,
      fontWeight: isEmphasis ? FontWeight.bold : FontWeight.w600,
      color: Colors.black87,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: textStyle),
        Text('₱ ${_formatCurrency(amount)}', style: textStyle),
      ],
    );
  }

  Widget _buildBalanceStat(String title, String amount, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: TextStyle(color: color.withOpacity(0.7), fontSize: 12)),
        Text(amount,
            style: TextStyle(
                color: color, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildTransactionItem(Transaction transaction) {
    const textDark = Color(0xFF1F2937);
    const textMuted = Color(0xFF6B7280);
    const borderColor = Color(0xFFE5E7EB);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor)),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.green.shade50,
            child: const Icon(Icons.arrow_downward, color: Colors.green),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(transaction.senderName,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: textDark)),
                const SizedBox(height: 4),
                Text(
                    '${transaction.type.toUpperCase()} • ${_formatDate(transaction.createdAt)}',
                    style: const TextStyle(color: textMuted, fontSize: 13)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('₱${_formatCurrency(transaction.amount)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.green)),
              const SizedBox(height: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Received',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.green.shade800,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWithdrawalItem(Withdrawal withdrawal) {
    const textDark = Color(0xFF1F2937);
    const textMuted = Color(0xFF6B7280);
    const borderColor = Color(0xFFE5E7EB);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor)),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.orange.shade50,
            child: const Icon(Icons.arrow_upward, color: Colors.orange),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(withdrawal.method,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: textDark)),
                const SizedBox(height: 4),
                Text(
                    'WITHDRAWAL • ${_formatDate(withdrawal.createdAt)}',
                    style: const TextStyle(color: textMuted, fontSize: 13)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('₱${_formatCurrency(withdrawal.amount)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.orange)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEDD5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  withdrawal.status.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF9A3412),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
