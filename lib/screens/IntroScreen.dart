import 'package:camaerapp_project/HomeScreen.dart';
import 'package:camaerapp_project/loginScreen.dart';
import 'package:flutter/material.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({Key? key}) : super(key: key);

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  
  @override
  void didChangeDependencies() {
    // 1. حل مشكلة تأخير الصورة: تحميل الصورة مسبقاً في الذاكرة
    precacheImage(const AssetImage('lib/images/borg_morakaba.jpg'), context);
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // لون خلفية أسود يظهر في الأجزاء من الثانية قبل تحميل الصورة
      backgroundColor: Colors.black, 
      body: Stack(
        children: [
          // 2. الخلفية - صورة كاملة
          Positioned.fill(
            child: Image.asset(
              'lib/images/borg_morakaba.jpg',
              fit: BoxFit.cover,
            ),
          ),

          // 3. طبقة تدرج تظليل (Gradient Overlay) لضمان وضوح النصوص
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.9), // تظليل قوي في الأسفل
                    Colors.black.withOpacity(0.4),
                    Colors.transparent,           // شفاف في الأعلى
                  ],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),
          ),

          // 4. المحتوى الرئيسي
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
              child: Column(
                children: [
                  // دفع كل المحتوى للأسفل
                  const Spacer(), 

                  // نصوص الأنيميشن (المصححة)
                  TweenAnimationBuilder<double>(
                    duration: const Duration(seconds: 2),
                    tween: Tween(begin: 0.0, end: 1.0),
                    curve: Curves.easeOut,
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value.clamp(0.0, 1.0), // حماية من الـ AssertionError
                        child: Transform.translate(
                          offset: Offset(0, 30 * (1 - value)), // حركة انسيابية من الأسفل
                          child: child,
                        ),
                      );
                    },
                    child: const Text(
                      'سجل نقطة المراقبة الجويه',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                            blurRadius: 10,
                            color: Colors.black,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // زر البداية المطور
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const HomeScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        foregroundColor: Colors.white,
                        elevation: 8,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "ابدأ الآن",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 12),
                          Icon(
                            Icons.chevron_right,
                            color: Colors.amber,
                            size: 35,
                          ),
                        ],
                      ),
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