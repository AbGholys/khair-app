
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/beneficiary.dart';
import '../models/distribution_record.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('aid_distribution.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 2, onCreate: _createDB, onUpgrade: _onUpgradeDB);
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const textTypeNull = 'TEXT NULL';
    const integerType = 'INTEGER NOT NULL';
    const dateTimeType = 'TEXT NOT NULL';

    await db.execute('''
CREATE TABLE beneficiaries ( 
  id $idType, 
  name $textType,
  location $textTypeNull,
  notes $textTypeNull,
  createdAt $dateTimeType
  )
''');

    await db.execute('''
CREATE TABLE distribution_records (
  id $idType,
  beneficiaryId $integerType,
  quantity $integerType,
  notes $textTypeNull,
  distributedAt $dateTimeType,
  createdAt $dateTimeType,
  FOREIGN KEY (beneficiaryId) REFERENCES beneficiaries (id) ON DELETE CASCADE
  )
''');
  }

  Future _onUpgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
        // Perform migration from version 1 to 2
        await db.execute('''
          CREATE TABLE new_distribution_records (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            beneficiaryId INTEGER NOT NULL,
            quantity INTEGER NOT NULL,
            notes TEXT NULL,
            distributedAt TEXT NOT NULL,
            createdAt TEXT NOT NULL,
            FOREIGN KEY (beneficiaryId) REFERENCES beneficiaries (id) ON DELETE CASCADE
          )
        ''');
        // You might want to copy data from the old table to the new one here
        await db.execute('DROP TABLE distribution_records');
        await db.execute('ALTER TABLE new_distribution_records RENAME TO distribution_records');
    }
}


  // Beneficiary CRUD
  Future<int> createBeneficiary(Beneficiary beneficiary) async {
    final db = await instance.database;
    return await db.insert('beneficiaries', beneficiary.toMap());
  }

   Future<Beneficiary?> getBeneficiaryByName(String name) async {
    final db = await instance.database;
    final maps = await db.query(
      'beneficiaries',
      where: 'name = ?',
      whereArgs: [name],
    );

    if (maps.isNotEmpty) {
      return Beneficiary.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Beneficiary>> getBeneficiaries() async {
    final db = await instance.database;
    final maps = await db.query('beneficiaries', orderBy: 'name ASC');
    return List.generate(maps.length, (i) => Beneficiary.fromMap(maps[i]));
  }

  Future<int> updateBeneficiary(Beneficiary beneficiary) async {
    final db = await instance.database;
    return db.update(
      'beneficiaries',
      beneficiary.toMap(),
      where: 'id = ?',
      whereArgs: [beneficiary.id],
    );
  }

  Future<int> deleteBeneficiary(int id) async {
    final db = await instance.database;
    return await db.delete(
      'beneficiaries',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DistributionRecord CRUD
  Future<DistributionRecord> createDistribution(DistributionRecord record) async {
    final db = await instance.database;
    final id = await db.insert('distribution_records', record.toMap());
    return record.copyWith(id: id);
  }

  Future<List<DistributionRecord>> getDistributionRecordsForBeneficiary(int beneficiaryId) async {
    final db = await instance.database;
    final maps = await db.query(
      'distribution_records',
      where: 'beneficiaryId = ?',
      whereArgs: [beneficiaryId],
      orderBy: 'distributedAt DESC',
    );
    return List.generate(maps.length, (i) => DistributionRecord.fromMap(maps[i]));
  }

  Future<List<DistributionRecord>> getDistributionRecords() async {
    final db = await instance.database;
    final maps = await db.query('distribution_records', orderBy: 'distributedAt DESC');
    return List.generate(maps.length, (i) => DistributionRecord.fromMap(maps[i]));
  }

    Future<int> updateDistribution(DistributionRecord record) async {
    final db = await instance.database;
    return db.update(
      'distribution_records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<int> deleteDistribution(int id) async {
    final db = await instance.database;
    return await db.delete(
      'distribution_records',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> getDetailedDistributionRecords({
    DateTime? startDate,
    DateTime? endDate,
    int? beneficiaryId,
  }) async {
    final db = await instance.database;
    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (startDate != null) {
      whereClause += 'distributedAt >= ?';
      whereArgs.add(startDate.toIso8601String());
    }
    if (endDate != null) {
      if (whereClause.isNotEmpty) whereClause += ' AND ';
      whereClause += 'distributedAt <= ?';
       // Add a day to include the entire end date
      whereArgs.add(endDate.add(const Duration(days: 1)).toIso8601String());
    }
    if (beneficiaryId != null) {
      if (whereClause.isNotEmpty) whereClause += ' AND ';
      whereClause += 'beneficiaryId = ?';
      whereArgs.add(beneficiaryId);
    }

    final result = await db.rawQuery('''
      SELECT
        b.name as beneficiaryName,
        dr.quantity,
        dr.distributedAt
      FROM distribution_records dr
      JOIN beneficiaries b ON dr.beneficiaryId = b.id
      ${whereClause.isNotEmpty ? 'WHERE $whereClause' : ''}
      ORDER BY dr.distributedAt DESC
    ''', whereArgs);

    return result;
  }

  Future<void> deleteAllData() async {
    final db = await instance.database;
    await db.delete('beneficiaries');
    await db.delete('distribution_records');
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
