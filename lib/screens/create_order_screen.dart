import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';
import '../models/food_item.dart';
import '../models/order_plan.dart';

class CreateOrderScreen extends StatefulWidget {
  final OrderPlan? existingPlan;

  const CreateOrderScreen({super.key, this.existingPlan});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final TextEditingController budgetController = TextEditingController();

  List<FoodItem> foodItems = [];
  List<FoodItem> selectedItems = [];

  DateTime selectedDate = DateTime.now();

  double totalCost = 0.0;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    if (widget.existingPlan != null) {
      budgetController.text = widget.existingPlan!.budget.toStringAsFixed(2);
      selectedDate = DateTime.parse(widget.existingPlan!.date);
    }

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

    List<FoodItem> restoredItems = [];

    if (widget.existingPlan != null) {
      final savedItems = await DatabaseHelper.instance.getOrderPlanItems(
        widget.existingPlan!.id!,
      );

      for (final savedItem in savedItems) {
        final index = items.indexWhere(
          (item) =>
              item.name == savedItem.name &&
              item.price == savedItem.price &&
              !restoredItems.contains(item),
        );

        if (index != -1) {
          restoredItems.add(items[index]);
        } else {
          items.add(savedItem);
          restoredItems.add(savedItem);
        }
      }
    }

    if (!mounted) return;

    setState(() {
      foodItems = items;
      selectedItems = restoredItems;

      totalCost = restoredItems.fold(0.0, (total, item) => total + item.price);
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
    setState(() {});
  }

  // Validate and save the selected order.
  Future<void> saveOrder() async {
    final budget = double.tryParse(budgetController.text);

    if (budget == null || !budget.isFinite || budget <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid budget')),
      );
      return;
    }

    if (selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one food item')),
      );
      return;
    }

    if ((totalCost * 100).round() > (budget * 100).round()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order exceeds your budget')),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    final plan = OrderPlan(
      id: widget.existingPlan?.id,
      date: selectedDate.toIso8601String().split('T')[0],
      budget: budget,
      totalCost: totalCost,
    );

    try {
      if (widget.existingPlan == null) {
        await DatabaseHelper.instance.saveOrderPlan(
          plan,
          List<FoodItem>.of(selectedItems),
        );
      } else {
        final updatedRows = await DatabaseHelper.instance.updateOrderPlan(
          plan,
          List<FoodItem>.of(selectedItems),
        );

        if (updatedRows == 0) {
          throw StateError('Order plan not found');
        }
      }

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Order saved successfully')));

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Failed to save order')));
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existingPlan == null ? 'Create Order' : 'Edit Order',
        ),
      ),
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
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: totalCost > (double.tryParse(budgetController.text) ?? 0)
                    ? Colors.red
                    : Colors.black,
              ),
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
                onPressed: isSaving ? null : saveOrder,
                child: Text(
                  isSaving
                      ? 'Saving...'
                      : widget.existingPlan == null
                      ? 'Save Order'
                      : 'Update Order',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
