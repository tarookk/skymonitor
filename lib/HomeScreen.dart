import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async';
import 'loginScreen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // متغيرات البيانات والتحكم
  List notifications = [];
  bool isLoading = true;
  
  // بيانات الرصد المباشر
  String planeType = "جاري الفحص...";
  String speed = "0";
  String altitude = "0";
  String direction = "N/A";
  String angle = "0°";
  String targetStatus = "Unknown"; // حالات: Friend, Enemy, Unknown

  // متغيرات الواجهة
  String headerStatus = "جاري الاتصال بالسيرفر...";
  Color headerColor = Colors.blue.shade900;

  // الرابط التجريبي (سيؤدي لظهور الشاشة الحمراء)
  final String apiUrl = "https://yourbackend.com/api/radar_data";

  @override
  void initState() {
    super.initState();
    fetchAllData();
  }

  // --- دالة تسجيل الخروج ---
  Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  // --- دالة تحديد الألوان بناءً على حالة الهدف ---
  Color getStatusColor(String status) {
    if (headerColor == Colors.red.shade800 && status == "Unknown") return Colors.red.shade800;
    switch (status) {
      case 'Friend': return Colors.green.shade700;
      case 'Enemy': return Colors.red.shade900;
      default: return Colors.orange.shade700;
    }
  }

  // --- دالة جلب البيانات مع المحاكاة ---
  Future<void> fetchAllData() async {
    if (!mounted) return;
    setState(() {
      isLoading = true;
      headerStatus = "جاري مسح المجال الجوي...";
      headerColor = Colors.blue.shade900; // يبدأ أزرق (جاري العمل)
    });

    // الانتظار لمدة 3 ثوانٍ للمحاكاة
    await Future.delayed(const Duration(seconds: 3));

    try {
      final response = await http.get(Uri.parse(apiUrl)).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          planeType = data['type'] ?? "F-16 Falcon";
          speed = data['speed'] ?? "1,200 km/h";
          altitude = data['altitude'] ?? "40,000 ft";
          targetStatus = data['status'] ?? "Friend"; 
          headerStatus = "تم رصد هدف نشط";
          headerColor = getStatusColor(targetStatus);
          
          notifications.insert(0, {
            "title": planeType,
            "body": "السرعة: $speed | الارتفاع: $altitude",
            "status": targetStatus,
            "time": DateTime.now().toString().substring(11, 16)
          });
          isLoading = false;
        });
      } else {
        _handleError("خطأ سيرفر: ${response.statusCode}");
      }
    } catch (e) {
      _handleError("الرابط غير صحيح أو السيرفر مغلق");
    }
  }

  void _handleError(String message) {
    if (mounted) {
      setState(() {
        headerStatus = message;
        headerColor = Colors.red.shade800; // تحول للأحمر عند الخطأ
        planeType = "فشل الرصد";
        targetStatus = "Unknown";
        isLoading = false;
      });
    }
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("تسجيل الخروج", textAlign: TextAlign.right),
        content: const Text("هل أنت متأكد من الخروج؟", textAlign: TextAlign.right),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("إلغاء")),
          ElevatedButton(
            onPressed: () { Navigator.pop(context); logout(); },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("خروج", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("نظام الرصد الذكي ", 
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
        centerTitle: true,
        backgroundColor: headerColor,
        elevation: 0,
        // أيقونة الخروج في جهة اليسار
        leading: IconButton(
          onPressed: _showLogoutDialog, 
          icon: const Icon(Icons.logout, color: Colors.white)
        ),
        // أيقونة الرادار في جهة اليمين
        actions: [
          IconButton(onPressed: fetchAllData, icon: const Icon(Icons.refresh, color: Colors.white)),
        ],
      ),
      body: Column(
        children: [
          _buildHeader(),
          _buildSectionTitle("بيانات الرصد المباشر"),
          _buildLiveStatsGrid(),
          _buildSectionTitle("سجل الإشعارات (History)"),
          Expanded(child: _buildHistoryList()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: headerColor,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: headerColor.withOpacity(0.3), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("الهدف الحالي", style: TextStyle(color: Colors.white70, fontSize: 12)),
                  Text(planeType, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                ],
              ),
              Icon(
                targetStatus == 'Enemy' ? Icons.dangerous : 
                targetStatus == 'Friend' ? Icons.verified : Icons.radar,
                color: Colors.white, size: 40
              ),
            ],
          ),
          const Divider(color: Colors.white24, height: 25),
          Text(headerStatus, style: const TextStyle(color: Colors.white, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildLiveStatsGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.count(
        shrinkWrap: true,
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 2.8,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildStatCard("السرعة", speed, Icons.speed, Colors.orange),
          _buildStatCard("الارتفاع", altitude, Icons.landscape, Colors.blue),
          _buildStatCard("الاتجاه", direction, Icons.explore, Colors.green),
          _buildStatCard("الزاوية", angle, Icons.architecture, Colors.purple),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 10, color: Colors.black54)),
              Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
    );
  }

  Widget _buildHistoryList() {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    if (notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 40, color: Colors.grey[300]),
            const Text("لا توجد سجلات رصد", style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }
    return ListView.builder(
      itemCount: notifications.length,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemBuilder: (context, index) {
        String status = notifications[index]['status'];
        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15), 
            side: BorderSide(color: Colors.grey[100]!)
          ),
          child: ListTile(
            leading: Icon(Icons.history, color: getStatusColor(status)),
            title: Text(notifications[index]['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: Text(notifications[index]['body'], style: const TextStyle(fontSize: 11)),
            trailing: Text(notifications[index]['time'] ?? "", style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ),
        );
      },
    );
  }
}