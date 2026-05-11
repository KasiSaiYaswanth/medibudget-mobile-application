import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';

class MedicineDatabaseService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'medibudget_medicines.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE medicines (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        generic_name TEXT,
        dosage TEXT,
        manufacturer TEXT,
        category TEXT,
        symptoms TEXT,
        aliases TEXT, -- JSON string of aliases
        created_at TEXT
      )
    ''');

    // Insert some initial common Indian medicines for testing
    await _insertInitialData(db);
  }

  Future<void> _insertInitialData(Database db) async {
    final List<Map<String, dynamic>> initialMedicines = [
      {
        'id': '1',
        'name': 'Dolo 650',
        'generic_name': 'Paracetamol',
        'dosage': '650mg',
        'manufacturer': 'Micro Labs Ltd',
        'category': 'Analgesic/Antipyretic',
        'symptoms': 'Fever, Body pain',
        'aliases': '["DOLO650", "DOLA650", "DOLO"]',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '2',
        'name': 'Crocin Advance',
        'generic_name': 'Paracetamol',
        'dosage': '500mg',
        'manufacturer': 'GSK',
        'category': 'Analgesic/Antipyretic',
        'symptoms': 'Fever, Headache',
        'aliases': '["CROCIN", "CROCIN ADVANCE"]',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '3',
        'name': 'Amoxiclav 625',
        'generic_name': 'Amoxicillin + Clavulanic Acid',
        'dosage': '625mg',
        'manufacturer': 'Abbott',
        'category': 'Antibiotic',
        'symptoms': 'Bacterial infections',
        'aliases': '["AMOXICLAV", "AMOXICILLIN"]',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '4',
        'name': 'Pantocid 40',
        'generic_name': 'Pantoprazole',
        'dosage': '40mg',
        'manufacturer': 'Sun Pharma',
        'category': 'Proton Pump Inhibitor',
        'symptoms': 'Acidity, GERD',
        'aliases': '["PANTOCID", "PANTOPRAZOLE"]',
        'created_at': DateTime.now().toIso8601String(),
      },
    ];

    for (var med in initialMedicines) {
      await db.insert('medicines', med, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  Future<List<Map<String, dynamic>>> searchMedicine(String query) async {
    final db = await database;
    // Search in name, generic_name, and aliases
    return await db.query(
      'medicines',
      where: 'name LIKE ? OR generic_name LIKE ? OR aliases LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
    );
  }

  Future<List<Map<String, dynamic>>> getAllMedicines() async {
    final db = await database;
    return await db.query('medicines');
  }
}
