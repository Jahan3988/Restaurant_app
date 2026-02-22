import 'package:flutter/material.dart';

void main() {
  runApp(const RestaurantApp());
}

// ================= MAIN APP =================
class RestaurantApp extends StatelessWidget {
  const RestaurantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Restaurant App',
      theme: ThemeData(
        primaryColor: const Color(0xFFEF6C00),
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      ),
      home: const HomeScreen(),
    );
  }
}

// ================= ANIMATED BACKGROUND =================
class AnimatedGradientBackground extends StatefulWidget {
  final Widget child;

  const AnimatedGradientBackground({super.key, required this.child});

  @override
  State<AnimatedGradientBackground> createState() =>
      _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState
    extends State<AnimatedGradientBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1 + _controller.value * 2, -1),
              end: Alignment(1 - _controller.value * 2, 1),
              colors: const [
                Colors.deepPurple,
                Colors.blue,
                Colors.orange,
                Colors.red,
              ],
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}

// ================= MODELS =================
class Dish {
  String name;
  String price;
  String description;
  String category;
  String? image;
  double rating;
  String time;

  Dish({
    required this.name,
    required this.price,
    required this.description,
    required this.category,
    this.image,
    required this.rating,
    required this.time,
  });
}

class Order {
  final String customerName;
  final DateTime dateTime;
  final List<Dish> items;

  Order({required this.customerName, required this.dateTime, required this.items});
}

// ================= HOME SCREEN =================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = "All";

  List<Dish> dishes = [
    Dish(
      name: "Burger",
      price: "\$5",
      description: "Juicy grilled burger.",
      category: "Meals",
      image: "assets/images/burger.jpg",
      rating: 4.5,
      time: "15 min",
    ),
    Dish(
      name: "Pizza",
      price: "\$8",
      description: "Cheesy pizza.",
      category: "Meals",
      image: "assets/images/pizza.jpg",
      rating: 4.8,
      time: "20 min",
    ),
    Dish(
      name: "Ice Cream",
      price: "\$3",
      description: "Sweet dessert.",
      category: "Desserts",
      image: "assets/images/ice-cream.jpg",
      rating: 4.7,
      time: "5 min",
    ),
    Dish(
      name: "Steak",
      price: "\$12",
      description: "Grilled steak.",
      category: "Meals",
      image: "assets/images/steak.jpg",
      rating: 4.7,
      time: "25 min",
    ),
    Dish(
      name: "Soup",
      price: "\$6",
      description: "Chicken Soup.",
      category: "Meals",
      image: "assets/images/soup.jpg",
      rating: 5.0,
      time: "20 min",
    ),
  ];

  List<Dish> cart = [];
  List<Order> orders = [];

  @override
  Widget build(BuildContext context) {
    final filteredDishes = selectedCategory == "All"
        ? dishes
        : dishes.where((d) => d.category == selectedCategory).toList();

    return AnimatedGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.black.withOpacity(0.4),
          elevation: 0,
          title: const Text("Jahan Restaurant"),
          actions: [
            IconButton(
              icon: const Icon(Icons.shopping_cart),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => CartScreen(cart: cart, onOrderPlaced: (order){
                        orders.add(order);
                      })),
                );
                setState(() {});
              },
            ),
            IconButton(
              icon: const Icon(Icons.report),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ReportScreen(orders: orders)),
                );
              },
            )
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.orange,
          child: const Icon(Icons.add),
          onPressed: () async {
            final newDish = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddEditDishScreen()),
            );
            if (newDish != null) {
              setState(() {
                dishes.add(newDish);
              });
            }
          },
        ),
        body: Column(
          children: [
            const SizedBox(height: 10),
            // CATEGORY FILTER
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: ["All", "Meals", "Desserts"]
                    .map((cat) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: ChoiceChip(
                    selectedColor: Colors.orange,
                    label: Text(cat),
                    selected: selectedCategory == cat,
                    onSelected: (_) =>
                        setState(() => selectedCategory = cat),
                  ),
                ))
                    .toList(),
              ),
            ),
            // DISH LIST
            Expanded(
              child: ListView.builder(
                itemCount: filteredDishes.length,
                itemBuilder: (context, index) {
                  final dish = filteredDishes[index];
                  return Card(
                    margin: const EdgeInsets.all(12),
                    color: Colors.white.withOpacity(0.9),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: ListTile(
                      leading: dish.image != null
                          ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          dish.image!,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),
                      )
                          : null,
                      title: Text(
                        dish.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text("${dish.price} • ${dish.time}"),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => DishDetailScreen(dish: dish)),
                        );
                      },
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.shopping_cart_outlined),
                            onPressed: () {
                              setState(() {
                                cart.add(dish);
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("${dish.name} added to cart")),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => AddEditDishScreen(dish: dish)),
                              );
                              setState(() {});
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              setState(() {
                                dishes.remove(dish);
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= CART SCREEN =================
class CartScreen extends StatefulWidget {
  final List<Dish> cart;
  final Function(Order) onOrderPlaced;

  const CartScreen({super.key, required this.cart, required this.onOrderPlaced});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    return AnimatedGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.black.withOpacity(0.4),
          title: const Text("Your Order"),
        ),
        body: widget.cart.isEmpty
            ? const Center(
            child: Text("No items ordered", style: TextStyle(color: Colors.white)))
            : ListView.builder(
          itemCount: widget.cart.length,
          itemBuilder: (context, index) {
            final dish = widget.cart[index];
            return ListTile(
              leading: dish.image != null
                  ? Image.asset(dish.image!, width: 50, fit: BoxFit.cover)
                  : null,
              title: Text(dish.name, style: const TextStyle(color: Colors.white)),
              subtitle: Text(dish.price, style: const TextStyle(color: Colors.white)),
              trailing: IconButton(
                icon: const Icon(Icons.cancel, color: Colors.red),
                onPressed: () {
                  setState(() {
                    widget.cart.removeAt(index);
                  });
                },
              ),
            );
          },
        ),
        bottomNavigationBar: widget.cart.isEmpty
            ? null
            : Padding(
          padding: const EdgeInsets.all(10),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () {
              // Prompt for name
              showDialog(
                context: context,
                builder: (context) {
                  TextEditingController nameController = TextEditingController();
                  return AlertDialog(
                    title: const Text("Customer Name"),
                    content: TextField(
                      controller: nameController,
                      decoration: const InputDecoration(hintText: "Enter name"),
                    ),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Cancel")),
                      TextButton(
                          onPressed: () {
                            final newOrder = Order(
                                customerName: nameController.text.isEmpty
                                    ? "Anonymous"
                                    : nameController.text,
                                dateTime: DateTime.now(),
                                items: List.from(widget.cart));
                            widget.onOrderPlaced(newOrder);
                            widget.cart.clear();
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Order Confirmed!")),
                            );
                            setState(() {});
                          },
                          child: const Text("Confirm")),
                    ],
                  );
                },
              );
            },
            child: const Text("Confirm Order"),
          ),
        ),
      ),
    );
  }
}

// ================= ADD / EDIT DISH =================
class AddEditDishScreen extends StatefulWidget {
  final Dish? dish;
  const AddEditDishScreen({super.key, this.dish});

  @override
  State<AddEditDishScreen> createState() => _AddEditDishScreenState();
}

class _AddEditDishScreenState extends State<AddEditDishScreen> {
  late TextEditingController nameController;
  late TextEditingController priceController;
  late TextEditingController descController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.dish?.name ?? "");
    priceController = TextEditingController(text: widget.dish?.price ?? "");
    descController = TextEditingController(text: widget.dish?.description ?? "");
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.black.withOpacity(0.4),
          title: Text(widget.dish == null ? "Add Dish" : "Edit Dish"),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: "Name")),
              TextField(controller: priceController, decoration: const InputDecoration(labelText: "Price")),
              TextField(controller: descController, decoration: const InputDecoration(labelText: "Description")),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (widget.dish == null) {
                    Navigator.pop(
                        context,
                        Dish(
                          name: nameController.text,
                          price: priceController.text,
                          description: descController.text,
                          category: "Meals",
                          image: "assets/images/burger.jpg",
                          rating: 4.0,
                          time: "15 min",
                        ));
                  } else {
                    widget.dish!.name = nameController.text;
                    widget.dish!.price = priceController.text;
                    widget.dish!.description = descController.text;
                    Navigator.pop(context, widget.dish);
                  }
                },
                child: const Text("Save"),
              )
            ],
          ),
        ),
      ),
    );
  }
}

// ================= DISH DETAIL SCREEN =================
class DishDetailScreen extends StatelessWidget {
  final Dish dish;
  const DishDetailScreen({super.key, required this.dish});

  @override
  Widget build(BuildContext context) {
    return AnimatedGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.black.withOpacity(0.4),
          title: Text(dish.name),
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (dish.image != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(dish.image!, width: double.infinity, height: 200, fit: BoxFit.cover),
                ),
              const SizedBox(height: 20),
              Text(dish.name,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 10),
              Text(dish.description, style: const TextStyle(color: Colors.white)),
              const SizedBox(height: 10),
              Text("Price: ${dish.price}", style: const TextStyle(color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}

// ================= REPORT SCREEN =================
class ReportScreen extends StatelessWidget {
  final List<Order> orders;
  const ReportScreen({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Orders Report")),
      body: orders.isEmpty
          ? const Center(child: Text("No orders yet"))
          : ListView.builder(
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              title: Text(order.customerName),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Date: ${order.dateTime}"),
                  ...order.items.map((dish) => Text("${dish.name} (${dish.category})")),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
