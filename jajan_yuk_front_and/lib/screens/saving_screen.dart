import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/saving_service.dart';
import '../models/saving_model.dart';
import '../services/transaction_service.dart';

class SavingScreen extends StatefulWidget {
  const SavingScreen({super.key});

  @override
  State<SavingScreen> createState() => _SavingScreenState();
}

class _SavingScreenState extends State<SavingScreen> {
  final SavingService _service = SavingService();
  List<SavingModel> _savings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchSavings(); // Ambil data saat halaman dibuka
  }

  Future<void> _fetchSavings() async {
    try {
      final data = await _service.getSavings();
      setState(() {
        _savings = data;
        _isLoading = false;
      });
    } catch (e) {
      print('Error load savings: $e');
      setState(() => _isLoading = false);
    }
  }

  // Format Rp
  String formatRupiah(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  // DIALOG TRANSAKSI (NABUNG / TARIK)
  void _showTransactionDialog(SavingModel saving, bool isDeposit) {
    final amountController = TextEditingController();
    String title = isDeposit
        ? 'Nabung ke "${saving.name}"'
        : 'Tarik dari "${saving.name}"';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Saldo saat ini: ${formatRupiah(saving.currentAmount)}'),
            const SizedBox(height: 10),
            TextField(
              controller: amountController,
              decoration: const InputDecoration(
                labelText: 'Jumlah Uang (Rp)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final double? amount = double.tryParse(amountController.text);
              if (amount == null || amount <= 0) return;

              // Cek saldo cukup kalau mau narik
              if (!isDeposit && amount > saving.currentAmount) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Saldo tidak cukup!')),
                );
                return;
              }

              Navigator.pop(context);
              setState(() => _isLoading = true);

              // Hitung Saldo Baru
              double newBalance = isDeposit
                  ? saving.currentAmount + amount
                  : saving.currentAmount - amount;

              await _service.updateSavingAmount(saving.id, newBalance);
              _fetchSavings();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isDeposit ? Colors.teal : Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(isDeposit ? 'Nabung' : 'Tarik'),
          ),
        ],
      ),
    );
  }

  // DIALOG BUAT TABUNGAN BARU (Tanpa Target)
  void _showCreateDialog() {
    final nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Buat Dompet Tabungan'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Nama Tabungan (misal: Bank Jago)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text;
              if (name.isEmpty) return;

              Navigator.pop(context);
              setState(() => _isLoading = true);

              // Target default 0 karena tidak dipakai lagi
              await _service.createSaving(name, 0);
              _fetchSavings();
            },
            child: const Text('Buat'),
          ),
        ],
      ),
    );
  }

  // Fungsi Hapus
  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Tabungan?'),
        content: const Text('Saldo akan hilang permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              setState(() => _isLoading = true);
              await _service.deleteSaving(id);
              _fetchSavings();
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Dompet Tabungan 💰'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _savings.isEmpty
          ? const Center(child: Text('Belum ada dompet tabungan.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _savings.length,
              itemBuilder: (context, index) {
                final item = _savings[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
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
                  child: Column(
                    children: [
                      // Header Gradient
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                          gradient: LinearGradient(
                            colors: [
                              Colors.teal.shade400,
                              Colors.teal.shade700,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.account_balance_wallet,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  item.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.white70,
                              ),
                              onPressed: () => _confirmDelete(item.id),
                            ),
                          ],
                        ),
                      ),

                      // Body Putih (Saldo)
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            const Text(
                              'Saldo Saat Ini',
                              style: TextStyle(color: Colors.grey),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              formatRupiah(item.currentAmount),
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.teal,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                // Tombol Nabung
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () =>
                                        _showTransactionDialog(item, true),
                                    icon: const Icon(
                                      Icons.add,
                                      color: Colors.teal,
                                    ),
                                    label: const Text('Isi Saldo'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.teal,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      side: const BorderSide(
                                        color: Colors.teal,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                // Tombol Tarik
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () =>
                                        _showTransactionDialog(item, false),
                                    icon: const Icon(
                                      Icons.remove,
                                      color: Colors.red,
                                    ),
                                    label: const Text('Tarik Tunai'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.red,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      side: const BorderSide(color: Colors.red),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateDialog,
        backgroundColor: Colors.teal,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
