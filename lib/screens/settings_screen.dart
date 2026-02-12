
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/database_service.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback onReset; // Accept the callback

  const SettingsScreen({super.key, required this.onReset});

  @override
  SettingsScreenState createState() => SettingsScreenState();
}

class SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _totalCartonsController = TextEditingController();
  final _bagsPerCartonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      _totalCartonsController.text = (prefs.getInt('totalCartons') ?? 0).toString();
      _bagsPerCartonController.text = (prefs.getInt('bagsPerCarton') ?? 8).toString();
    }
  }

  void _saveSettings() async {
    if (_formKey.currentState!.validate()) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('totalCartons', int.parse(_totalCartonsController.text));
      await prefs.setInt('bagsPerCarton', int.parse(_bagsPerCartonController.text));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حفظ الإعدادات بنجاح!')),
        );
      }
    }
  }

  void _resetApplication() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد إعادة التعيين'),
        content: const Text(
            'هل أنت متأكد من رغبتك في إعادة تعيين كل شيء؟ سيؤدي هذا إلى حذف جميع بيانات المستفيدين والصرف ولا يمكن التراجع عنه.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('إلغاء')),
          TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('إعادة التعيين', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirmed ?? false) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      await DatabaseService.instance.deleteAllData();

      if (mounted) {
        widget.onReset();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('إعدادات المخزون', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextFormField(
                controller: _totalCartonsController,
                decoration: const InputDecoration(labelText: 'إجمالي عدد الكراتين', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                validator: (value) => (int.tryParse(value ?? '') == null) ? 'رقم غير صالح' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _bagsPerCartonController,
                decoration: const InputDecoration(labelText: 'عدد الأكياس في الكرتون الواحد', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                validator: (value) => (int.tryParse(value ?? '') == null) ? 'رقم غير صالح' : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(onPressed: _saveSettings, child: const Text('حفظ الإعدادات')),
              const Divider(height: 40),
              Text('منطقة الخطر', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.red.shade700)),
              const SizedBox(height: 8),
              const Text('إعادة تعيين التطبيق ستحذف كافة البيانات المسجلة.', style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.warning_amber_rounded),
                label: const Text('إعادة تعيين بيانات التطبيق'),
                onPressed: _resetApplication,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
