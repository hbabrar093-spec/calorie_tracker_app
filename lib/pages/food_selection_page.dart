import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'quantity_page.dart';
import 'add_food_page.dart'; // تأكدي من مسار الصفحة
import 'info_page.dart';

class FoodSelectionPage extends StatefulWidget {
  final int userId;
  final bool isAdmin; // ✅ أضفنا isAdmin

  const FoodSelectionPage({super.key, required this.userId, required this.isAdmin});

  @override
  State<FoodSelectionPage> createState() => _FoodSelectionPageState();
}

class _FoodSelectionPageState extends State<FoodSelectionPage> {
  List<Map<String, dynamic>> foodList = [];
  List<Map<String, dynamic>> filteredList = [];
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadFoods();
    searchController.addListener(_searchFoods);
  }

  void loadFoods() async {
    final db = await DatabaseHelper.instance.database;

    // الأصناف الأساسية
    final masterFoods = await db.query('food_master');

    // الأصناف المضافة من قبل المستخدم
    final userFoods = await db.query(
      'user_food_master',
      where: 'user_id = ?',
      whereArgs: [widget.userId],
    );

    setState(() {
      foodList = [...masterFoods, ...userFoods]; // دمج القوائم
      filteredList = [...masterFoods, ...userFoods];
    });
  }

  void _searchFoods() {
    final query = searchController.text.toLowerCase();
    setState(() {
      filteredList = foodList.where((food) {
        final name = food['name'].toString().toLowerCase();
        return name.contains(query);
      }).toList();
    });
  }

  IconData _getIcon(String category) {
    switch (category) {
      case 'حبوب':
        return Icons.bakery_dining;
      case 'فواكه':
        return Icons.local_florist;
      case 'خضار':
        return Icons.grass;
      case 'بروتين':
        return Icons.set_meal;
      case 'ألبان':
        return Icons.icecream;
      case 'دهون':
        return Icons.oil_barrel;
      case 'سكريات':
        return Icons.cake;
      case 'بقوليات':
        return Icons.rice_bowl;
      default:
        return Icons.fastfood;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  backgroundColor: Colors.green[300],
  elevation: 0,
  centerTitle: true,
  automaticallyImplyLeading: false, // منع السهم الافتراضي
  actions: [
    IconButton(
      icon: const Icon(Icons.arrow_forward), // سهم ينظر للخلف
      onPressed: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => InfoPage(
              userId: widget.userId,
              isAdmin: widget.isAdmin,
            ),
          ),
        );
      },
    ),
  ],
),

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green[50]!, Colors.green[100]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            // 🔹 Row حقل البحث مع زر الإضافة
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        hintText: 'ابحث عن صنف...',
                        prefixIcon: const Icon(Icons.search, color: Colors.green),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.9),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (widget.isAdmin)
                    Container(
                      height: 55,
                      width: 55,
                      decoration: BoxDecoration(
                        color: Colors.green[400],
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.add, size: 30, color: Colors.white),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AddFoodPage(userId: widget.userId),
                            ),
                          ).then((_) => loadFoods());
                        },
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Scrollbar(
                thumbVisibility: true,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: filteredList.length,
                  itemBuilder: (context, index) {
                    final food = filteredList[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      color: Colors.green[50]!.withOpacity(0.8),
                      child: ListTile(
                        leading: Icon(
                          _getIcon(food['category']),
                          color: Colors.green[700],
                          size: 30,
                        ),
                        title: Text(
                          food['name'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('سعرات: ${food['calories']} كال/100غ'),
                        trailing: IconButton(
                          icon: const Icon(Icons.add_circle, color: Colors.green),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => QuantityPage(
                                  userId: widget.userId,
                                  food: food,
                                  isAdmin: widget.isAdmin, // ✅ تمرير القيمة من الصفحة الحالية
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      // ✅ الزر العائم الأصلي أزلناه لأنه أصبح في الأعلى
    );
  }
}
