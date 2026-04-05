import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// ===================== DATABASE SERVICE =====================
class DataService {

  // ===================== DATABASE INSTANCE =====================
  static Database? _database;

  // ===================== GET DATABASE =====================
  static Future<Database> get database async {

    // RETURN EXISTING DATABASE IF ALREADY INITIALIZED
    if (_database != null) return _database!;

    // OTHERWISE INITIALIZE DATABASE
    _database = await _initDatabase();
    return _database!;
  }

  // ===================== INITIALIZE DATABASE =====================
  static Future<Database> _initDatabase() async {

    // GET DEVICE DATABASE PATH
    final dbPath = await getDatabasesPath();

    // SET DATABASE FILE NAME
    final path = join(dbPath, 'transit_restore.db');

    // OPEN DATABASE
    return await openDatabase(
      path,
      version: 1,

      // ===================== CREATE TABLES =====================
      onCreate: (db, version) async {

        // USER REPORTS TABLE
        await db.execute('''
          CREATE TABLE user_reports(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userName TEXT,
            kind TEXT,
            brand TEXT,
            color TEXT,
            size TEXT,
            busPlate TEXT,
            route TEXT,
            date TEXT,
            time TEXT,
            picture TEXT,
            status TEXT
          )
        ''');

        // ADMIN REPORTS TABLE
        await db.execute('''
          CREATE TABLE admin_reports(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            kind TEXT,
            brand TEXT,
            color TEXT,
            size TEXT,
            busPlate TEXT,
            route TEXT,
            date TEXT,
            time TEXT,
            picture TEXT
          )
        ''');

        // DELIVERY REQUESTS TABLE
        await db.execute('''
          CREATE TABLE delivery_requests(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userReportId INTEGER,
            userId TEXT,
            recipientName TEXT,
            contactNumber TEXT,
            deliveryAddress TEXT,
            itemDescription TEXT,
            preferredTime TEXT,
            idPicture TEXT,
            notes TEXT,
            status TEXT
          )
        ''');
      },
    );
  }

  // ===================== USER REPORTS =====================

  // INSERT USER REPORT
  static Future<void> submitUserReport(Map<String, dynamic> report) async {
    final db = await database;
    await db.insert('user_reports', report);
  }

  // GET ALL USER REPORTS
  static Future<List<Map<String, dynamic>>> getUserReports() async {
    final db = await database;
    return await db.query('user_reports');
  }

  // ===================== ADMIN REPORTS =====================

  // INSERT ADMIN REPORT
  static Future<void> submitAdminReport(Map<String, dynamic> report) async {
    final db = await database;
    await db.insert('admin_reports', report);
  }

  // GET ALL ADMIN REPORTS
  static Future<List<Map<String, dynamic>>> getAdminReports() async {
    final db = await database;
    return await db.query('admin_reports');
  }

  // ===================== MATCH LOGIC =====================

  static Future<List<Map<String, dynamic>>> getMatchesForUserReport(int userReportId) async {

    final db = await database;

    // GET SPECIFIC USER REPORT
    final userReports = await db.query(
      'user_reports',
      where: 'id = ?',
      whereArgs: [userReportId],
    );

    if (userReports.isEmpty) return [];

    final user = userReports.first;

    // GET ALL ADMIN REPORTS
    final adminReports = await db.query('admin_reports');

    List<Map<String, dynamic>> matches = [];

    // ===================== MATCH COMPARISON =====================
    for (var admin in adminReports) {

      bool kindMatch = user['kind'] == null || user['kind'] == '' || user['kind'] == admin['kind'];
      bool colorMatch = user['color'] == null || user['color'] == '' || user['color'] == admin['color'];
      bool brandMatch = user['brand'] == null || user['brand'] == '' || user['brand'] == admin['brand'];
      bool sizeMatch = user['size'] == null || user['size'] == '' || user['size'] == admin['size'];

      // IF ANY FIELD MATCHES → ADD TO MATCH LIST
      if (kindMatch || colorMatch || brandMatch || sizeMatch) {
        matches.add({
          'userReport': user,
          'adminReport': admin,
        });
      }
    }

    // ===================== UPDATE USER REPORT STATUS =====================
    if (matches.isNotEmpty) {
      await db.update(
        'user_reports',
        {'status': 'matched'},
        where: 'id = ?',
        whereArgs: [userReportId],
      );
    } else {
      await db.update(
        'user_reports',
        {'status': 'declined'},
        where: 'id = ?',
        whereArgs: [userReportId],
      );
    }

    return matches;
  }

  // ===================== DELIVERY REQUESTS =====================

  // INSERT DELIVERY REQUEST
  static Future<void> submitDeliveryRequest(Map<String, dynamic> requestData) async {
    final db = await database;
    await db.insert('delivery_requests', requestData);
  }

  // GET ALL DELIVERY REQUESTS
  static Future<List<Map<String, dynamic>>> getAllDeliveries() async {
    final db = await database;
    return await db.query('delivery_requests', orderBy: 'id DESC');
  }

  // GET USER-SPECIFIC DELIVERY REQUESTS
  static Future<List<Map<String, dynamic>>> getDeliveriesForUser(String userId) async {
    final db = await database;
    return await db.query(
      'delivery_requests',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
  }

  // APPROVE DELIVERY
  static Future<void> approveDelivery(int deliveryId) async {
    final db = await database;
    await db.update(
      'delivery_requests',
      {'status': 'approved'},
      where: 'id = ?',
      whereArgs: [deliveryId],
    );
  }

  // CANCEL DELIVERY
  static Future<void> cancelDelivery(int deliveryId) async {
    final db = await database;
    await db.update(
      'delivery_requests',
      {'status': 'canceled'},
      where: 'id = ?',
      whereArgs: [deliveryId],
    );
  }

  // ===================== COUNT METHODS =====================

  // COUNT DECLINED (LOST)
  static Future<int> getLostCount() async {
    final db = await database;
    final result = await db.rawQuery(
        "SELECT COUNT(*) as count FROM user_reports WHERE status = 'declined'");
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // COUNT MATCHED
  static Future<int> getMatchCount() async {
    final db = await database;
    final result = await db.rawQuery(
        "SELECT COUNT(*) as count FROM user_reports WHERE status = 'matched'");
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // COUNT DELIVERY REQUESTS
  static Future<int> getDeliveryCount() async {
    final db = await database;
    final result = await db.rawQuery(
        "SELECT COUNT(*) as count FROM delivery_requests");
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ===================== GET MATCHED REPORTS =====================
  static Future<List<Map<String, dynamic>>> getMatchesForReport() async {
    final db = await database;
    return await db.query(
      'user_reports',
      where: "status = 'matched'",
    );
  }
}