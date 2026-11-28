import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';
import '../models/order_plan.dart';
import 'create_order_screen.dart';

class OrderPlansScreen extends StatefulWidget {
  const OrderPlansScreen({super.key});

  @override
  State<OrderPlansScreen> createState() => _OrderPlansScreenState();
}

class _OrderPlansScreenState extends State<OrderPlansScreen> {
  List<OrderPlan> orderPlans = [];
  DateTime? searchDate;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadOrderPlans();
  }

  // Load all saved orders.
  Future<void> loadOrderPlans() async {
    final plans = await DatabaseHelper.instance.getOrderPlans();

    if (!mounted) return;

    setState(() {
      orderPlans = plans;
      searchDate = null;
      isLoading = false;
    });
  }

  // Search for orders by their date.
  Future<void> searchByDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: searchDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date == null || !mounted) return;

    final formattedDate = date.toIso8601String().split('T')[0];

    final plans = await DatabaseHelper.instance.getOrderPlansByDate(
      formattedDate,
    );

    if (!mounted) return;

    setState(() {
      searchDate = date;
      orderPlans = plans;
    });
  }

  // Display the food items in a selected order.
  Future<void> viewOrderDetails(OrderPlan plan) async {
    final items = await DatabaseHelper.instance.getOrderPlanItems(plan.id!);

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Order - ${plan.date}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...items.map((item) {
                  return ListTile(
                    title: Text(item.name),
                    trailing: Text('\$${item.price.toStringAsFixed(2)}'),
                  );
                }),
                const Divider(),
                Text('Budget: \$${plan.budget.toStringAsFixed(2)}'),
                Text(
                  'Total: \$${plan.totalCost.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  // Confirm before deleting an existing order plan.
  Future<void> deleteOrderPlan(OrderPlan plan) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Order Plan'),
          content: Text(
            'Are you sure you want to delete the order for ${plan.date}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      await DatabaseHelper.instance.deleteOrderPlan(plan.id!);
      await loadOrderPlans();
    }
  }

  Future<void> editOrderPlan(OrderPlan plan) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => CreateOrderScreen(existingPlan: plan),
      ),
    );

    if (updated == true && mounted) {
      await loadOrderPlans();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Plans')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: searchByDate,
                  child: const Text('Search by Date'),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: loadOrderPlans,
                  child: const Text('Show All'),
                ),
              ],
            ),
          ),

          if (searchDate != null)
            Text(
              'Results for: '
              '${searchDate!.toIso8601String().split('T')[0]}',
            ),

          const Divider(),

          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : orderPlans.isEmpty
                ? const Center(child: Text('No order plans found'))
                : ListView.builder(
                    itemCount: orderPlans.length,
                    itemBuilder: (context, index) {
                      final plan = orderPlans[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        child: ListTile(
                          leading: const Icon(
                            Icons.receipt_long,
                            color: Colors.red,
                          ),
                          title: Text(plan.date),
                          subtitle: Text(
                            'Budget: \$${plan.budget.toStringAsFixed(2)}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('\$${plan.totalCost.toStringAsFixed(2)}'),
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () {
                                  editOrderPlan(plan);
                                },
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () {
                                  deleteOrderPlan(plan);
                                },
                              ),
                            ],
                          ),
                          onTap: () {
                            viewOrderDetails(plan);
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
