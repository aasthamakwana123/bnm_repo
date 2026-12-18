
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_gate.dart';
import 'auth_service.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_PUBLISHABLE_KEY']!,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shoe Store',
      theme: ThemeData(
        fontFamily: 'Georgia',
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const AuthGate(),
    );
  }
}

class ShoeHomePage extends StatefulWidget {
  const ShoeHomePage({super.key});

  @override
  State<ShoeHomePage> createState() => _ShoeHomePageState();
}

class _ShoeHomePageState extends State<ShoeHomePage> {
  String selectedCategory = 'All';
  String searchText = '';

  bool isLoading = true;
  bool isConnected = false;

  List<Map<String, dynamic>> products = [];
  final Set<int> favourites = {};

  // YOUR SHOE IMAGE PATHS
  final Map<String, String> shoeImages = {
    'nike shoes': 'assets/shoe_img1.jpg',
    'nike kyrie': 'assets/shoe_img2.jpg',
  };

  // YOUR CARD COLORS
  final List<Color> cardColors = [
    const Color(0xFFE49A24),
    const Color(0xFF789B4F),
  ];

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  
Future<void> fetchProducts() async {
  try {
    setState(() {
      isLoading = true;
    });

    final response = await http.get(
      Uri.parse('http://192.168.1.184:8000/products'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      setState(() {
        products = data.map((item) {
          return {
            'id': item['id'],
            'name': item['name'],
            'subtitle': item['subtitle'] ?? '',
            'price': double.parse(item['price'].toString()),
            'category': item['category'],
          };
        }).toList();

        isLoading = false;
        isConnected = true;
      });
    } else {
      throw Exception('Failed to load products');
    }
  } catch (e) {
    debugPrint('Error fetching products: $e');

    setState(() {
      isLoading = false;
      isConnected = false;
    });
  }
}

  List<Map<String, dynamic>> get filteredProducts {
    return products.where((product) {
      final name = (product['name'] ?? '').toString().toLowerCase();

      final matchesCategory =
          selectedCategory == 'All' ||
          product['category'] == selectedCategory;

      final matchesSearch = name.contains(searchText.toLowerCase());

      return matchesCategory && matchesSearch;
    }).toList();
  }

  Future<void> logoutUser() async {
    try {
      await AuthService.signOut();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $error')),
      );
    }
  }

  Widget buildWelcomeSection() {
    return Container(
      height: 255,
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(15, 15, 15, 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFB1D1D7),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                height: 42,
                width: 55,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFF2376A5),
                    width: 3,
                  ),
                ),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Menu opened')),
                    );
                  },
                  icon: const Icon(
                    Icons.menu,
                    size: 27,
                  ),
                ),
              ),

              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'logout') {
                    logoutUser();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem<String>(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout, size: 20, color: Colors.black87),
                        SizedBox(width: 10),
                        Text('Logout'),
                      ],
                    ),
                  ),
                ],
                child: const CircleAvatar(
                  radius: 23,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.person,
                    size: 30,
                    color: Colors.black54,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 45),

          const Text(
            'Morning michel',
            style: TextStyle(
              fontSize: 29,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),

          const Text(
            'Experience fashion with our shoe lineup',
            style: TextStyle(
              fontSize: 13,
              color: Colors.black87,
            ),
          ),

          const Spacer(),

          Container(
            height: 43,
            decoration: BoxDecoration(
              color: const Color(0xFFE8E8E8),
              borderRadius: BorderRadius.circular(30),
            ),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
              decoration: const InputDecoration(
                hintText: 'Search',
                prefixIcon: null,
                suffixIcon: Icon(Icons.search, size: 25),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCategoryButtons() {
    final categories = ['All', 'Running', 'Lifestyle'];

    return Row(
      children: categories.map((category) {
        final selected = selectedCategory == category;

        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                selectedCategory = category;
              });
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 31,
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFFBDA9D9)
                    : const Color(0xFFC9B9E2),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Center(
                child: Text(
                  category,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget buildProductCard(
    Map<String, dynamic> product,
    int index,
  ) {
    final productName =
        (product['name'] ?? '').toString();

    final imagePath =
        shoeImages[productName.toLowerCase()] ?? '';

    final productId = product['id'] as int;
    final isFavourite = favourites.contains(productId);

    final cardColor = cardColors[index % cardColors.length];

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // SHOE IMAGE
          Expanded(
            flex: 6,
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(7, 7, 7, 0),
              color: Colors.white.withOpacity(0.15),
              child: imagePath.isNotEmpty
                  ? Image.asset(
                      imagePath,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.image_not_supported,
                          size: 40,
                        );
                      },
                    )
                  : const Icon(
                      Icons.image_not_supported,
                      size: 40,
                    ),
            ),
          ),

          // PRODUCT DETAILS
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    productName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                    Text(
    product['subtitle']?.toString() ?? '',
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(
      color: Colors.white,
      fontSize: 12,
    ),
  ),

                  const Spacer(),

                  Row(
  children: [
    IconButton(
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(
        minWidth: 25,
        minHeight: 25,
      ),
      onPressed: () {
        setState(() {
          if (isFavourite) {
            favourites.remove(productId);
          } else {
            favourites.add(productId);
          }
        });
      },
      icon: Icon(
        isFavourite ? Icons.favorite : Icons.favorite_border,
        color: Colors.black,
        size: 17,
      ),
    ),

    Expanded(
      child: Text(
        '\$${product['price']}',
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
        ),
      ),
    ),

    IconButton(
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(
        minWidth: 25,
        minHeight: 25,
      ),
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$productName added to cart'),
          ),
        );
      },
      icon: const Icon(
        Icons.shopping_cart,
        color: Colors.black,
        size: 17,
      ),
    ),
  ],
),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildProducts() {
    if (isLoading) {
      return const Expanded(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final items = filteredProducts;

    if (items.isEmpty) {
      return const Expanded(
        child: Center(child: Text('No products found')),
      );
    }

    return Expanded(
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(15, 15, 15, 20),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 9,
          mainAxisSpacing: 12,
          childAspectRatio: 0.62,
        ),
        itemBuilder: (context, index) {
          return buildProductCard(items[index], index);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
  return Scaffold(
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildWelcomeSection(),

          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 15, 15),
            child: Text(
              'New Collection:',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                fontFamily: 'Arial',
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: buildCategoryButtons(),
          ),

          const SizedBox(height: 12),

          Expanded(
            child: buildProducts(),
          ),
        ],
      ),
    ),
  );
}
}