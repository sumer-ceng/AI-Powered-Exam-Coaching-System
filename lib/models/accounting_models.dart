import 'package:flutter/material.dart';

enum PaymentPlanStatus {
  active(1, "Aktif", Colors.blue),
  completed(2, "Tamamlandı", Colors.green),
  cancelled(3, "İptal Edildi", Colors.red);

  final int value;
  final String label;
  final Color color;
  const PaymentPlanStatus(this.value, this.label, this.color);

  factory PaymentPlanStatus.fromValue(int val) {
    return PaymentPlanStatus.values.firstWhere(
      (e) => e.value == val,
      orElse: () => PaymentPlanStatus.active,
    );
  }
}

enum InstallmentStatus {
  pending(1, "Beklemede", Colors.amber),
  partialPaid(2, "Kısmi Ödendi", Colors.blue),
  paid(3, "Ödendi", Colors.green),
  overdue(4, "Vadesi Geçmiş", Colors.red);

  final int value;
  final String label;
  final Color color;
  const InstallmentStatus(this.value, this.label, this.color);

  factory InstallmentStatus.fromValue(int val) {
    return InstallmentStatus.values.firstWhere(
      (e) => e.value == val,
      orElse: () => InstallmentStatus.pending,
    );
  }
}

enum PaymentMethod {
  cash(1, "Nakit"),
  bankTransfer(2, "Havale/EFT"),
  creditCard(3, "Kredi Kartı"),
  other(4, "Diğer");

  final int value;
  final String label;
  const PaymentMethod(this.value, this.label);

  static PaymentMethod? fromValue(int? val) {
    if (val == null) return null;
    return PaymentMethod.values.firstWhere(
      (e) => e.value == val,
      orElse: () => PaymentMethod.other,
    );
  }
}

class Installment {
  final int id;
  final int paymentPlanId;
  final String installmentNumber;
  final double amount;
  final DateTime dueDate;
  final InstallmentStatus status;
  final double paidAmount;
  final DateTime? paidDate;
  final PaymentMethod? paymentMethod;
  final String? receiptNumber;

  Installment({
    required this.id,
    required this.paymentPlanId,
    required this.installmentNumber,
    required this.amount,
    required this.dueDate,
    required this.status,
    required this.paidAmount,
    this.paidDate,
    this.paymentMethod,
    this.receiptNumber,
  });

  factory Installment.fromJson(Map<String, dynamic> json) {
    final rawDueDate = json['dueDate'] ?? json['DueDate'];
    final rawPaidDate = json['paidDate'] ?? json['PaidDate'];
    final statusVal = (json['status'] ?? json['Status'] as num?)?.toInt() ?? 1;
    final methodVal = (json['paymentMethod'] ?? json['PaymentMethod'] as num?)?.toInt();

    return Installment(
      id: (json['id'] ?? json['Id'] as num?)?.toInt() ?? 0,
      paymentPlanId: (json['paymentPlanId'] ?? json['PaymentPlanId'] as num?)?.toInt() ?? 0,
      installmentNumber: (json['installmentNumber'] ?? json['InstallmentNumber'])?.toString() ?? '',
      amount: (json['amount'] ?? json['Amount'] as num?)?.toDouble() ?? 0.0,
      dueDate: rawDueDate != null ? DateTime.tryParse(rawDueDate.toString()) ?? DateTime.now() : DateTime.now(),
      status: InstallmentStatus.fromValue(statusVal),
      paidAmount: (json['paidAmount'] ?? json['PaidAmount'] as num?)?.toDouble() ?? 0.0,
      paidDate: rawPaidDate != null ? DateTime.tryParse(rawPaidDate.toString()) : null,
      paymentMethod: PaymentMethod.fromValue(methodVal),
      receiptNumber: (json['receiptNumber'] ?? json['ReceiptNumber'])?.toString(),
    );
  }
}

class PaymentPlan {
  final int id;
  final int studentId;
  final int parentId;
  final String academicYear;
  final double totalAmount;
  final String currency;
  final double discountAmount;
  final String? discountReason;
  final PaymentPlanStatus status;
  final String? description;
  final List<Installment> installments;

  PaymentPlan({
    required this.id,
    required this.studentId,
    required this.parentId,
    required this.academicYear,
    required this.totalAmount,
    required this.currency,
    required this.discountAmount,
    this.discountReason,
    required this.status,
    this.description,
    required this.installments,
  });

  double get netAmount => totalAmount - discountAmount;
  
  double get totalPaid {
    return installments.fold(0.0, (sum, item) => sum + item.paidAmount);
  }

  double get remainingAmount {
    final rem = netAmount - totalPaid;
    return rem < 0 ? 0.0 : rem;
  }

  double get completionProgress {
    if (netAmount <= 0) return 0.0;
    final progress = totalPaid / netAmount;
    return progress > 1.0 ? 1.0 : progress;
  }

  factory PaymentPlan.fromJson(Map<String, dynamic> json) {
    final statusVal = (json['status'] ?? json['Status'] as num?)?.toInt() ?? 1;
    final instList = (json['installments'] ?? json['Installments'] as List? ?? [])
        .map((e) => Installment.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    return PaymentPlan(
      id: (json['id'] ?? json['Id'] as num?)?.toInt() ?? 0,
      studentId: (json['studentId'] ?? json['StudentId'] as num?)?.toInt() ?? 0,
      parentId: (json['parentId'] ?? json['ParentId'] as num?)?.toInt() ?? 0,
      academicYear: (json['academicYear'] ?? json['AcademicYear'])?.toString() ?? '',
      totalAmount: (json['totalAmount'] ?? json['TotalAmount'] as num?)?.toDouble() ?? 0.0,
      currency: (json['currency'] ?? json['Currency'])?.toString() ?? 'TRY',
      discountAmount: (json['discountAmount'] ?? json['DiscountAmount'] as num?)?.toDouble() ?? 0.0,
      discountReason: (json['discountReason'] ?? json['DiscountReason'])?.toString(),
      status: PaymentPlanStatus.fromValue(statusVal),
      description: (json['description'] ?? json['Description'])?.toString(),
      installments: instList,
    );
  }
}
