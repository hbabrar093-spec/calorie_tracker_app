import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'quantity_page.dart';
import 'food_selection_page.dart';

class DailySummaryPage extends StatefulWidget {
  final int userId;
  final bool isAdmin; // ✅ أضفنا
  final Map<String, dynamic> selectedFood; // <-- أضيفي هذا

  const DailySummaryPage({super.key, required this.userId ,required this.isAdmin,required this.selectedFood});

  @override
  State<DailySummaryPage> createState() => _DailySummaryPageState();
}

class _DailySummaryPageState extends State<DailySummaryPage> {
  List<Map<String, dynamic>> foodItems = [];
  double totalCalories = 0;
  double totalProtein = 0;
  double totalFat = 0;
  double totalCarbs = 0;
 

  @override
  void initState() {
    super.initState();
    loadFoodItems();
  }

  void loadFoodItems() async {
    final items = await DatabaseHelper.instance.getFoodItems(widget.userId);
    setState(() {
      foodItems = items;
      _calculateTotals();
    });
  }

  void _calculateTotals() {
    totalCalories = 0;
    totalProtein = 0;
    totalFat = 0;
    totalCarbs = 0;

    for (var item in foodItems) {
      totalCalories += item['calories'] as double;
      totalProtein += item['protein'] as double;
      totalFat += item['fat'] as double;
      totalCarbs += item['carbs'] as double;
    }
  }

  void _deleteItem(int id) async {
    await DatabaseHelper.instance.deleteFoodItem(id);
    loadFoodItems();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حذف الصنف')),
    );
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
  automaticallyImplyLeading: false, // لمنع ظهور أي سهم افتراضي
  actions: [ // نجعل السهم يظهر على اليمين
    IconButton(
      icon: const Icon(Icons.arrow_forward, color: Colors.black), // السهم يتجه للأمام
      onPressed: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => QuantityPage(
              userId: widget.userId,
              food: widget.selectedFood, // تمرير نفس الصنف عند الرجوع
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
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: foodItems.isEmpty
                  ? const Center(
                      child: Text(
                        'لم تضف أي صنف بعد',
                        style: TextStyle(fontSize: 18, color: Colors.green),
                      ),
                    )
                  : ListView.builder(
                      itemCount: foodItems.length,
                      itemBuilder: (context, index) {
                        final item = foodItems[index];
                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          color: Colors.green[50]!.withOpacity(0.8),
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            leading: Icon(
                              _getIcon(item['category'] ?? ''),
                              color: Colors.green[700],
                              size: 30,
                            ),
                            title: Text(
                              item['name'],
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            subtitle: Text(
                                'كمية: ${item['quantity']}غ\nسعرات: ${item['calories'].toStringAsFixed(1)} كالوري\nبروتين: ${item['protein'].toStringAsFixed(1)} غ\nدهون: ${item['fat'].toStringAsFixed(1)} غ\nكربوهيدرات: ${item['carbs'].toStringAsFixed(1)} غ'),
                            isThreeLine: true,
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteItem(item['id']),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 10),
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              color: Colors.green[200]!.withOpacity(0.8),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'مجموع اليوم',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildTotalColumn('السعرات', totalCalories),
                        _buildTotalColumn('البروتين', totalProtein),
                        _buildTotalColumn('الدهون', totalFat),
                        _buildTotalColumn('الكربوهيدرات', totalCarbs),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
               
    // التعديل: الانتقال لصفحة FoodSelectionPage
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FoodSelectionPage(
          userId: widget.userId,
          isAdmin: widget.isAdmin, // ✅ القيمة حسب المستخدم
        ),
      ),
    );
  },
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.green[400],
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
  ),
  icon: const Icon(Icons.add_circle_outline,color: Colors.black,),
  label: const Text(
    'إضافة صنف جديد',
    style: TextStyle(fontSize: 18,color: Colors.black),
  ),
),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalColumn(String label, double value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green),
        ),
        const SizedBox(height: 4),
        Text(
          value.toStringAsFixed(1),
          style: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
      ],
    );
  }
}
