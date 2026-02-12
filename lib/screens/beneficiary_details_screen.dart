
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/beneficiary.dart';
import '../models/distribution_record.dart';
import '../services/database_service.dart';
import 'add_beneficiary_screen.dart';
import 'edit_beneficiary_screen.dart';

class BeneficiaryDetailsScreen extends StatefulWidget {
  final Beneficiary beneficiary;

  const BeneficiaryDetailsScreen({super.key, required this.beneficiary});

  @override
  State<BeneficiaryDetailsScreen> createState() => _BeneficiaryDetailsScreenState();
}

class _BeneficiaryDetailsScreenState extends State<BeneficiaryDetailsScreen> {
  late Future<List<DistributionRecord>> _distributionHistoryFuture;
  late Beneficiary _currentBeneficiary;

  @override
  void initState() {
    super.initState();
    _currentBeneficiary = widget.beneficiary;
    _loadHistory();
  }

  void _loadHistory() {
    setState(() {
       _distributionHistoryFuture = DatabaseService.instance.getDistributionRecordsForBeneficiary(_currentBeneficiary.id!);
    });
  }

  void _navigateToEdit() async {
    final updatedBeneficiary = await Navigator.of(context).push<Beneficiary>(
      MaterialPageRoute(
        builder: (context) => EditBeneficiaryScreen(beneficiary: _currentBeneficiary),
      ),
    );

    if (updatedBeneficiary != null) {
      setState(() {
        _currentBeneficiary = updatedBeneficiary;
        // Potentially refresh other parts of the app if name change affects lists
      });
    }
  }
  
  void _navigateToAddDistribution() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => AddBeneficiaryScreen(beneficiary: _currentBeneficiary),
      ),
    );

    if (result == true) {
      _loadHistory(); // Refresh the history list
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentBeneficiary.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_note),
            tooltip: 'تعديل بيانات المستفيد',
            onPressed: _navigateToEdit,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildBeneficiaryCard(),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'سجل الصرف',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Expanded(child: _buildDistributionHistory()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddDistribution,
        tooltip: 'إضافة صرف جديد لهذا المستفيد',
        child: const Icon(Icons.add_shopping_cart),
      ),
    );
  }

  Widget _buildBeneficiaryCard() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('الاسم: ${_currentBeneficiary.name}', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text('الموقع: ${_currentBeneficiary.location ?? 'غير محدد'}'),
              const SizedBox(height: 8),
              Text('ملاحظات: ${_currentBeneficiary.notes ?? 'لا يوجد'}'),
               const SizedBox(height: 8),
              Text('تاريخ التسجيل: ${DateFormat('yyyy-MM-dd').format(_currentBeneficiary.createdAt)}'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDistributionHistory() {
    return FutureBuilder<List<DistributionRecord>>(
      future: _distributionHistoryFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('خطأ في تحميل السجل: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('لا يوجد سجل صرف لهذا المستفيد.'));
        }

        final records = snapshot.data!;

        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          itemCount: records.length,
          itemBuilder: (context, index) {
            final record = records[index];
            return ListTile(
              leading: CircleAvatar(
                child: Text((index + 1).toString()),
              ),
              title: Text('الكمية المصروفة: ${record.quantity}'),
              subtitle: Text('تاريخ الصرف: ${DateFormat('yyyy-MM-dd').format(record.distributedAt)}'),
              trailing: IconButton(
                icon: Icon(Icons.delete_outline, color: Colors.red.shade300),
                onPressed: () => _deleteDistributionRecord(record.id!),
              )
            );
          },
          separatorBuilder: (context, index) => const Divider(),
        );
      },
    );
  }

    void _deleteDistributionRecord(int recordId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من رغبتك في حذف سجل الصرف هذا؟'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('حذف')),
        ],
      ),
    );

    if (confirmed ?? false) {
      await DatabaseService.instance.deleteDistribution(recordId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف سجل الصرف.')),
        );
      }
      _loadHistory(); // Refresh the list
    }
  }
}
