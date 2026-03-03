import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/theme.dart';
import '../models/transaction.dart' as t;
import '../services/transaction_service.dart';

class TransactionListScreen extends StatefulWidget {
  const TransactionListScreen({super.key});

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  List<t.Transaction> _transactions = [];
  bool _isLoading = true;
  String? _filterType;
  String? _filterCategory;
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() => _isLoading = true);
    final transactions = await TransactionService.list(
      type: _filterType,
      category: _filterCategory,
      month: _selectedMonth,
      year: _selectedYear,
    );
    if (mounted) {
      setState(() {
        _transactions = transactions;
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
        title: const Text('İşlemler'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Ay seçici
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.white,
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
                    _loadTransactions();
                  },
                  icon: const Icon(Icons.chevron_left),
                ),
                Text(
                  monthName,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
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
                    _loadTransactions();
                  },
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),

          // Filtreler
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.white,
            child: Row(
              children: [
                _buildFilterChip('Tümü', _filterType == null, () {
                  setState(() => _filterType = null);
                  _loadTransactions();
                }),
                const SizedBox(width: 8),
                _buildFilterChip('Gelir', _filterType == 'income', () {
                  setState(() => _filterType = 'income');
                  _loadTransactions();
                }),
                const SizedBox(width: 8),
                _buildFilterChip('Gider', _filterType == 'expense', () {
                  setState(() => _filterType = 'expense');
                  _loadTransactions();
                }),
              ],
            ),
          ),
          const Divider(height: 1),

          // İşlem listesi
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _transactions.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.receipt_long, size: 80, color: Colors.grey.shade300),
                            const SizedBox(height: 16),
                            const Text(
                              'Bu ay için işlem bulunamadı',
                              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadTransactions,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _transactions.length,
                          itemBuilder: (ctx, index) {
                            final tr = _transactions[index];
                            return _buildTransactionCard(tr, currencyFormat);
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/add-transaction');
          _loadTransactions();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryColor : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppTheme.textSecondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionCard(t.Transaction tr, NumberFormat currencyFormat) {
    final isIncome = tr.isIncome;
    return Dismissible(
      key: Key('tr_${tr.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppTheme.dangerColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('İşlemi Sil'),
            content: const Text('Bu işlemi silmek istediğinizden emin misiniz?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('İptal')),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Sil', style: TextStyle(color: AppTheme.dangerColor)),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) {
        if (tr.id != null) {
          TransactionService.delete(tr.id!);
          _loadTransactions();
        }
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppTheme.getCategoryColor(tr.category).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              AppTheme.getCategoryIcon(tr.category),
              color: AppTheme.getCategoryColor(tr.category),
              size: 22,
            ),
          ),
          title: Text(
            tr.category,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (tr.description.isNotEmpty)
                Text(tr.description, style: const TextStyle(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(tr.date, style: const TextStyle(fontSize: 11, color: AppTheme.textLight)),
            ],
          ),
          trailing: Text(
            '${isIncome ? '+' : '-'}${currencyFormat.format(tr.amount)}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isIncome ? AppTheme.incomeColor : AppTheme.expenseColor,
            ),
          ),
          onTap: () async {
            await Navigator.pushNamed(context, '/add-transaction', arguments: tr);
            _loadTransactions();
          },
        ),
      ),
    );
  }
}
