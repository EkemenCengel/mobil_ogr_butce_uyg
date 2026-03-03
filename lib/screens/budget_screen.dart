import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/theme.dart';
import '../models/budget.dart';
import '../services/budget_service.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final _limitController = TextEditingController();
  Budget? _budget;
  bool _isLoading = true;
  bool _isSaving = false;
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _loadBudget();
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  Future<void> _loadBudget() async {
    setState(() => _isLoading = true);
    final budget = await BudgetService.get(_selectedMonth, _selectedYear);
    if (mounted) {
      setState(() {
        _budget = budget;
        if (budget != null) {
          _limitController.text = budget.totalLimit.toStringAsFixed(2);
        } else {
          _limitController.clear();
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _saveBudget() async {
    final limit = double.tryParse(_limitController.text);
    if (limit == null || limit <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Geçerli bir limit girin'), backgroundColor: AppTheme.dangerColor),
      );
      return;
    }

    setState(() => _isSaving = true);
    final result = await BudgetService.createOrUpdate(_selectedMonth, _selectedYear, limit);
    setState(() => _isSaving = false);

    if (result['success'] && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: AppTheme.successColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
      _loadBudget();
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');
    final monthName = DateFormat('MMMM yyyy', 'tr_TR').format(DateTime(_selectedYear, _selectedMonth));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bütçe Ayarları'),
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Ay seçici
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () {
                              setState(() {
                                if (_selectedMonth == 1) {
                                  _selectedMonth = 12;
                                  _selectedYear--;
                                } else {
                                  _selectedMonth--;
                                }
                              });
                              _loadBudget();
                            },
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Text(monthName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                if (_selectedMonth == 12) {
                                  _selectedMonth = 1;
                                  _selectedYear++;
                                } else {
                                  _selectedMonth++;
                                }
                              });
                              _loadBudget();
                            },
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Bütçe limiti ayarlama
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.savings, color: AppTheme.primaryColor, size: 24),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'Aylık Bütçe Limiti',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _limitController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                            decoration: const InputDecoration(
                              labelText: 'Limit Tutarı',
                              prefixText: '₺ ',
                              prefixIcon: Icon(Icons.attach_money),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: _isSaving ? null : _saveBudget,
                              icon: _isSaving
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                  : const Icon(Icons.save),
                              label: Text(_budget != null ? 'Güncelle' : 'Kaydet'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Mevcut bütçe durumu
                  if (_budget != null) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Bütçe Durumu',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 16),
                            _buildInfoRow('Aylık Limit', currencyFormat.format(_budget!.totalLimit), AppTheme.primaryColor),
                            const SizedBox(height: 8),
                            _buildInfoRow('Toplam Harcama', currencyFormat.format(_budget!.totalExpense ?? 0), AppTheme.expenseColor),
                            const SizedBox(height: 8),
                            _buildInfoRow(
                              'Kalan',
                              currencyFormat.format((_budget!.totalLimit) - (_budget!.totalExpense ?? 0)),
                              (_budget!.totalLimit) - (_budget!.totalExpense ?? 0) >= 0
                                  ? AppTheme.successColor
                                  : AppTheme.dangerColor,
                            ),
                            const SizedBox(height: 16),
                            // İlerleme çubuğu
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: ((_budget!.percentage ?? 0) / 100).clamp(0.0, 1.0),
                                minHeight: 16,
                                backgroundColor: Colors.grey.shade200,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  (_budget!.percentage ?? 0) >= 100
                                      ? AppTheme.dangerColor
                                      : (_budget!.percentage ?? 0) >= 80
                                          ? AppTheme.warningColor
                                          : AppTheme.successColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Center(
                              child: Text(
                                '%${(_budget!.percentage ?? 0).toStringAsFixed(1)} kullanıldı',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            if (_budget!.warning != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: (_budget!.percentage ?? 0) >= 100
                                      ? AppTheme.dangerColor.withOpacity(0.1)
                                      : AppTheme.warningColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.warning_amber_rounded,
                                      color: (_budget!.percentage ?? 0) >= 100 ? AppTheme.dangerColor : AppTheme.warningColor,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(_budget!.warning!, style: const TextStyle(fontWeight: FontWeight.w500))),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildInfoRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.textSecondary)),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 16)),
      ],
    );
  }
}
