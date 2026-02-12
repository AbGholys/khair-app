
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/database_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  int _totalCartons = 0;
  int _bagsPerCarton = 8;
  int _distributedBags = 0;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final prefs = await SharedPreferences.getInstance();
    final records = await DatabaseService.instance.getDistributionRecords();
    if (!mounted) return;

    // Use the correct column name 'quantity' as defined in the updated schema
    final totalDistributed = records.fold<int>(0, (sum, item) => sum + item.quantity);

    setState(() {
      _totalCartons = prefs.getInt('totalCartons') ?? 0;
      _bagsPerCarton = prefs.getInt('bagsPerCarton') ?? 8;
      _distributedBags = totalDistributed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalBags = _totalCartons * _bagsPerCarton;
    final remainingBags = totalBags - _distributedBags;
    final distributedCartons = totalBags > 0 ? _distributedBags / _bagsPerCarton : 0.0;
    final remainingCartons = totalBags > 0 ? remainingBags / _bagsPerCarton : 0.0;
    final distributionPercentage = totalBags > 0 ? (_distributedBags / totalBags) * 100 : 0.0;

    return Scaffold(
      appBar: AppBar(title: const Text('لوحة المعلومات')),
      body: RefreshIndicator(
        onRefresh: _loadDashboardData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildSummaryCard(distributionPercentage),
              const SizedBox(height: 20),
              _buildDetailedStats(totalBags, remainingBags, distributedCartons, remainingCartons),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(double percentage) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text('مؤشر الصرف', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 20),
            SizedBox(
              width: 150,
              height: 150,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: percentage / 100),
                duration: const Duration(seconds: 1),
                builder: (context, value, child) => CircularProgressIndicator(
                  value: value,
                  strokeWidth: 12,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
                  strokeCap: StrokeCap.round,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('تم صرف ${percentage.toStringAsFixed(1)}%', style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailedStats(int totalBags, int remainingBags, double distributedCartons, double remainingCartons) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard('إجمالي الأكياس', totalBags.toString(), Icons.all_inclusive),
        _buildStatCard('الأكياس المتبقية', remainingBags.toString(), Icons.inventory_2_outlined),
        _buildStatCard('كراتين تم صرفها', distributedCartons.toStringAsFixed(2), Icons.unarchive_outlined),
        _buildStatCard('كراتين متبقية', remainingCartons.toStringAsFixed(2), Icons.archive_outlined),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 30, color: Theme.of(context).primaryColor),
            const SizedBox(height: 8),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
