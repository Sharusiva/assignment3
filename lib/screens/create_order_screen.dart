import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';
import '../models/food_item.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final TextEditingController budgetController = TextEditingController();

  List<FoodItem> foodItems = [];
  List<FoodItem> selectedItems = [];

  DateTime selectedDate = DateTime.now();

  double totalCost = 0.0;

  @override
  void initState() {
    super.initState();
    loadFoodItems();
  }

  @override
  void dispose() {
    budgetController.dispose();
    super.dispose();
  }

  // Load food items from the database.
  Future<void> loadFoodItems() async {
    final items = await DatabaseHelper.instance.getFoodItems();

    if (!mounted) return;

    setState(() {
      foodItems = items;
    });
  }

  // Allow the user to select a date.
  Future<void> pickDate() async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date != null && mounted) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  // Add or remove food items without exceeding the budget.
  void selectFoodItem(FoodItem item) {
    if (selectedItems.contains(item)) {
      setState(() {
        selectedItems.remove(item);
        totalCost -= item.price;
      });
      return;
    }

    final double? budget = double.tryParse(budgetController.text);

    if (budget == null || !budget.isFinite || budget <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid budget')),
      );
      return;
    }

    if (((totalCost + item.price) * 100).round() > (budget * 100).round()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This item exceeds your budget')),
      );
      return;
    }

    setState(() {
      selectedItems.add(item);
      totalCost += item.price;
    });
  }

  // Reset the selection if the new budget is insufficient.
  void updateBudget(String value) {
    final double? budget = double.tryParse(value);

    if (budget == null ||
        !budget.isFinite ||
        budget <= 0 ||
        (totalCost * 100).round() > (budget * 100).round()) {
      setState(() {
        selectedItems.clear();
        totalCost = 0.0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Order')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: budgetController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Daily Budget',
                prefixText: '\$',
                border: OutlineInputBorder(),
              ),
              onChanged: updateBudget,
            ),

            const SizedBox(height: 15),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Date: ${selectedDate.day}/'
                  '${selectedDate.month}/'
                  '${selectedDate.year}',
                ),
                ElevatedButton(
                  onPressed: pickDate,
                  child: const Text('Select Date'),
                ),
              ],
            ),

            const Divider(),

            Text(
              'Total Cost: \$${totalCost.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: foodItems.length,
                itemBuilder: (context, index) {
                  final item = foodItems[index];

                  return CheckboxListTile(
                    title: Text(item.name),
                    subtitle: Text('\$${item.price.toStringAsFixed(2)}'),
                    value: selectedItems.contains(item),
                    onChanged: (value) {
                      selectFoodItem(item);
                    },
                  );
                },
              ),
            ),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: null,
                child: const Text('Save Order'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
