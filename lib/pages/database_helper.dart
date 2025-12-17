import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/FoodModel.dart';


class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('calorie_app.db');
    return _database!;
  }

Future<Map<String, dynamic>?> getUserById(int userId) async {
  final db = await database;
  final result = await db.query(
    'users',
    where: 'id = ?',
    whereArgs: [userId],
  );
  if (result.isNotEmpty) return result.first;
  return null;
}




  Future<void> fixAdmin() async {
  final db = await instance.database;

  await db.update(
    'users',
    {'isAdmin': 1},
    where: 'username = ?',
    whereArgs: ['admin'],
  );
}


  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 5,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // جدول المستخدمين
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        isAdmin INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.insert(
  'users',
  {'username': 'admin', 'password': '1234', 'isAdmin': 1},
  conflictAlgorithm: ConflictAlgorithm.ignore, // لتجنب التكرار
);


    // جدول الأصناف الرئيسية
    await db.execute('''
      CREATE TABLE food_master(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        calories REAL NOT NULL,
        protein REAL NOT NULL,
        fat REAL NOT NULL,
        carbs REAL NOT NULL,
        category TEXT NOT NULL,
        unit TEXT NOT NULL,
        serving_size REAL NOT NULL
      )
    ''');

    // جدول الأصناف المضافة لكل مستخدم
    await db.execute('''
      CREATE TABLE food_items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        quantity REAL NOT NULL,
        calories REAL NOT NULL,
        protein REAL NOT NULL,
        fat REAL NOT NULL,
        carbs REAL NOT NULL,
        FOREIGN KEY(user_id) REFERENCES users(id)
      )
    ''');

    // ⭐ جدول الأصناف التي يضيفها المستخدم (الجديد)
    await db.execute('''
      CREATE TABLE user_food_master(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        calories REAL NOT NULL,
        protein REAL NOT NULL,
        fat REAL NOT NULL,
        carbs REAL NOT NULL,
        unit TEXT NOT NULL DEFAULT 'غرام',
        serving_size REAL NOT NULL DEFAULT 100,
        category TEXT NOT NULL DEFAULT 'عام',
        FOREIGN KEY(user_id) REFERENCES users(id)
      )
    ''');
    

    // إدخال الأصناف الأساسية
    await _insertFoodMaster(db);
  }

  // الترقية بين الإصدارات
  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute("ALTER TABLE food_master ADD COLUMN category TEXT NOT NULL DEFAULT ''");
      await db.execute("ALTER TABLE food_master ADD COLUMN unit TEXT NOT NULL DEFAULT 'غرام'");
      await db.execute("ALTER TABLE food_master ADD COLUMN serving_size REAL NOT NULL DEFAULT 100");
    }

    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS user_food_master(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER NOT NULL,
          name TEXT NOT NULL,
          calories REAL NOT NULL,
          protein REAL NOT NULL,
          fat REAL NOT NULL,
          carbs REAL NOT NULL,
          unit TEXT NOT NULL DEFAULT 'غرام',
          serving_size REAL NOT NULL DEFAULT 100,
          category TEXT NOT NULL DEFAULT 'عام',
          FOREIGN KEY(user_id) REFERENCES users(id)
          
        )
      ''');
    }
   
  // ✅ إضافة العمود isAdmin إذا لم يكن موجود
  var tableInfo = await db.rawQuery("PRAGMA table_info(users)");
  bool hasIsAdmin = tableInfo.any((column) => column['name'] == 'isAdmin');
  if (!hasIsAdmin) {
    await db.execute("ALTER TABLE users ADD COLUMN isAdmin INTEGER NOT NULL DEFAULT 0");
  }

  // ✅ تحديث الأدمن مباشرة إذا وجد اسم المستخدم 'admin'
  await db.update(
    'users',
    {'isAdmin': 1},
    where: 'username = ?',
    whereArgs: ['admin'],
  );
  }

  Future<void> _insertFoodMaster(Database db) async {
    List<Map<String, dynamic>> foods = [
      {'name':'خبز أبيض','calories':265,'protein':9,'fat':3,'carbs':50,'category':'حبوب','unit':'غرام','serving_size':100},
      {'name':'خبز أسمر','calories':247,'protein':8,'fat':2.5,'carbs':45,'category':'حبوب','unit':'غرام','serving_size':100},
      {'name':'خبز توست','calories':252,'protein':9,'fat':3,'carbs':47,'category':'حبوب','unit':'غرام','serving_size':100},
      {'name':'خبز قمح كامل','calories':250,'protein':10,'fat':4,'carbs':46,'category':'حبوب','unit':'غرام','serving_size':100},
      {'name':'خبز شوفان','calories':250,'protein':9,'fat':4,'carbs':45,'category':'حبوب','unit':'غرام','serving_size':100},
      {'name':'تفاح','calories':52,'protein':0.3,'fat':0.2,'carbs':14,'category':'فواكه','unit':'غرام','serving_size':100},
      {'name':'موز','calories':89,'protein':1.1,'fat':0.3,'carbs':23,'category':'فواكه','unit':'غرام','serving_size':100},
      {'name':'برتقال','calories':47,'protein':0.9,'fat':0.1,'carbs':12,'category':'فواكه','unit':'غرام','serving_size':100},
      {'name':'عنب','calories':69,'protein':0.7,'fat':0.2,'carbs':18,'category':'فواكه','unit':'غرام','serving_size':100},
      {'name':'فراولة','calories':32,'protein':0.7,'fat':0.3,'carbs':7,'category':'فواكه','unit':'غرام','serving_size':100},
      {'name':'دجاج مسلوق','calories':165,'protein':31,'fat':3.6,'carbs':0,'category':'بروتين','unit':'غرام','serving_size':100},
      {'name':'لحم بقري','calories':250,'protein':26,'fat':15,'carbs':0,'category':'بروتين','unit':'غرام','serving_size':100},
      {'name':'لحم غنم','calories':294,'protein':25,'fat':21,'carbs':0,'category':'بروتين','unit':'غرام','serving_size':100},
      {'name':'سمك سالمون','calories':208,'protein':20,'fat':13,'carbs':0,'category':'بروتين','unit':'غرام','serving_size':100},
      {'name':'سمك تونا','calories':132,'protein':28,'fat':1,'carbs':0,'category':'بروتين','unit':'غرام','serving_size':100},
      {'name':'خيار','calories':15,'protein':0.7,'fat':0.1,'carbs':3.6,'category':'خضار','unit':'غرام','serving_size':100},
      {'name':'طماطم','calories':18,'protein':0.9,'fat':0.2,'carbs':3.9,'category':'خضار','unit':'غرام','serving_size':100},
      {'name':'خس','calories':15,'protein':1.4,'fat':0.2,'carbs':2.9,'category':'خضار','unit':'غرام','serving_size':100},
      {'name':'جزر','calories':41,'protein':0.9,'fat':0.2,'carbs':10,'category':'خضار','unit':'غرام','serving_size':100},
      {'name':'بطاطا','calories':77,'protein':2,'fat':0.1,'carbs':17,'category':'خضار','unit':'غرام','serving_size':100},
      {'name':'جبن شيدر','calories':402,'protein':25,'fat':33,'carbs':1.3,'category':'ألبان','unit':'غرام','serving_size':100},
      {'name':'بيض','calories':155,'protein':13,'fat':11,'carbs':1,'category':'ألبان','unit':'غرام','serving_size':100},
      {'name':'لبن زبادي','calories':59,'protein':10,'fat':0.4,'carbs':3.6,'category':'ألبان','unit':'غرام','serving_size':100},
      {'name':'عسل','calories':304,'protein':0.3,'fat':0,'carbs':82,'category':'سكريات','unit':'غرام','serving_size':100},
      {'name':'زيت زيتون','calories':884,'protein':0,'fat':100,'carbs':0,'category':'دهون','unit':'غرام','serving_size':100},
      {'name':'حمص مطبوخ','calories':164,'protein':9,'fat':2.6,'carbs':27,'category':'بقوليات','unit':'غرام','serving_size':100},
      {'name':'عدس مطبوخ','calories':116,'protein':9,'fat':0.4,'carbs':20,'category':'بقوليات','unit':'غرام','serving_size':100},
      {'name':'كوسة','calories':17,'protein':1.2,'fat':0.3,'carbs':3.1,'category':'خضار','unit':'غرام','serving_size':100},
      {'name':'بروكلي','calories':34,'protein':2.8,'fat':0.4,'carbs':7,'category':'خضار','unit':'غرام','serving_size':100},
      {'name':'سبانخ','calories':23,'protein':2.9,'fat':0.4,'carbs':3.6,'category':'خضار','unit':'غرام','serving_size':100},
    ];

    for (var food in foods) {
      await db.insert('food_master', food, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  // دوال المستخدمين
  Future<Map<String, dynamic>?> getUser(String username, String password) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    if (result.isNotEmpty) return result.first;
    return null;
  }

  Future<int> createUser(String username, String password, {int isAdmin = 0}) async {
  final db = await database;
  return await db.insert(
    'users',
    {'username': username, 'password': password, 'isAdmin': isAdmin},
    conflictAlgorithm: ConflictAlgorithm.fail,
  );
}

  // دوال food_items
  Future<List<Map<String, dynamic>>> getFoodItems(int userId) async {
    final db = await database;
    return await db.query('food_items', where: 'user_id = ?', whereArgs: [userId]);
  }

  Future<int> addFoodItem({
    required int userId,
    required String name,
    required double quantity,
    required double calories,
    required double protein,
    required double fat,
    required double carbs,
  }) async {
    final db = await database;
    return await db.insert('food_items', {
      'user_id': userId,
      'name': name,
      'quantity': quantity,
      'calories': calories,
      'protein': protein,
      'fat': fat,
      'carbs': carbs,
    });
  }

  Future<int> deleteFoodItem(int id) async {
    final db = await database;
    return await db.delete('food_items', where: 'id = ?', whereArgs: [id]);
  }

  // ⭐ دوال user_food_master
  Future<int> addUserFood({
    required int userId,
    required String name,
    required double calories,
    required double protein,
    required double fat,
    required double carbs,
    String unit = 'غرام',
    double servingSize = 100,
    String category = 'عام',
  }) async {
    final db = await database;

    return await db.insert('user_food_master', {
      'user_id': userId,
      'name': name,
      'calories': calories,
      'protein': protein,
      'fat': fat,
      'carbs': carbs,
      'unit': unit,
      'serving_size': servingSize,
      'category': category,
    });
  }

  Future<List<Map<String, dynamic>>> getUserFoods(int userId) async {
    final db = await database;
    return await db.query(
      'user_food_master',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  Future<int> deleteUserFood(int id) async {
    final db = await database;
    return await db.delete(
      'user_food_master',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ⬇⬇⬇ الدالة التي طلبتي إضافتها ⬇⬇⬇
  Future<int> addFoodToMaster(FoodModel food) async {
    final db = await database;
    return await db.insert(
      'food_master',
      food.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

Future<bool> checkUserExists(String username) async {
  final db = await instance.database;

  final allUsers = await db.query('users');
  print('ALL USERS IN DB: $allUsers');

  final result = await db.query(
    'users',
    where: 'username = ?',
    whereArgs: [username.trim()],
  );

  print('USERNAME ENTERED: "${username.trim()}"');
  print('QUERY RESULT: $result');

  return result.isNotEmpty;
}




}
