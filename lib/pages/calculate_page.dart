import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'food_selection_page.dart'; // ← عدّلي الاسم لو مختلف

class CalculatePage extends StatefulWidget {
  final int userId;

  const CalculatePage({super.key, required this.userId});

  @override
  State<CalculatePage> createState() => _CalculatePageState();
}

class _CalculatePageState extends State<CalculatePage> {
  String? selectedFood;
  double quantity = 100;

  List<Map<String, dynamic>> foodList = [];
  List<Map<String, dynamic>> addedItems = [];

  double totalCalories = 0;
  double totalProtein = 0;
  double totalFat = 0;
  double totalCarbs = 0;

  @override
  void initState() {
    super.initState();
    loadFoods();
  }

  void loadFoods() async {
    final db = DatabaseHelper.instance;
    var foods = await db.database.then((database) => database.query('food_master'));
    setState(() {
      foodList = foods;
    });
  }

  void addFood() async {
    if (selectedFood == null || quantity <= 0) return;

    final food = foodList.firstWhere((f) => f['name'] == selectedFood);

    final cal = (food['calories'] as num) * quantity / 100;
    final pro = (food['protein'] as num) * quantity / 100;
    final fat = (food['fat'] as num) * quantity / 100;
    final car = (food['carbs'] as num) * quantity / 100;

    await DatabaseHelper.instance.addFoodItem(
      userId: widget.userId,
      name: selectedFood!,
      quantity: quantity,
      calories: cal,
      protein: pro,
      fat: fat,
      carbs: car,
    );

    // نضيف الكارد للقائمة داخل الصفحة
    setState(() {
      addedItems.add({
        "name": selectedFood!,
        "quantity": quantity,
        "cal": cal,
        "pro": pro,
        "fat": fat,
        "carbs": car,
      });

      totalCalories += cal;
      totalProtein += pro;
      totalFat += fat;
      totalCarbs += car;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تمت إضافة الصنف'), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0e1a2b),

      appBar: AppBar(
        backgroundColor: const Color(0xff0e1a2b),
        elevation: 0,
        title: const Text('الحساب', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,

        // زر الرجوع لصفحة اختيار صنف
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => FoodSelectionPage(userId: widget.userId, isAdmin: false)),
            );
          },
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            // DROPDOWN
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedFood,
                  dropdownColor: const Color(0xff1c2b3e),
                  hint: const Text('اختر الصنف', style: TextStyle(color: Colors.white70)),
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                  items: foodList.map((f) {
                    return DropdownMenuItem<String>(
                      value: f['name'] as String,
                      child: Text(f['name'], style: const TextStyle(color: Colors.white)),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => selectedFood = value),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // SLIDER للكمية
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("الكمية بالغرام", style: TextStyle(color: Colors.white70)),
                Slider(
                  value: quantity,
                  min: 10,
                  max: 500,
                  divisions: 49,
                  label: "${quantity.round()} غرام",
                  onChanged: (val) => setState(() => quantity = val),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // زر الإضافة
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: addFood,
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('إضافة', style: TextStyle(fontSize: 18)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff1c2b3e),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),

            const SizedBox(height: 25),

            // مجموع القيم
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Text("📊 المجموع حتى الآن", style: TextStyle(color: Colors.white, fontSize: 17)),
                  const SizedBox(height: 8),
                  Text("السعرات: ${totalCalories.toStringAsFixed(1)}", style: const TextStyle(color: Colors.white)),
                  Text("البروتين: ${totalProtein.toStringAsFixed(1)} g", style: const TextStyle(color: Colors.white)),
                  Text("الدهون: ${totalFat.toStringAsFixed(1)} g", style: const TextStyle(color: Colors.white)),
                  Text("الكارب: ${totalCarbs.toStringAsFixed(1)} g", style: const TextStyle(color: Colors.white)),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // قائمة العناصر المضافة
            Expanded(
              child: ListView.builder(
                itemCount: addedItems.length,
                itemBuilder: (_, i) {
                  final item = addedItems[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(item["name"], style: const TextStyle(color: Colors.white)),
                        Text("${item["cal"].toStringAsFixed(1)} Cal", style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                  );
                },
              ),
            ),

          ],
        ),
      ),
    );
  }
}
