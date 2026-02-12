
import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/beneficiary.dart';
import '../models/distribution_record.dart';

class AddBeneficiaryScreen extends StatefulWidget {
  final Beneficiary? beneficiary;

  const AddBeneficiaryScreen({super.key, this.beneficiary});

  @override
  AddBeneficiaryScreenState createState() => AddBeneficiaryScreenState();
}

class AddBeneficiaryScreenState extends State<AddBeneficiaryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();
  final _quantityController = TextEditingController(text: '1'); // Default to 1

  @override
  void initState() {
    super.initState();
    if (widget.beneficiary != null) {
      _nameController.text = widget.beneficiary!.name;
      _locationController.text = widget.beneficiary!.location ?? '';
      _notesController.text = widget.beneficiary!.notes ?? '';
    }
  }

  Future<void> _saveBeneficiaryAndDistribute() async {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text;
      final quantity = int.parse(_quantityController.text);

      // 1. Check if beneficiary already exists
      final existingBeneficiary = await DatabaseService.instance.getBeneficiaryByName(name);

      if (existingBeneficiary != null) {
        // If beneficiary exists, show a confirmation dialog
        if(mounted) {
          _showDistributionConfirmation(existingBeneficiary, quantity);
        }
      } else {
        // 2. If beneficiary is new, create them
        final newBeneficiary = Beneficiary(
          name: name,
          location: _locationController.text,
          notes: _notesController.text,
          createdAt: DateTime.now(),
        );
        final beneficiaryId = await DatabaseService.instance.createBeneficiary(newBeneficiary);

        // 3. Create the distribution record for the new beneficiary
        await _createDistributionRecord(beneficiaryId, quantity);
      }
    }
  }

  Future<void> _showDistributionConfirmation(Beneficiary beneficiary, int quantity) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('مستفيد موجود'),
        content: Text('"${beneficiary.name}" موجود بالفعل. هل تريد إضافة عملية صرف جديدة له بالكمية المحددة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop(); // Close the dialog
              await _createDistributionRecord(beneficiary.id!, quantity); // Add new distribution
            },
            child: const Text('تأكيد الصرف'),
          ),
        ],
      ),
    );
  }

  Future<void> _createDistributionRecord(int beneficiaryId, int quantity) async {
    final distribution = DistributionRecord(
      beneficiaryId: beneficiaryId,
      quantity: quantity,
      distributedAt: DateTime.now(),
      createdAt: DateTime.now(),
      notes: _notesController.text,
    );
    await DatabaseService.instance.createDistribution(distribution);

    if (mounted) {
      Navigator.of(context).pop(true); // Go back and signal a refresh

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تمت العملية بنجاح!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة وتوزيع'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'بيانات المستفيد',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  readOnly: widget.beneficiary != null,
                  decoration: const InputDecoration(
                    labelText: 'الاسم الكامل',
                    border: OutlineInputBorder(),
                    hintText: 'أدخل اسم المستفيد للبحث أو للإضافة'
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'الرجاء إدخال الاسم';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'المنطقة/العنوان',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'ملاحظات (اختياري)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const Divider(height: 40, thickness: 1),
                Text(
                  'بيانات الصرف',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _quantityController,
                  decoration: const InputDecoration(
                    labelText: 'الكمية المصروفة (أكياس)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty || int.tryParse(value) == null || int.parse(value) <= 0) {
                      return 'الرجاء إدخال كمية صحيحة';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _saveBeneficiaryAndDistribute,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('حفظ العملية'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
