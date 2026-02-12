
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/beneficiary.dart';
import '../services/database_service.dart';
import '../services/export_service.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  Beneficiary? _selectedBeneficiary;
  List<Beneficiary> _allBeneficiaries = [];
  late Future<List<Map<String, dynamic>>> _reportDataFuture;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _loadInitialData() {
    _reportDataFuture = _fetchReportData();
    DatabaseService.instance.getBeneficiaries().then((beneficiaries) {
      if (mounted) {
        setState(() {
          _allBeneficiaries = beneficiaries;
        });
      }
    });
  }

  Future<List<Map<String, dynamic>>> _fetchReportData() {
    return DatabaseService.instance.getDetailedDistributionRecords(
      startDate: _startDate,
      endDate: _endDate,
      beneficiaryId: _selectedBeneficiary?.id,
    );
  }

  void _applyFilters() {
    setState(() {
      _reportDataFuture = _fetchReportData();
    });
  }

  void _clearFilters() {
    setState(() {
      _startDate = null;
      _endDate = null;
      _selectedBeneficiary = null;
      _reportDataFuture = _fetchReportData();
    });
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020), 
      lastDate: DateTime.now(),
      locale: const Locale('ar', 'SA'), // For Arabic calendar
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
        } else {
          // To include the whole day in the range
          _endDate = DateTime(picked.year, picked.month, picked.day, 23, 59, 59);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('التقارير'),
      ),
      body: Column(
        children: [
          _buildFilters(),
          const Divider(height: 1),
          Expanded(child: _buildReportView()),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ExpansionTile(
        title: const Text('فلاتر البحث'),
        initiallyExpanded: true,
        children: [
          // Date Filters
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _selectDate(context, true),
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'من تاريخ', border: OutlineInputBorder()),
                    child: Text(_startDate != null ? DateFormat('yyyy-MM-dd').format(_startDate!) : 'غير محدد'),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  onTap: () => _selectDate(context, false),
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'إلى تاريخ', border: OutlineInputBorder()),
                    child: Text(_endDate != null ? DateFormat('yyyy-MM-dd').format(_endDate!) : 'غير محدد'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Beneficiary Filter
          DropdownButtonFormField<Beneficiary>(
            value: _selectedBeneficiary,
            hint: const Text('جميع المستفيدين'),
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'المستفيد', border: OutlineInputBorder()),
            items: _allBeneficiaries.map((Beneficiary beneficiary) {
              return DropdownMenuItem<Beneficiary>(
                value: beneficiary,
                child: Text(beneficiary.name, overflow: TextOverflow.ellipsis),
              );
            }).toList(),
            onChanged: (Beneficiary? newValue) {
              setState(() {
                _selectedBeneficiary = newValue;
              });
            },
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              ElevatedButton.icon(icon: const Icon(Icons.filter_alt), onPressed: _applyFilters, label: const Text('تطبيق الفلتر')),
              OutlinedButton(onPressed: _clearFilters, child: const Text('مسح الكل')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReportView() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _reportDataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('خطأ: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('لا توجد بيانات تطابق الفلاتر المحددة.'));
        }

        final records = snapshot.data!;
        final totalQuantity = records.fold<int>(0, (sum, record) => sum + (record['quantity'] as int));

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                       Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('إجمالي السجلات', style: Theme.of(context).textTheme.titleMedium),
                          Text(records.length.toString(), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('إجمالي الكمية المصروفة', style: Theme.of(context).textTheme.titleMedium),
                          Text(totalQuantity.toString(), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Export Buttons
            Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton.icon(
                    icon: const Icon(Icons.table_chart_outlined),
                    label: const Text('تصدير Excel'),
                    onPressed: () => _export(ExportType.excel, records),
                  ),
                  const SizedBox(width: 16),
                  TextButton.icon(
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: const Text('تصدير PDF'),
                    onPressed: () => _export(ExportType.pdf, records),
                  ),
                ], 
            ),
            const Divider(indent: 20, endIndent: 20),
            // Data Table
            Expanded(
              child: SingleChildScrollView(
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('المستفيد')),
                    DataColumn(label: Text('الكمية')),
                    DataColumn(label: Text('التاريخ')),
                  ],
                  rows: records.map((record) {
                    return DataRow(
                      cells: [
                        DataCell(Text(record['beneficiaryName'].toString())),
                        DataCell(Text(record['quantity'].toString())),
                        DataCell(Text(DateFormat('yyyy-MM-dd').format(DateTime.parse(record['distributedAt'])))),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
  
  void _export(ExportType type, List<Map<String, dynamic>> data) async {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);

      messenger.showSnackBar(
        SnackBar(content: Text('جاري إنشاء تقرير ${type == ExportType.excel ? 'Excel' : 'PDF'}...')),
      );

      try {
        if (type == ExportType.excel) {
          await ExportService.createExcelReport(data);
        } else {
          await ExportService.createPdfReport(data);
        }
        messenger.showSnackBar(
          const SnackBar(
            content: Text('تم إنشاء التقرير بنجاح وجاهز للمشاركة.'),
            duration: Duration(seconds: 5),
          ),
        );
      } catch (e) {
        messenger.showSnackBar(
          SnackBar(content: Text('حدث خطأ أثناء إنشاء التقرير: $e')),
        );
      }
  }
}
