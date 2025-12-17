import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'daily_summary_page.dart';
import 'food_selection_page.dart';

class QuantityPage extends StatefulWidget {
  final int userId;
  final Map<String, dynamic> food;
  final bool isAdmin; // ⚡️ أضفنا isAdmin

  const QuantityPage({super.key, required this.userId, required this.food, required this.isAdmin,});

  @override
  State<QuantityPage> createState() => _QuantityPageState();
}

class _QuantityPageState extends State<QuantityPage> {
  double quantity = 100; // القيمة الافتراضية
  late double calories, protein, fat, carbs;
  bool isLoading = false; // يتحكم بعرض الـ loading

  @override
  void initState() {
    super.initState();
    _calculateMacros();
  }

  void _calculateMacros() {
    final food = widget.food;
    setState(() {
      calories = (food['calories'] as num) * quantity / 100;
      protein = (food['protein'] as num) * quantity / 100;
      fat = (food['fat'] as num) * quantity / 100;
      carbs = (food['carbs'] as num) * quantity / 100;
    });
  }

  // 🔹 Alert عند إضافة الصنف
  void _showAddedAlert() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white.withOpacity(0.95),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: const [
              Icon(Icons.check_circle_outline, color: Colors.green),
              SizedBox(width: 8),
              Text('تمت الإضافة'),
            ],
          ),
          content: const Text(
            'تمت إضافة الصنف بنجاح',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'حسنًا',
                style: TextStyle(
                  color: Color(0xFF2E7D32),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _addFood() async {
    if (quantity <= 0) return;

    setState(() {
      isLoading = true; // بدء التحميل
    });

    await DatabaseHelper.instance.addFoodItem(
      userId: widget.userId,
      name: widget.food['name'],
      quantity: quantity,
      calories: calories,
      protein: protein,
      fat: fat,
      carbs: carbs,
    );

    // 🔹 تأخير صغير قبل إزالة الـ Loading
    await Future.delayed(const Duration(milliseconds: 700));

    setState(() {
      isLoading = false; // انتهاء التحميل
    });

    _showAddedAlert(); // عرض التنبيه بعد انتهاء التحميل
  }

  void _reviewDay() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DailySummaryPage(
          userId: widget.userId,
          isAdmin: widget.isAdmin,
          selectedFood: widget.food,
        ),
      ),
    );
  }

  IconData _getMacroIcon(String label) {
    switch (label) {
      case 'السعرات':
        return Icons.local_fire_department;
      case 'البروتين':
        return Icons.set_meal;
      case 'الدهون':
        return Icons.water_drop;
      case 'الكربوهيدرات':
        return Icons.bakery_dining;
      default:
        return Icons.info;
    }
  }

  Widget _infoRow(String label, String value) {
    return Row(
      children: [
        Icon(
          _getMacroIcon(label),
          color: Colors.green[700],
          size: 28,
        ),
        const SizedBox(width: 10),
        Text(
          '$label: ',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.green[700],
          ),
        ),
        Text(value),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  backgroundColor: Colors.green[300],
  elevation: 0,
  centerTitle: false,
  automaticallyImplyLeading: false, // منع أي سهم افتراضي
  actions: [
    IconButton(
      icon: const Icon(Icons.arrow_forward, color: Colors.black), // السهم على اليمين
      onPressed: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => FoodSelectionPage(
              userId: widget.userId,
              isAdmin: widget.isAdmin,
            ),
          ),
        );
      },
    ),
  ],
),

      body: Stack(
        children: [
          // المحتوى الرئيسي
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green[50]!, Colors.green[100]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    widget.food['name'],
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  color: Colors.green[50]!.withOpacity(0.8),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _infoRow('السعرات', '${widget.food['calories']} كال/100غ'),
                        const SizedBox(height: 8),
                        _infoRow('البروتين', '${widget.food['protein']} غ'),
                        const SizedBox(height: 8),
                        _infoRow('الدهون', '${widget.food['fat']} غ'),
                        const SizedBox(height: 8),
                        _infoRow('الكربوهيدرات', '${widget.food['carbs']} غ'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'الكمية بالجرام',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.scale, color: Colors.green[700]),
                  ),
                  onChanged: (value) {
                    quantity = double.tryParse(value) ?? 0;
                    _calculateMacros();
                  },
                ),
                const SizedBox(height: 20),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  color: Colors.green[50]!.withOpacity(0.8),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _infoRow('السعرات', calories.toStringAsFixed(1)),
                        const SizedBox(height: 8),
                        _infoRow('البروتين', protein.toStringAsFixed(1)),
                        const SizedBox(height: 8),
                        _infoRow('الدهون', fat.toStringAsFixed(1)),
                        const SizedBox(height: 8),
                        _infoRow('الكربوهيدرات', carbs.toStringAsFixed(1)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _addFood,
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.green[400], // أخضر أدكن
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 25),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
  ),
  icon: const Icon(Icons.add_circle,color: Colors.black),
  label: const Text('إضافة', style: TextStyle(fontSize: 18,color: Colors.black)),
                    ),
                    ElevatedButton.icon(
                      onPressed: _reviewDay,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[200],
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 25),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                      ),
                      icon: const Icon(Icons.calendar_today,color: Colors.black),
                      label: const Text('مراجعة اليوم', style: TextStyle(fontSize: 18,color: Colors.black)),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Overlay للـ Loading
          if (isLoading)
            Container(
              color: Colors.black45,
              child: const Center(
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
