import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Import intl untuk format Rupiah
import '../models/transaction_model.dart';
import '../services/transaction_service.dart';
import 'add_transaction_screen.dart';
import 'edit_transaction_screen.dart';
import 'profile_screen.dart';
import 'record_screen.dart';
import 'saving_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TransactionService _service = TransactionService();
  List<TransactionModel> _transactions = [];
  bool _isLoading = true;
  double _totalAmount = 0.0;

  @override
  void initState() {
    super.initState();
    _fetchData(); // Panggil data saat aplikasi dibuka
  }

  // Fungsi untuk mengambil data dari Service
  Future<void> _fetchData() async {
    try {
      final data = await _service.getTransactions();
      setState(() {
        _transactions = data;
        _isLoading = false;
        _calculateTotal();
      });
    } catch (e) {
      print(e);
      setState(() => _isLoading = false);
    }
  }

  // Fungsi Pembantu: Format Angka jadi Rupiah
  String formatRupiah(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  // Hitung Total Pengeluaran
  void _calculateTotal() {
    double temp = 0.0;
    for (var item in _transactions) {
      temp += item.amount;
    }
    _totalAmount = temp;
  }

  // Fungsi Konfirmasi Hapus
  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Transaksi?'),
        content: const Text('Yakin ingin menghapus jajan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // Tutup dialog
              setState(() => _isLoading = true); // Tampilkan loading

              bool success = await _service.deleteTransaction(id);

              if (success) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Berhasil dihapus!')),
                  );
                }
                _fetchData(); // Refresh list
              } else {
                setState(() => _isLoading = false);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Gagal menghapus data')),
                  );
                }
              }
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
      backgroundColor:
          Colors.grey[100], // Background body agak abu biar card menonjol
      appBar: AppBar(
        elevation: 0, // Hilangkan bayangan default
        backgroundColor:
            Colors.transparent, // Transparan karena kita pakai flexibleSpace
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.orange, Colors.deepOrange],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(20), // Melengkung di bawah
            ),
          ),
        ),
        title: const Row(
          children: [
            Icon(Icons.fastfood, color: Colors.white), // Ikon Logo
            SizedBox(width: 10),
            Text(
              'Jajan Yuk',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 22,
                letterSpacing: 1, // Sedikit renggang biar elegan
              ),
            ),
          ],
        ),
        centerTitle: false, // Judul di kiri
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart, color: Colors.white),
            tooltip: 'Rekor Pengeluaran',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RecordScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.savings, color: Colors.white),
            tooltip: 'Tabungan',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SavingScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.person, color: Colors.white),
            tooltip: 'Profil Saya',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            ) // Loading muter-muter
          : Column(
              children: [
                // TOTAL PENGELUARAN CARD (ANIMATED)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.orange, Colors.deepOrange],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.withOpacity(0.5),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Pengeluaran',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                      const SizedBox(height: 10),
                      // ANIMASI ANGKA BERJALAN (Rolling Number)
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: _totalAmount),
                        duration: const Duration(seconds: 2),
                        curve: Curves.easeOutExpo, // Efek melambat di akhir
                        builder: (context, value, child) {
                          return Text(
                            formatRupiah(value),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Tetap hemat ya! 💪',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),

                // List Transaksi
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _fetchData,
                    color: Colors.orange,
                    child: _transactions.isEmpty
                        ? ListView(
                            children: const [
                              SizedBox(height: 100),
                              Center(child: Text('Belum ada jajan hari ini')),
                            ],
                          )
                        : ListView.builder(
                            itemCount: _transactions.length,
                            itemBuilder: (context, index) {
                              final item = _transactions[index];

                              // ANIMASI LIST MUNCUL BERGANTIAN (Staggered Animation)
                              // ANIMASI LIST MUNCUL BERGANTIAN (Staggered Animation)
                              int delay = 300 + (index * 100);
                              if (delay > 1500)
                                delay = 1500; // Maksimal delay 1.5 detik

                              return TweenAnimationBuilder<double>(
                                tween: Tween<double>(begin: 0, end: 1),
                                duration: Duration(milliseconds: delay),
                                curve: Curves.easeOutBack, // Efek membal
                                builder: (context, value, child) {
                                  return Transform.translate(
                                    offset: Offset(0, 50 * (1 - value)),
                                    child: Opacity(
                                      // FIX: Pastikan opacity tidak lebih dari 1.0
                                      opacity: value > 1.0
                                          ? 1.0
                                          : (value < 0.0 ? 0.0 : value),
                                      child: child,
                                    ),
                                  );
                                },
                                child: Card(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 5,
                                  ),
                                  child: ListTile(
                                    leading: const CircleAvatar(
                                      backgroundColor: Colors.orange,
                                      child: Icon(
                                        Icons.fastfood,
                                        color: Colors.white,
                                      ),
                                    ),
                                    title: Text(
                                      item.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Text(item.transactionDate),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          formatRupiah(item.amount),
                                          style: const TextStyle(
                                            color: Colors.green,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            color: Colors.blue,
                                          ),
                                          onPressed: () async {
                                            final result = await Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    EditTransactionScreen(
                                                      transaction: item,
                                                    ),
                                              ),
                                            );
                                            if (result == true) _fetchData();
                                          },
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            color: Colors.red,
                                          ),
                                          onPressed: () =>
                                              _confirmDelete(item.id),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Navigasi ke halaman tambah, dan tunggu hasilnya
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddTransactionScreen(),
            ),
          );

          // Jika result == true (berhasil tambah), refresh data
          if (result == true) {
            _fetchData();
          }
        },
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
