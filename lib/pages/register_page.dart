import 'package:flutter/material.dart';
import 'register_page.dart';
import 'info_page.dart';
import 'login_page.dart';
import 'database_helper.dart';
import 'info_page.dart';


class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  TextEditingController usernameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool _isPressed = false;

  // 🔹 Alert Dialog لوجود المستخدم مسبقًا
  void showUserExistsDialog() {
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
              Icon(Icons.error_outline, color: Colors.red),
              SizedBox(width: 8),
              Text('خطأ'),
            ],
          ),
          content: const Text(
            'اسم المستخدم موجود مسبقًا. اختر اسمًا آخر.',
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

  void register() async {
  String username = usernameController.text.trim();
  String password = passwordController.text.trim();

  if (username.isEmpty || password.isEmpty) return;

  // التحقق إذا كان المستخدم موجود مسبقًا
  bool exists = await DatabaseHelper.instance.checkUserExists(username);

  if (exists) {
    showUserExistsDialog();
    return;
  }

  // إنشاء المستخدم الجديد
  await DatabaseHelper.instance.createUser(
    username,
    password,
    // لا نمرر isAdmin، سيأخذ القيمة الافتراضية 0 (مستخدم عادي)
  );

  if (!mounted) return;

  // قراءة بيانات المستخدم الجديد من قاعدة البيانات
  var user = await DatabaseHelper.instance.getUser(username, password);

  if (user != null) {
    final isAdmin = user['isAdmin'] == 1;

    // الانتقال إلى InfoPage بنفس طريقة تسجيل الدخول
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (context, animation, secondaryAnimation) => FadeTransition(
          opacity: animation,
          child: InfoPage(
            userId: user['id'],
            isAdmin: isAdmin,
          ),
        ),
      ),
    );
  }
}



  @override
  Widget build(BuildContext context) {
    final greenColor = const Color(0xFF2E7D32);
    final lightGreen = Colors.green[100]!.withOpacity(0.6);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green[200]!.withOpacity(0.7),
        elevation: 0,
        automaticallyImplyLeading: false,
       /* title: const Center(
          child: Text(
            'تسجيل مستخدم جديد',
            style: TextStyle(color: Colors.black),
          ),
        ),*/
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'images/b-g-login.jpg',
            fit: BoxFit.cover,
          ),
          Container(color: Colors.black.withOpacity(0.35)),
          Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'تسجيل مستخدم جديد',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black54,
                          offset: Offset(0, 3),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: 330,
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.13),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: Colors.white.withOpacity(0.3)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.25),
                          blurRadius: 15,
                          offset: const Offset(2, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 10),
                        TextField(
                          controller: usernameController,
                          autocorrect: false,
                          enableSuggestions: false,
                          autofillHints: null,
                          style: TextStyle(
                              color: greenColor, fontWeight: FontWeight.bold),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.95),
                            labelText: 'اسم المستخدم',
                            floatingLabelBehavior: FloatingLabelBehavior.never,
                            labelStyle: const TextStyle(color: Colors.grey),
                            prefixIcon: Icon(Icons.person, color: greenColor),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide(color: greenColor, width: 2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: passwordController,
                          obscureText: true,
                          autocorrect: false,
                          enableSuggestions: false,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.95),
                            labelText: 'كلمة المرور',
                            floatingLabelBehavior: FloatingLabelBehavior.never,
                            labelStyle: const TextStyle(color: Colors.grey),
                            prefixIcon: Icon(Icons.lock, color: greenColor),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide(color: greenColor, width: 2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        GestureDetector(
                          onTapDown: (_) => setState(() => _isPressed = true),
                          onTapUp: (_) => setState(() => _isPressed = false),
                          onTapCancel: () => setState(() => _isPressed = false),
                          onTap: register,
                          child: AnimatedScale(
                            scale: _isPressed ? 0.95 : 1.0,
                            duration: const Duration(milliseconds: 150),
                            child: Container(
                              width: double.infinity,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: lightGreen,
                                borderRadius: BorderRadius.circular(25),
                                boxShadow: [
                                  BoxShadow(
                                    color: lightGreen.withOpacity(0.4),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: const Center(
                                child: Text(
                                  'تسجيل',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              PageRouteBuilder(
                                transitionDuration:
                                    const Duration(milliseconds: 600),
                                pageBuilder:
                                    (context, animation, secondaryAnimation) =>
                                        SlideTransition(
                                  position: Tween(
                                          begin: const Offset(-1, 0),
                                          end: Offset.zero)
                                      .animate(CurvedAnimation(
                                          parent: animation,
                                          curve: Curves.easeOut)),
                                  child: const LoginPage(),
                                ),
                              ),
                            );
                          },
                          child: const Text(
                            'عودة لتسجيل الدخول',
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
