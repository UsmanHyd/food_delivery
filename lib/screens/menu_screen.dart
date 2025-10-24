import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'cart_screen.dart';
import '../services/cart_service.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  // Comprehensive Omani Menu for all restaurants
  static const List<Map<String, dynamic>> omaniMenu = [
    // APPETIZERS & STARTERS
    {
      'name': 'Omani Samosas',
      'price': 2.500,
      'category': 'Appetizers',
      'description':
          'Crispy triangular pastries filled with spiced meat and vegetables',
    },
    {
      'name': 'Fattoush Salad',
      'price': 3.000,
      'category': 'Appetizers',
      'description': 'Fresh mixed greens with crispy bread and tangy dressing',
    },
    {
      'name': 'Hummus Bil Tahini',
      'price': 2.000,
      'category': 'Appetizers',
      'description': 'Creamy chickpea dip with tahini and olive oil',
    },
    {
      'name': 'Mutabal',
      'price': 2.500,
      'category': 'Appetizers',
      'description': 'Smoky eggplant dip with tahini and lemon',
    },
    {
      'name': 'Kibbeh',
      'price': 4.000,
      'category': 'Appetizers',
      'description': 'Fried bulgur and meat croquettes with pine nuts',
    },
    {
      'name': 'Falafel',
      'price': 3.500,
      'category': 'Appetizers',
      'description': 'Crispy chickpea fritters served with tahini sauce',
    },
    {
      'name': 'Stuffed Grape Leaves',
      'price': 3.000,
      'category': 'Appetizers',
      'description': 'Rice and herbs wrapped in grape leaves',
    },

    // MAIN COURSE - RICE DISHES
    {
      'name': 'Chicken Mandi',
      'price': 8.500,
      'category': 'Main Course',
      'description': 'Traditional Omani spiced rice with tender chicken',
    },
    {
      'name': 'Lamb Kabsa',
      'price': 12.000,
      'category': 'Main Course',
      'description': 'Aromatic basmati rice with spiced lamb and vegetables',
    },
    {
      'name': 'Fish Machboos',
      'price': 9.000,
      'category': 'Main Course',
      'description': 'Fresh fish with seasoned rice and traditional spices',
    },
    {
      'name': 'Chicken Biryani',
      'price': 7.500,
      'category': 'Main Course',
      'description': 'Fragrant basmati rice with marinated chicken',
    },
    {
      'name': 'Mutton Mandi',
      'price': 11.000,
      'category': 'Main Course',
      'description': 'Slow-cooked mutton with aromatic rice',
    },
    {
      'name': 'Prawns Kabsa',
      'price': 10.000,
      'category': 'Main Course',
      'description': 'Spiced rice with fresh prawns and vegetables',
    },

    // MAIN COURSE - GRILLED & MEAT
    {
      'name': 'Mixed Grill Platter',
      'price': 15.000,
      'category': 'Main Course',
      'description': 'Assorted grilled meats with rice and salad',
    },
    {
      'name': 'Lamb Chops',
      'price': 14.000,
      'category': 'Main Course',
      'description': 'Grilled lamb chops with Omani spices',
    },
    {
      'name': 'Chicken Tikka',
      'price': 8.000,
      'category': 'Main Course',
      'description': 'Marinated chicken pieces grilled to perfection',
    },
    {
      'name': 'Beef Kebab',
      'price': 9.500,
      'category': 'Main Course',
      'description': 'Spiced ground beef skewers with herbs',
    },
    {
      'name': 'Fish Grilled',
      'price': 11.000,
      'category': 'Main Course',
      'description': 'Fresh fish grilled with Omani spices',
    },

    // TRADITIONAL OMANI DISHES
    {
      'name': 'Harees',
      'price': 6.000,
      'category': 'Traditional',
      'description': 'Creamy wheat and meat porridge - Ramadan special',
    },
    {
      'name': 'Shuwa',
      'price': 13.000,
      'category': 'Traditional',
      'description': 'Slow-cooked lamb wrapped in banana leaves',
    },
    {
      'name': 'Majboos',
      'price': 8.500,
      'category': 'Traditional',
      'description': 'Traditional Omani rice with meat and vegetables',
    },
    {
      'name': 'Madrouba',
      'price': 5.500,
      'category': 'Traditional',
      'description': 'Omani rice porridge with chicken and spices',
    },
    {
      'name': 'Qabuli',
      'price': 9.000,
      'category': 'Traditional',
      'description': 'Spiced rice with meat and dried fruits',
    },

    // BREADS & SIDES
    {
      'name': 'Khubz Omani',
      'price': 1.000,
      'category': 'Bread',
      'description': 'Traditional Omani flatbread',
    },
    {
      'name': 'Naan Bread',
      'price': 1.500,
      'category': 'Bread',
      'description': 'Fresh baked leavened flatbread',
    },
    {
      'name': 'Roti',
      'price': 1.000,
      'category': 'Bread',
      'description': 'Soft unleavened flatbread',
    },
    {
      'name': 'Pita Bread',
      'price': 1.500,
      'category': 'Bread',
      'description': 'Pocket bread for stuffing',
    },
    {
      'name': 'French Fries',
      'price': 3.000,
      'category': 'Sides',
      'description': 'Crispy golden potato fries',
    },
    {
      'name': 'Onion Rings',
      'price': 3.500,
      'category': 'Sides',
      'description': 'Crispy battered onion rings',
    },

    // DRINKS & BEVERAGES
    {
      'name': 'Karak Tea',
      'price': 1.500,
      'category': 'Drinks',
      'description': 'Traditional Omani spiced tea with milk',
    },
    {
      'name': 'Qahwa (Arabic Coffee)',
      'price': 2.000,
      'category': 'Drinks',
      'description': 'Traditional Arabic coffee with cardamom',
    },
    {
      'name': 'Fresh Orange Juice',
      'price': 2.500,
      'category': 'Drinks',
      'description': 'Freshly squeezed orange juice',
    },
    {
      'name': 'Mango Lassi',
      'price': 3.000,
      'category': 'Drinks',
      'description': 'Refreshing mango yogurt drink',
    },
    {
      'name': 'Laban',
      'price': 2.000,
      'category': 'Drinks',
      'description': 'Traditional buttermilk drink',
    },
    {
      'name': 'Jallab',
      'price': 3.500,
      'category': 'Drinks',
      'description': 'Refreshing date and rose syrup drink',
    },
    {
      'name': 'Fresh Lemonade',
      'price': 2.000,
      'category': 'Drinks',
      'description': 'Fresh lemon juice with mint',
    },
    {
      'name': 'Cappuccino',
      'price': 3.500,
      'category': 'Drinks',
      'description': 'Rich espresso with steamed milk',
    },
    {
      'name': 'Green Tea',
      'price': 2.500,
      'category': 'Drinks',
      'description': 'Premium green tea leaves',
    },

    // DESSERTS
    {
      'name': 'Omani Halwa',
      'price': 4.000,
      'category': 'Desserts',
      'description': 'Traditional Omani sweet with rose water',
    },
    {
      'name': 'Baklava',
      'price': 3.500,
      'category': 'Desserts',
      'description': 'Sweet pastry with nuts and honey',
    },
    {
      'name': 'Umm Ali',
      'price': 4.500,
      'category': 'Desserts',
      'description': 'Traditional Egyptian bread pudding',
    },
    {
      'name': 'Kunafa',
      'price': 5.000,
      'category': 'Desserts',
      'description': 'Cheese pastry with syrup',
    },
    {
      'name': 'Mahalabia',
      'price': 3.000,
      'category': 'Desserts',
      'description': 'Rose water milk pudding',
    },
    {
      'name': 'Date Cake',
      'price': 4.500,
      'category': 'Desserts',
      'description': 'Rich cake with Omani dates',
    },
    {
      'name': 'Ice Cream',
      'price': 2.500,
      'category': 'Desserts',
      'description': 'Vanilla, chocolate, or strawberry',
    },

    // SPECIAL DISHES
    {
      'name': 'Camel Meat Mandi',
      'price': 18.000,
      'category': 'Special',
      'description': 'Traditional camel meat with spiced rice',
    },
    {
      'name': 'Whole Fish Grilled',
      'price': 16.000,
      'category': 'Special',
      'description': 'Whole fish grilled with Omani spices',
    },
    {
      'name': 'Lamb Leg Roast',
      'price': 20.000,
      'category': 'Special',
      'description': 'Slow-roasted leg of lamb with herbs',
    },
    {
      'name': 'Seafood Platter',
      'price': 22.000,
      'category': 'Special',
      'description': 'Mixed seafood with rice and vegetables',
    },
    {
      'name': 'Family Mandi',
      'price': 25.000,
      'category': 'Special',
      'description': 'Large portion for 4-6 people',
    },
  ];

  IconData _getFoodIcon(String category) {
    switch (category.toLowerCase()) {
      case 'appetizers':
        return Icons.fastfood;
      case 'main course':
        return Icons.restaurant;
      case 'traditional':
        return Icons.home;
      case 'bread':
        return Icons.bakery_dining;
      case 'sides':
        return Icons.rice_bowl;
      case 'drinks':
        return Icons.local_drink;
      case 'desserts':
        return Icons.cake;
      case 'special':
        return Icons.star;
      default:
        return Icons.fastfood;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'appetizers':
        return Colors.orange;
      case 'main course':
        return Colors.red;
      case 'traditional':
        return Colors.brown;
      case 'bread':
        return Colors.amber;
      case 'sides':
        return Colors.green;
      case 'drinks':
        return Colors.blue;
      case 'desserts':
        return Colors.pink;
      case 'special':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String restaurantName =
        ModalRoute.of(context)?.settings.arguments as String? ?? 'Restaurant';
    debugPrint('MenuScreen build called for restaurant: $restaurantName');

    // Group items by category for a simple, robust sectioned list
    final Map<String, List<Map<String, dynamic>>> grouped =
        <String, List<Map<String, dynamic>>>{};
    for (final Map<String, dynamic> item in omaniMenu) {
      final String cat = item['category'] as String;
      grouped.putIfAbsent(cat, () => <Map<String, dynamic>>[]).add(item);
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(restaurantName),
            Text(
              'Omani Cuisine Menu',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.normal,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.pink.shade50, Colors.white],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            // Welcome Card
            Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[Colors.pink.shade100, Colors.pink.shade200],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.pink.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: <Widget>[
                  Icon(Icons.restaurant, size: 48, color: Colors.pink.shade600),
                  const SizedBox(height: 12),
                  Text(
                    'Welcome to $restaurantName',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Authentic Omani Cuisine',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.pink.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Explore our traditional dishes and modern favorites',
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // Sectioned categories
            ...grouped.entries.map((
              MapEntry<String, List<Map<String, dynamic>>> e,
            ) {
              final String category = e.key;
              final List<Map<String, dynamic>> items = e.value;
              final Color categoryColor = _getCategoryColor(category);

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
                child: Theme(
                  data: Theme.of(
                    context,
                  ).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    initiallyExpanded: true,
                    leading: CircleAvatar(
                      backgroundColor: categoryColor.withOpacity(0.15),
                      child: Icon(_getFoodIcon(category), color: categoryColor),
                    ),
                    title: Text(
                      category,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: categoryColor,
                      ),
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    children: <Widget>[
                      ...items.map((Map<String, dynamic> item) {
                        final String name = item['name'] as String;
                        final String description =
                            item['description'] as String;
                        final double price = (item['price'] as num).toDouble();

                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 4,
                          ),
                          title: Text(
                            name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: ConstrainedBox(
                            constraints: const BoxConstraints.tightFor(
                              width: 120,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: <Widget>[
                                Text(
                                  '${price.toStringAsFixed(3)} OMR',
                                  style: const TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                OutlinedButton(
                                  onPressed: () {
                                    final cartService =
                                        Provider.of<CartService>(
                                          context,
                                          listen: false,
                                        );
                                    cartService.addToCart(
                                      CartItem(
                                        id: '${restaurantName}_$name',
                                        name: name,
                                        price: price,
                                      ),
                                    );
                                    // Show a snackbar to confirm item was added
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('$name added to cart'),
                                        duration: const Duration(seconds: 2),
                                        action: SnackBarAction(
                                          label: 'View Cart',
                                          onPressed: () => Navigator.of(
                                            context,
                                          ).pushNamed('/cart'),
                                        ),
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: categoryColor,
                                    side: BorderSide(
                                      color: categoryColor.withOpacity(0.5),
                                    ),
                                    minimumSize: const Size(0, 32),
                                    visualDensity: const VisualDensity(
                                      horizontal: -4,
                                      vertical: -4,
                                    ),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                  ),
                                  child: const Text('Add'),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            height: 48,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pushNamed('/cart'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Proceed to Checkout'),
            ),
          ),
        ),
      ),
    );
  }
}
