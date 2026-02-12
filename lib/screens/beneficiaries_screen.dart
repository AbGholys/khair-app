
import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/beneficiary.dart';
import 'add_beneficiary_screen.dart';
import 'beneficiary_details_screen.dart';

class BeneficiariesScreen extends StatefulWidget {
  const BeneficiariesScreen({super.key});

  @override
  BeneficiariesScreenState createState() => BeneficiariesScreenState();
}

class BeneficiariesScreenState extends State<BeneficiariesScreen> {
  late Future<List<Beneficiary>> _beneficiariesFuture;

  @override
  void initState() {
    super.initState();
    _refreshBeneficiaries();
  }

  void _refreshBeneficiaries() {
    setState(() {
      _beneficiariesFuture = DatabaseService.instance.getBeneficiaries();
    });
  }

  void _navigateToAddBeneficiary() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const AddBeneficiaryScreen()),
    );
    // Refresh the list only if a change was made on the previous screen
    if (result == true) {
      _refreshBeneficiaries();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المستفيدون'),
      ),
      body: FutureBuilder<List<Beneficiary>>(
        future: _beneficiariesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('خطأ: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('لم يتم العثور على مستفيدين. أضف واحداً!'));
          }

          final beneficiaries = snapshot.data!;

          return ListView.builder(
            itemCount: beneficiaries.length,
            itemBuilder: (context, index) {
              final beneficiary = beneficiaries[index];
              return ListTile(
                title: Text(beneficiary.name),
                subtitle: Text(beneficiary.location ?? 'لا يوجد موقع'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  tooltip: 'حذف',
                  onPressed: () => _deleteBeneficiary(beneficiary.id!),
                ),
                onTap: () {
                   Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => BeneficiaryDetailsScreen(beneficiary: beneficiary),
                    ),
                  ).then((_) => _refreshBeneficiaries());
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddBeneficiary,
        tooltip: 'إضافة وتوزيع',
        child: const Icon(Icons.add),
      ),
    );
  }

  void _deleteBeneficiary(int id) async {
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من رغبتك في حذف هذا المستفيد؟ سيتم حذف جميع سجلات الصرف المرتبطة به أيضاً.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('حذف')),
        ],
      ),
    );

    if (confirmed ?? false) {
      await DatabaseService.instance.deleteBeneficiary(id);
      if (!mounted) return;
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حذف المستفيد بنجاح')),
      );
      _refreshBeneficiaries();
    }
  }
}
