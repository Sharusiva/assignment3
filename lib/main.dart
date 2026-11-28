import 'package:material_ui/material_ui.dart';

import 'database/database_helper.dart';
import 'screens/menu_screen.dart';
import 'screens/create_order_screen.dart';
import 'screens/order_plans_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await DatabaseHelper
      .instance
      .database; // Ensure the database is initialized before running the app.

  runApp(const WowWingsApp());
}

class WowWingsApp extends StatelessWidget {
  const WowWingsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WOW! Wings',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.red,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WOW! Wings'), centerTitle: true),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/wow_wings_logo.png', width: 180, height: 180),
            const SizedBox(height: 15),
            const Text(
              'Welcome to WOW! Wings',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text('Plan your meals within your budget'),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateOrderScreen(),
                  ),
                );
              },
              child: const Text('Create Order'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const OrderPlansScreen(),
                  ),
                );
              },
              child: const Text('View Order Plans'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MenuScreen()),
                );
              },
              child: const Text('Manage Menu'),
            ),
          ],
        ),
      ),
    );
  }
}
