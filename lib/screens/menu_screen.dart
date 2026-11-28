
import 'package:material_ui/material_ui.dart';
import '../database/database_helper.dart';
import '../models/food_item.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  List<FoodItem> foodItems = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadFoodItems();
  }

  // Retrieve food items from SQLite.
  Future<void> loadFoodItems() async {
    final items = await DatabaseHelper.instance.getFoodItems();

    if (!mounted) return;

    setState(() {
      foodItems = items;
      isLoading = false;
    });
  }

  // Display a dialog to add or edit a food item.
  Future<void> showFoodDialog({FoodItem? item}) async {
    final nameController = TextEditingController(
      text: item?.name ?? '',
    );

    final priceController = TextEditingController(
      text: item?.price.toStringAsFixed(2) ?? '',
    );

    final result = await showDialog<FoodItem>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            item == null ? 'Add Food Item' : 'Edit Food Item',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Food Name',
                ),
              ),
              TextField(
                controller: priceController,
                keyboardType:
                    const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Price',
                  prefixText: '\$',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameController.text.trim();
                final price = double.tryParse(
                  priceController.text,
                );

                if (name.isEmpty ||
                    price == null ||
                    !price.isFinite ||
                    price <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Enter a valid food name and price',
                      ),
                    ),
                  );
                  return;
                }

                final food = FoodItem(
                  id: item?.id,
                  name: name,
                  price: price,
                );

                Navigator.pop(dialogContext, food);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    // Allow the closing dialog to finish using its controllers.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      nameController.dispose();
      priceController.dispose();
    });

    if (result == null || !mounted) return;

    if (item == null) {
      await DatabaseHelper.instance.addFoodItem(result);
    } else {
      await DatabaseHelper.instance.updateFoodItem(result);
    }

    await loadFoodItems();
  }

  // Confirm before deleting a food item.
  Future<void> deleteFoodItem(FoodItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Food Item'),
          content: Text(
            'Are you sure you want to delete ${item.name}?',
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
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      await DatabaseHelper.instance.deleteFoodItem(item.id!);
      await loadFoodItems();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WOW! Wings Menu'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : foodItems.isEmpty
              ? const Center(child: Text('No food items found'))
              : ListView.builder(
                  itemCount: foodItems.length,
                  itemBuilder: (context, index) {
                    final item = foodItems[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.restaurant,
                          color: Colors.red,
                        ),
                        title: Text(item.name),
                        subtitle: Text(
                          '\$${item.price.toStringAsFixed(2)}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () {
                                showFoodDialog(item: item);
                              },
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                              ),
                              onPressed: () {
                                deleteFoodItem(item);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showFoodDialog();
        },
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
