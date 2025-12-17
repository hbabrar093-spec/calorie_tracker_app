import 'package:flutter/material.dart';
import '../models/FoodModel.dart';
import 'database_helper.dart';


class AddFoodPage extends StatefulWidget {
  final int userId; // معرف المستخدم الحالي

  const AddFoodPage({Key? key, required this.userId}) : super(key: key);

  @override
  State<AddFoodPage> createState() => _AddFoodPageState();
}

class _AddFoodPageState extends State<AddFoodPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _caloriesController = TextEditingController();
  final TextEditingController _proteinController = TextEditingController();
  final TextEditingController _fatController = TextEditingController();
  final TextEditingController _carbsController = TextEditingController();
  final TextEditingController _unitController = TextEditingController(text: 'غرام');
  final TextEditingController _servingController = TextEditingController(text: '100');
  final TextEditingController _categoryController = TextEditingController(text: 'عام');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة صنف جديد'),
        backgroundColor: Colors.green[700],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildTextField(_nameController, 'اسم الصنف', Icons.fastfood),
              _buildTextField(_caloriesController, 'السعرات الحرارية', Icons.local_fire_department, isNumber: true),
              _buildTextField(_proteinController, 'البروتين', Icons.egg, isNumber: true),
              _buildTextField(_fatController, 'الدهون', Icons.opacity, isNumber: true),
              _buildTextField(_carbsController, 'الكربوهيدرات', Icons.grain, isNumber: true),
              _buildTextField(_unitController, 'الوحدة', Icons.straighten),
              _buildTextField(_servingController, 'حجم الحصة', Icons.scale, isNumber: true),
              _buildTextField(_categoryController, 'الفئة', Icons.category),
              const SizedBox(height: 20),
            ElevatedButton.icon(
  icon: const Icon(Icons.add),
  label: const Text('إضافة الصنف'),
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.green[600],
    foregroundColor: Colors.white, // ✅ النص والأيقونة باللون الأبيض
    padding: const EdgeInsets.symmetric(vertical: 14),
  ),
  onPressed: _addFood,
),

            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.green[700]),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'الرجاء إدخال $label';
          }
          return null;
        },
      ),
    );
  }
Future<void> _addFood() async {
  if (_formKey.currentState!.validate()) {
    final food = FoodModel(
      name: _nameController.text,
      calories: double.tryParse(_caloriesController.text) ?? 0,
      protein: double.tryParse(_proteinController.text) ?? 0,
      fat: double.tryParse(_fatController.text) ?? 0,
      carbs: double.tryParse(_carbsController.text) ?? 0,
      unit: _unitController.text,
      servingSize: double.tryParse(_servingController.text) ?? 100,
      category: _categoryController.text,
    );

    // جلب بيانات المستخدم لمعرفة إذا كان أدمن
    final user = await DatabaseHelper.instance.getUserById(widget.userId);

    if (user != null && user['isAdmin'] == 1) {
      // ➤ إذا أدمن، أضف مباشرة إلى food_master ليظهر للجميع
      await DatabaseHelper.instance.addFoodToMaster(food);
    } else {
      // ➤ إذا مستخدم عادي، أضف إلى user_food_master
      await DatabaseHelper.instance.addUserFood(
        userId: widget.userId,
        name: food.name,
        calories: food.calories,
        protein: food.protein,
        fat: food.fat,
        carbs: food.carbs,
        unit: food.unit,
        servingSize: food.servingSize,
        category: food.category,
      );
    }

    // عرض Alert Dialog بنفس شكل صفحة الحساب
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
              onPressed: () {
                Navigator.pop(context); // إغلاق التنبيه
                Navigator.pop(context); // العودة لصفحة اختيار الأصناف
              },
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
}

}
