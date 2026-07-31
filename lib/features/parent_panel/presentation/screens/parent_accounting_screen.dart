import 'package:flutter/material.dart';
import '../../../../services/parent_panel_service.dart';
import '../../../../models/accounting_models.dart';
import '../../../../theme/app_theme.dart';
import 'package:intl/intl.dart';

class ParentAccountingScreen extends StatefulWidget {
  const ParentAccountingScreen({super.key});

  @override
  State<ParentAccountingScreen> createState() => _ParentAccountingScreenState();
}

class _ParentAccountingScreenState extends State<ParentAccountingScreen> {
  final ParentPanelService _service = ParentPanelService();
  List<PaymentPlan> _paymentPlans = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAccountingData();
  }

  Future<void> _loadAccountingData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final plans = await _service.getMyInstallments();
      if (mounted) {
        setState(() {
          _paymentPlans = plans;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().contains('404')
              ? 'Henüz adınıza tanımlanmış bir ödeme planı bulunmamaktadır.'
              : 'Ödeme ve taksit bilgileri yüklenirken bir hata oluştu: $e';
          _isLoading = false;
        });
      }
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd MMMM yyyy', 'tr_TR').format(date);
  }

  String _formatAmount(double amount, String currency) {
    final currencySymbol = currency == 'TRY' ? '₺' : currency;
    final formatter = NumberFormat.currency(locale: 'tr_TR', symbol: currencySymbol, decimalDigits: 2);
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    Widget content;

    if (_isLoading) {
      content = const Center(
        child: CircularProgressIndicator(color: Color(0xFF059669)),
      );
    } else if (_errorMessage != null) {
      content = RefreshIndicator(
        onRefresh: _loadAccountingData,
        color: const Color(0xFF059669),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.7,
            alignment: Alignment.center,
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.info_outline_rounded, size: 64, color: Colors.amber),
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _loadAccountingData,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text("Yenile"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF059669),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } else if (_paymentPlans.isEmpty) {
      content = RefreshIndicator(
        onRefresh: _loadAccountingData,
        color: const Color(0xFF059669),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.7,
            alignment: Alignment.center,
            child: const Padding(
              padding: EdgeInsets.all(24.0),
              child: Text(
                "Aktif bir ödeme planı bulunmamaktadır.",
                style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      );
    } else {
      content = RefreshIndicator(
        onRefresh: _loadAccountingData,
        color: const Color(0xFF059669),
        child: ListView.builder(
          itemCount: _paymentPlans.length,
          padding: const EdgeInsets.all(16),
          itemBuilder: (context, index) {
            final plan = _paymentPlans[index];
            return _buildPaymentPlanCard(plan);
          },
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: const Text(
          'Ödeme ve Taksit Takibi',
          style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 16),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
      ),
      body: content,
    );
  }

  Widget _buildPaymentPlanCard(PaymentPlan plan) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top financial summary card
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.grey.shade200),
          ),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Öğrenim Dönemi: ${plan.academicYear}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: plan.status.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        plan.status.label,
                        style: TextStyle(
                          color: plan.status.color,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                if (plan.description != null && plan.description!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    plan.description!,
                    style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                  ),
                ],
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSummaryItem('Toplam Tutar', _formatAmount(plan.totalAmount, plan.currency), Colors.black87),
                    if (plan.discountAmount > 0)
                      _buildSummaryItem('İndirim', '-${_formatAmount(plan.discountAmount, plan.currency)}', Colors.redAccent),
                    _buildSummaryItem('Net Tutar', _formatAmount(plan.netAmount, plan.currency), const Color(0xFF047857)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSummaryItem('Ödenen', _formatAmount(plan.totalPaid, plan.currency), Colors.blueAccent),
                    _buildSummaryItem('Kalan Miktar', _formatAmount(plan.remainingAmount, plan.currency), plan.remainingAmount > 0 ? Colors.amber.shade800 : Colors.green),
                  ],
                ),
                const SizedBox(height: 20),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Ödeme İlerlemesi',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
                        ),
                        Text(
                          '%${(plan.completionProgress * 100).toStringAsFixed(0)}',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: plan.remainingAmount == 0 ? Colors.green : const Color(0xFF047857)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: plan.completionProgress,
                        backgroundColor: const Color(0xFFE2E8F0),
                        color: plan.remainingAmount == 0 ? Colors.green : const Color(0xFF059669),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Taksit Detayları',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Installment list
        ...plan.installments.map((inst) => _buildInstallmentItem(inst, plan.currency)),
      ],
    );
  }

  Widget _buildSummaryItem(String label, String value, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppTheme.textMuted, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget _buildInstallmentItem(Installment inst, String currency) {
    final isPaid = inst.status == InstallmentStatus.paid;
    final isOverdue = inst.status == InstallmentStatus.overdue;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isOverdue ? Colors.red.shade200 : Colors.grey.shade200,
          width: isOverdue ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: inst.status.color.withOpacity(0.1),
                  radius: 18,
                  child: Text(
                    inst.installmentNumber,
                    style: TextStyle(
                      color: inst.status.color,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${inst.installmentNumber}. Taksit Ödemesi',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.calendar_month_rounded, size: 12, color: AppTheme.textMuted),
                          const SizedBox(width: 4),
                          Text(
                            'Son Ödeme: ${_formatDate(inst.dueDate)}',
                            style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: inst.status.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    inst.status.label,
                    style: TextStyle(
                      color: inst.status.color,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Tutar', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                    Text(
                      _formatAmount(inst.amount, currency),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text('Ödenen', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                    Text(
                      _formatAmount(inst.paidAmount, currency),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: inst.paidAmount > 0 ? Colors.green : AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Kalan', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                    Text(
                      _formatAmount(inst.amount - inst.paidAmount, currency),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: (inst.amount - inst.paidAmount) > 0 ? (isOverdue ? Colors.red : Colors.amber.shade800) : Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (inst.paidDate != null || inst.paymentMethod != null || (inst.receiptNumber != null && inst.receiptNumber!.isNotEmpty)) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (inst.paidDate != null)
                      _buildDetailRow('Ödeme Tarihi', _formatDate(inst.paidDate!)),
                    if (inst.paymentMethod != null)
                      _buildDetailRow('Ödeme Türü', inst.paymentMethod!.label),
                    if (inst.receiptNumber != null && inst.receiptNumber!.isNotEmpty)
                      _buildDetailRow('Dekont No', inst.receiptNumber!),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted, fontWeight: FontWeight.bold)),
          Text(value, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
