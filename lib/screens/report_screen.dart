import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/theme.dart';
import '../services/report_service.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  Map<String, dynamic>? _summary;
  bool _isLoading = true;
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    setState(() => _isLoading = true);
    final summary = await ReportService.getMonthlySummary(_selectedMonth, _selectedYear);
    if (mounted) {
      setState(() {
        _summary = summary;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');
    final monthName = DateFormat('MMMM yyyy', 'tr_TR').format(DateTime(_selectedYear, _selectedMonth));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aylık Rapor'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Ay seçici
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () {
                    setState(() {
                      if (_selectedMonth == 1) { _selectedMonth = 12; _selectedYear--; }
                      else { _selectedMonth--; }
                    });
                    _loadReport();
                  },
                  icon: const Icon(Icons.chevron_left),
                ),
                Text(monthName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                IconButton(
                  onPressed: () {
                    setState(() {
                      if (_selectedMonth == 12) { _selectedMonth = 1; _selectedYear++; }
                      else { _selectedMonth++; }
                    });
                    _loadReport();
                  },
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _summary == null
                    ? const Center(child: Text('Rapor yüklenemedi'))
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Özet kartları
                            Row(
                              children: [
                                Expanded(child: _buildSummaryCard('Toplam Gelir', _summary!['totalIncome'] ?? 0.0, AppTheme.incomeColor, Icons.trending_up, currencyFormat)),
                                const SizedBox(width: 12),
                                Expanded(child: _buildSummaryCard('Toplam Gider', _summary!['totalExpense'] ?? 0.0, AppTheme.expenseColor, Icons.trending_down, currencyFormat)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Net durum
                            _buildNetCard(currencyFormat),
                            const SizedBox(height: 20),

                            // İşlem sayısı
                            Card(
                              child: ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.receipt, color: AppTheme.primaryColor),
                                ),
                                title: const Text('Toplam İşlem'),
                                trailing: Text(
                                  '${_summary!['transactionCount'] ?? 0}',
                                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Gider kategori dağılımı
                            const Text(
                              'Gider Dağılımı',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            _buildCategoryBars(
                              _summary!['expenseCategoryTotals'] as List? ?? [],
                              currencyFormat,
                            ),
                            const SizedBox(height: 20),

                            // Gelir kategori dağılımı
                            const Text(
                              'Gelir Dağılımı',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            _buildCategoryBars(
                              _summary!['incomeCategoryTotals'] as List? ?? [],
                              currencyFormat,
                            ),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, double amount, Color color, IconData icon, NumberFormat fmt) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 6),
                Text(title, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              fmt.format(amount),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNetCard(NumberFormat fmt) {
    final net = (_summary!['totalIncome'] ?? 0.0) - (_summary!['totalExpense'] ?? 0.0);
    final isPositive = net >= 0;

    return Card(
      color: isPositive ? AppTheme.incomeColor.withOpacity(0.1) : AppTheme.expenseColor.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Net Durum', style: TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
                const SizedBox(height: 4),
                Text(
                  fmt.format(net),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isPositive ? AppTheme.incomeColor : AppTheme.expenseColor,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (isPositive ? AppTheme.incomeColor : AppTheme.expenseColor).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isPositive ? Icons.thumb_up : Icons.thumb_down,
                color: isPositive ? AppTheme.incomeColor : AppTheme.expenseColor,
                size: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBars(List categories, NumberFormat fmt) {
    if (categories.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Text('Veri yok', style: TextStyle(color: Colors.grey.shade400)),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: List.generate(categories.length, (index) {
            final cat = categories[index] as Map<String, dynamic>;
            final category = cat['category'] as String? ?? '';
            final total = (cat['total'] as num?)?.toDouble() ?? 0.0;
            final percentage = (cat['percentage'] as num?)?.toDouble() ?? 0.0;
            final color = AppTheme.getCategoryColor(category);

            return Padding(
              padding: EdgeInsets.only(bottom: index < categories.length - 1 ? 16 : 0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(AppTheme.getCategoryIcon(category), color: color, size: 18),
                          const SizedBox(width: 8),
                          Text(category, style: const TextStyle(fontWeight: FontWeight.w500)),
                        ],
                      ),
                      Text(
                        '${fmt.format(total)} (%${percentage.toStringAsFixed(1)})',
                        style: TextStyle(fontWeight: FontWeight.w600, color: color, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (percentage / 100).clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}
