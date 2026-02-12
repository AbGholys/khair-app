
import 'package:flutter/material.dart';
import '../models/beneficiary.dart';
import '../services/database_service.dart';

class EditBeneficiaryScreen extends StatefulWidget {
  final Beneficiary beneficiary;

  const EditBeneficiaryScreen({super.key, required this.beneficiary});

  @override
  EditBeneficiaryScreenState createState() => EditBeneficiaryScreenState();
}

class EditBeneficiaryScreenState extends State<EditBeneficiaryScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _locationController;
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.beneficiary.name);
    _locationController = TextEditingController(text: widget.beneficiary.location);
    _notesController = TextEditingController(text: widget.beneficiary.notes);
  }

  void _updateBeneficiary() async {
    if (_formKey.currentState!.validate()) {
      final updatedBeneficiary = Beneficiary(
        id: widget.beneficiary.id,
        name: _nameController.text,
        location: _locationController.text,
        notes: _notesController.text,
        createdAt: widget.beneficiary.createdAt,
      );

      await DatabaseService.instance.updateBeneficiary(updatedBeneficiary);
      if (!mounted) return;
      // Pass the updated beneficiary back to the details screen
      Navigator.of(context).pop(updatedBeneficiary);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تعديل بيانات المستفيد'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'الاسم', border: OutlineInputBorder()),
                validator: (value) => (value == null || value.isEmpty) ? 'الرجاء إدخال الاسم' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(labelText: 'الموقع (اختياري)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)', border: OutlineInputBorder()),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _updateBeneficiary,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                child: const Text('حفظ التعديلات'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
