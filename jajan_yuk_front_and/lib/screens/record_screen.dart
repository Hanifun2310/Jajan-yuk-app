import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../services/transaction_service.dart';
import '../services/saving_service.dart'; // Import Saving Service

class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key});

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> {
  final TransactionService _transactionService = TransactionService();
  final SavingService _savingService = SavingService(); // Inisialisasi

  bool _isLoading = true;

  double _weeklyTotal = 0;
  double _monthlyTotal = 0;
  double _allTimeTotal = 0;

  double _totalSavingsTarget = 0; // Total target tabungan user
  double _totalSavingsCollected = 0; // Total uang yang sudah ditabung

  @override
  void initState() {
    super.initState();
    _calculateRecords();
  }

  Future<void> _calculateRecords() async {
    try {
      // 1. Ambil Data Transaksi (Pengeluaran)
      final transactions = await _transactionService.getTransactions();

      // 2. Ambil Data Tabungan (Target)
      final savings = await _savingService.getSavings();

      // Hitung Total Target & Terkumpul
      double targetSum = 0;
      double collectedSum = 0;
      for (var s in savings) {
        targetSum += s.targetAmount;
        collectedSum += s.currentAmount;
      }

      // Hitung Pengeluaran
      double weekSum = 0;
      double monthSum = 0;
      double allSum = 0;

      final now = DateTime.now();
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
      final startOfDayWeek = DateTime(
        startOfWeek.year,
        startOfWeek.month,
        startOfWeek.day,
      );

      for (var item in transactions) {
        allSum += item.amount;
        DateTime? date = DateTime.tryParse(item.transactionDate);

        if (date != null) {
          if (date.year == now.year && date.month == now.month) {
            monthSum += item.amount;
          }
          final dateOnly = DateTime(date.year, date.month, date.day);
          if (dateOnly.isAfter(
                startOfDayWeek.subtract(const Duration(days: 1)),
              ) &&
              dateOnly.isBefore(now.add(const Duration(days: 1)))) {
            weekSum += item.amount;
          }
        }
      }

      setState(() {
        _weeklyTotal = weekSum;
        _monthlyTotal = monthSum;
        _allTimeTotal = allSum;
        _totalSavingsTarget = targetSum;
        _totalSavingsCollected = collectedSum;
        _isLoading = false;
      });
    } catch (e) {
      print('Error hitung rekor: $e');
      setState(() => _isLoading = false);
    }
  }

  String formatRupiah(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Rekor Pengeluaran'),
        backgroundColor: Colors.indigo, // Warna beda biar fresh
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Header Lengkung
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                    decoration: const BoxDecoration(
                      color: Colors.indigo,
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(30),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Semua Waktu',
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          formatRupiah(_allTimeTotal),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Grid Menu Rekor
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        _buildRecordCard(
                          title: 'Minggu Ini',
                          amount: _weeklyTotal,
                          icon: Icons.calendar_view_week,
                          color: Colors.orange,
                          description: 'Senin - Hari Ini',
                        ),
                        const SizedBox(height: 16),
                        _buildRecordCard(
                          title: 'Bulan Ini',
                          amount: _monthlyTotal,
                          icon: Icons.calendar_month,
                          color: Colors.purple,
                          description: DateFormat(
                            'MMMM yyyy',
                          ).format(DateTime.now()),
                        ),
                        const SizedBox(height: 16),
                        _buildAdviceCard(_weeklyTotal),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildRecordCard({
    required String title,
    required double amount,
    required IconData icon,
    required Color color,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  formatRupiah(amount),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                Text(
                  description,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdviceCard(double weeklyExpense) {
    String advice = "Keuanganmu Sehat! 👍\nSaldo tabunganmu masih aman.";
    Color color = Colors.green;
    IconData icon = Icons.check_circle;

    // Jika belum punya saldo tabungan sama sekali
    if (_totalSavingsCollected == 0) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.blue.withOpacity(0.3)),
        ),
        child: const Column(
          children: [
            Icon(Icons.account_balance_wallet, color: Colors.blue, size: 30),
            SizedBox(height: 10),
            Text(
              "Tabungan kamu masih kosong.\nAyo mulai menabung untuk masa depan!",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    // LOGIKA CERDAS BARU: Bandingkan Pengeluaran vs TOTAL SALDO TABUNGAN
    // Jika Pengeluaran Minggu Ini > Total Uang di Tabungan -> BAHAYA (Besar Pasak drpd Tiang)

    double ratio = 0;
    if (_totalSavingsCollected > 0) {
      ratio = weeklyExpense / _totalSavingsCollected;
    }

    if (weeklyExpense > _totalSavingsCollected) {
      advice =
          "⚠️ BAHAYA!\nPengeluaranmu minggu ini LEBIH BESAR dari seluruh tabunganmu!\nKamu sedang defisit.";
      color = Colors.red;
      icon = Icons.warning_amber_rounded;
    } else if (ratio > 0.5) {
      advice =
          "Waspada!\nKamu sudah menghabiskan setara 50% dari total tabunganmu hanya dalam minggu ini.";
      color = Colors.orange;
      icon = Icons.priority_high;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 40),
          const SizedBox(height: 10),
          Text(
            advice,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            "(Total Tabungan: ${formatRupiah(_totalSavingsCollected)})",
            style: TextStyle(fontSize: 12, color: color.withOpacity(0.8)),
          ),
        ],
      ),
    );
  }
}
