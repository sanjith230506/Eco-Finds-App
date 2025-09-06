import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// -------------------- PROVIDERS --------------------
class AuthProvider extends ChangeNotifier {
  String email = '';
  String password = '';
  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  void login(String e, String p) {
    email = e;
    password = p;
    _isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    notifyListeners();
  }
}

class Product {
  final String id;
  final String title;
  final String category;
  final double price;
  Product({required this.id, required this.title, required this.category, required this.price});
}

class ProductProvider extends ChangeNotifier {
  final List<Product> _products = [
    Product(id: '1', title: "Eco Bag", category: "Bags", price: 499),
    Product(id: '2', title: "Wooden Chair", category: "Furniture", price: 1299),
    Product(id: '3', title: "Glass Bottle", category: "Kitchen", price: 299),
    Product(id: '4', title: "Notebook", category: "Stationery", price: 99),
    Product(id: '5', title: "Eco Pen", category: "Stationery", price: 49),
  ];

  List<Product> get products => _products;

  List<Product> filterByCategory(String category) {
    if (category == "All") return _products;
    return _products.where((p) => p.category == category).toList();
  }

  List<Product> searchByKeyword(String keyword) {
    return _products.where((p) => p.title.toLowerCase().contains(keyword.toLowerCase())).toList();
  }
}

class CartProvider extends ChangeNotifier {
  final List<Product> _cart = [];
  List<Product> get cart => _cart;

  void addToCart(Product p) {
    _cart.add(p);
    notifyListeners();
  }

  void removeFromCart(Product p) {
    _cart.remove(p);
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }
}

class PurchaseProvider extends ChangeNotifier {
  final List<Product> _purchases = [];
  List<Product> get purchases => _purchases;

  void addPurchase(List<Product> products) {
    _purchases.addAll(products);
    notifyListeners();
  }
}

/// -------------------- APP ENTRY --------------------
void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => PurchaseProvider()),
      ],
      child: const EcoFindsApp(),
    ),
  );
}

class EcoFindsApp extends StatelessWidget {
  const EcoFindsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EcoFinds',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.grey[100],

      ),
      home: const LoginScreen(),
      routes: {
        '/dashboard': (_) => const DashboardScreen(),
        '/products': (_) => const ProductListScreen(),
        '/cart': (_) => const CartScreen(),
        '/previous-purchases': (_) => const PreviousPurchasesScreen(),
        '/upload-product': (_) => const UploadProductScreen(),
      },
    );
  }
}

/// -------------------- LOGIN SCREEN --------------------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool showPassword = false;

  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 100),
          child: FadeTransition(
            opacity: _animation,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                    child: Text(
                  "EcoFinds",
                  style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.green),
                )),
                const SizedBox(height: 50),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: "Email",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    prefixIcon: const Icon(Icons.email),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: passwordController,
                  obscureText: !showPassword,
                  decoration: InputDecoration(
                    labelText: "Password",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    prefixIcon: const Icon(Icons.lock),
                    filled: true,
                    fillColor: Colors.white,
                    suffixIcon: IconButton(
                      icon: Icon(showPassword ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => showPassword = !showPassword),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                ElevatedButton(
                  onPressed: () {
                    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Enter both email and password")),
                      );
                      return;
                    }
                    auth.login(emailController.text, passwordController.text);
                    Navigator.pushReplacementNamed(context, '/dashboard');
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    backgroundColor: Colors.green,
                  ),
                  child: const Text("Login", style: TextStyle(fontSize: 20)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// -------------------- DASHBOARD SCREEN --------------------
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final productProvider = Provider.of<ProductProvider>(context);

    // Featured products (first 2 products)
    final featuredProducts = productProvider.products.take(2).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("EcoFinds Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              auth.logout();
              Navigator.pushReplacementNamed(context, '/');
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Featured Products", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SizedBox(
              height: 220,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: featuredProducts.length,
                itemBuilder: (_, i) {
                  final product = featuredProducts[i];
                  return GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (_, __, ___) => ProductDetailScreen(product: product),
                        transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
                      ),
                    ),
                    child: Container(
                      width: 160,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [Colors.green[300]!, Colors.green[500]!], begin: Alignment.topLeft, end: Alignment.bottomRight),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6, offset: const Offset(0, 3))],
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white54,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Center(child: Icon(Icons.image, size: 50, color: Colors.white)),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(product.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text("₹${product.price}", style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            buildDashboardCard(context, "Browse Products", Icons.shopping_bag, Colors.green, '/products'),
            buildDashboardCard(context, "Upload Product", Icons.upload_file, Colors.orange, '/upload-product'),
            buildDashboardCard(context, "Cart", Icons.shopping_cart, Colors.blue, '/cart'),
            buildDashboardCard(context, "Previous Purchases", Icons.history, Colors.purple, '/previous-purchases'),
          ],
        ),
      ),
    );
  }

  Widget buildDashboardCard(BuildContext context, String label, IconData icon, Color color, String route) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 600),
          builder: (context, value, child) => Opacity(
            opacity: value,
            child: Transform.translate(offset: Offset(0, 50 * (1 - value)), child: child),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [color, color], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6, offset: const Offset(0, 3))],
            ),
            child: Row(
              children: [
                Icon(icon, size: 40, color: Colors.white),
                const SizedBox(width: 20),
                Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// -------------------- UPLOAD PRODUCT SCREEN --------------------
class UploadProductScreen extends StatefulWidget {
  const UploadProductScreen({super.key});

  @override
  State<UploadProductScreen> createState() => _UploadProductScreenState();
}

class _UploadProductScreenState extends State<UploadProductScreen> {
  final titleController = TextEditingController();
  final categoryController = TextEditingController();
  final priceController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Upload Product")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: "Product Title",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: categoryController,
              decoration: InputDecoration(
                labelText: "Category",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Price",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isEmpty || categoryController.text.isEmpty || priceController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please fill all fields")),
                  );
                  return;
                }
                productProvider.products.add(Product(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  title: titleController.text,
                  category: categoryController.text,
                  price: double.parse(priceController.text),
                ));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Product uploaded successfully")),
                );
                titleController.clear();
                categoryController.clear();
                priceController.clear();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text("Upload", style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}

/// -------------------- PRODUCT LIST SCREEN --------------------
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});
  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  String selectedCategory = "All";
  String keyword = "";

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context);
    final filtered = productProvider.products
        .where((p) => (selectedCategory == "All" || p.category == selectedCategory) && p.title.toLowerCase().contains(keyword.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Products")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search products...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onChanged: (val) => setState(() => keyword = val),
            ),
          ),
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: ["All", "Bags", "Furniture", "Kitchen", "Stationery"]
                  .map((cat) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: selectedCategory == cat,
                          onSelected: (_) => setState(() => selectedCategory = cat),
                          selectedColor: Colors.green[400],
                          backgroundColor: Colors.grey[300],
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: filtered.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.7,
              ),
              itemBuilder: (_, i) {
                final product = filtered[i];
                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (_, __, ___) => ProductDetailScreen(product: product),
                      transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [Colors.green[200]!, Colors.green[400]!], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6, offset: const Offset(0, 3))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white54,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Center(child: Icon(Icons.image, size: 50, color: Colors.white)),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(product.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text("₹${product.price}", style: const TextStyle(fontWeight: FontWeight.bold)),
                        ElevatedButton(
                          onPressed: () => cartProvider.addToCart(product),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                          child: const Text("Add to Cart"),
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
    );
  }
}

/// -------------------- PRODUCT DETAIL SCREEN --------------------
class ProductDetailScreen extends StatelessWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text(product.title)),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Hero(
                tag: product.id,
                child: Container(
                  height: 250,
                  decoration: BoxDecoration(color: Colors.green[200], borderRadius: BorderRadius.circular(20)),
                  child: const Center(child: Icon(Icons.image, size: 100, color: Colors.white)),
                ),
              ),
              const SizedBox(height: 16),
              Text(product.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text("Category: ${product.category}", style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              Text("Price: ₹${product.price}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => cartProvider.addToCart(product),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                child: const Text("Add to Cart", style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// -------------------- CART SCREEN --------------------
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final purchaseProvider = Provider.of<PurchaseProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Cart")),
      body: cartProvider.cart.isEmpty
          ? const Center(child: Text("Cart is empty"))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cartProvider.cart.length,
                    itemBuilder: (_, i) {
                      final product = cartProvider.cart[i];
                      return ListTile(
                        title: Text(product.title),
                        subtitle: Text("₹${product.price}"),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => cartProvider.removeFromCart(product),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: ElevatedButton(
                    onPressed: () {
                      purchaseProvider.addPurchase(cartProvider.cart);
                      cartProvider.clearCart();
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text("Success"),
                          content: const Text("Your purchase was successful!"),
                          actions: [
                            ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))
                          ],
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text("Checkout", style: TextStyle(fontSize: 18)),
                  ),
                ),
              ],
            ),
    );
  }
}

/// -------------------- PREVIOUS PURCHASES --------------------
class PreviousPurchasesScreen extends StatelessWidget {
  const PreviousPurchasesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final purchases = Provider.of<PurchaseProvider>(context).purchases;
    return Scaffold(
      appBar: AppBar(title: const Text("Previous Purchases")),
      body: purchases.isEmpty
          ? const Center(child: Text("No purchases yet"))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: purchases.length,
              itemBuilder: (_, i) {
                final product = purchases[i];
                return Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    title: Text(product.title),
                    subtitle: Text("₹${product.price}"),
                  ),
                );
              },
            ),
    );
  }
}
