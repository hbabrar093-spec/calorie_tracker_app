import 'package:flutter/material.dart';
import 'food_selection_page.dart'; // تأكد من استيراد الصفحة الجديدة
import 'login_page.dart';
class InfoPage extends StatefulWidget {
  final int userId;
  final bool isAdmin; // ✅ أضفنا متغير isAdmin

  const InfoPage({super.key, required this.userId, required this.isAdmin});

  @override
  State<InfoPage> createState() => _InfoPageState();
}

class _InfoPageState extends State<InfoPage> with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     appBar: AppBar(
         backgroundColor: Colors.green[200]!.withOpacity(0.7), // أخضر فاتح وشفاف قليلاً
        elevation: 0,
        automaticallyImplyLeading: false, // ✅ منع ظهور أي سهم تلقائي
       /* title: const Center(
          child: Text(
            'التعريف بالتطبيق',
            style: TextStyle(color: Colors.black),
          ),
        ),*/
      ),
      body: Stack(
        children: [
          // صورة الخلفية
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('images/background-info-2.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // طبقة شفافة لتحسين التباين
          Container(
            color: const Color.fromRGBO(0, 0, 0, 0.4), // ✅ استبدال withOpacity
          ),


          // زر الرجوع لصفحة تسجيل الدخول
/*Positioned(
  top: 40,
  right: 20,
  child: IconButton(
    icon: const Icon(Icons.arrow_back, color: Colors.white, size: 26),
    onPressed: () {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (context, animation, secondaryAnimation) => FadeTransition(
            opacity: animation,
            child: const LoginPage(),
          ),
        ),
      );
    },
  ),
),*/


          // المحتوى المتحرك
          FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const SizedBox(height: 20),

                    // جملة الترحيب
                    const Text(
                      'أهلاً بك في تطبيق كالوري \nلتتبع وحساب السعرات الحرارية بسهولة ودقة!',
                      style: TextStyle(
                        fontSize: 22,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.right,
                    ),
                    const SizedBox(height: 20),

                    // النقاط التعريفية
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        buildPoint('حساب احتياجك اليومي من السعرات الحرارية.'),
                        buildPoint('تتبع وجباتك بسهولة ودقة.'),
                        buildPoint('تحسين عاداتك الغذائية بطريقة صحية.'),
                        buildPoint('تصميم مريح وبسيط لتجربة أفضل.'),
                      ],
                    ),
                    const SizedBox(height: 35),

                    // زر استمرار بخلفية بيضاء ونص أخضر
                    Align(
                      alignment: Alignment.center,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 40),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF388E3C),
                          elevation: 5,
                        ),
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            PageRouteBuilder(
                              transitionDuration: const Duration(milliseconds: 700),
                              pageBuilder: (context, animation, secondaryAnimation) =>
                                  FadeTransition(
                                opacity: animation,
                                child: FoodSelectionPage(
                                  userId: widget.userId,
                                  isAdmin: widget.isAdmin, // ✅ تمرير isAdmin
                                ),
                              ),
                            ),
                          );
                        },
                        child: const Text(
                          'استمرار',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // دالة لبناء النقاط (من اليمين لليسار)
  static Widget buildPoint(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        textDirection: TextDirection.rtl,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: Colors.lightGreenAccent, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                color: Colors.white70, // ✅ بديل for withOpacity
                fontSize: 16,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
