import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/restaurant_service.dart';
import '../services/restaurant_service_fallback.dart' as fallback;
import '../services/cart_service.dart';
import '../services/profile_service.dart';
import '../services/auth_service.dart';
import '../models/user_profile.dart';
import '../main.dart';

class CustomerDashboardScreen extends StatefulWidget {
  const CustomerDashboardScreen({super.key});

  @override
  State<CustomerDashboardScreen> createState() =>
      _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState extends State<CustomerDashboardScreen> {
  List<Restaurant> nearbyRestaurants = [];
  List<Restaurant> allRestaurants = [];
  bool isLoading = false;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadRestaurants();
  }

  Future<void> _loadRestaurants() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      // Try the main service first
      try {
        // Load all restaurants first (this doesn't require location)
        final allData = await RestaurantService.getAllRestaurants();

        setState(() {
          allRestaurants = allData['all'] ?? [];
        });

        // Try to load nearby restaurants (requires location)
        try {
          final nearby = await RestaurantService.getNearbyRestaurants();
          setState(() {
            nearbyRestaurants = nearby;
            isLoading = false;
          });
        } catch (locationError) {
          // If location fails, show first 5 restaurants as nearby
          setState(() {
            nearbyRestaurants = allRestaurants.take(5).toList();
            isLoading = false;
          });
        }
      } catch (e) {
        // If main service fails, try fallback service
        final allData =
            await fallback.RestaurantServiceFallback.getAllRestaurants();
        final nearby =
            await fallback.RestaurantServiceFallback.getNearbyRestaurants();

        setState(() {
          allRestaurants = allData['all'] as List<Restaurant>;
          nearbyRestaurants = nearby.cast<Restaurant>();
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = 'Failed to load restaurants: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileService>(
      builder: (context, profileService, child) {
        final profile = profileService.currentProfile;
        final String name = profile?.displayName ?? 'Guest';
        final String email = profile?.email ?? '';

        print('CustomerDashboard: Building with profile: $profile');
        print('CustomerDashboard: Name: $name, Email: $email');

        return Scaffold(
          appBar: AppBar(
            elevation: 0,
            title: const Text('FarooqFood'),
            actions: <Widget>[
              Consumer<CartService>(
                builder: (context, cartService, child) {
                  final itemCount = cartService.itemCount;
                  return Stack(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.shopping_cart_outlined),
                        onPressed: () =>
                            Navigator.of(context).pushNamed('/cart'),
                      ),
                      if (itemCount > 0)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              '$itemCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _loadRestaurants,
              ),
            ],
          ),
          drawer: _CustomerDrawer(name: name, email: email, profile: profile),
          body: isLoading
              ? const Center(child: CircularProgressIndicator())
              : error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red[300],
                      ),
                      const SizedBox(height: 16),
                      Text(error!, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadRestaurants,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.grey.shade50, Colors.white],
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Nearby Restaurants Section
                        _buildSectionHeader(
                          'Nearby Restaurants',
                          onViewAll: () => _showAllRestaurants(
                            'Nearby Restaurants',
                            nearbyRestaurants,
                          ),
                        ),
                        SizedBox(
                          height: 300,
                          child: nearbyRestaurants.isEmpty
                              ? const Center(
                                  child: Text(
                                    'No nearby restaurants found',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                )
                              : ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  itemCount: nearbyRestaurants.take(5).length,
                                  itemBuilder: (context, index) {
                                    final restaurant = nearbyRestaurants[index];
                                    return _RestaurantCard(
                                      name: restaurant.name,
                                      rating: 4.5,
                                      tagline: restaurant.distanceKm != null
                                          ? '${restaurant.distanceKm!.toStringAsFixed(1)} km away'
                                          : 'Restaurant',
                                      onViewMenu: () {
                                        print(
                                          'View Menu clicked for nearby: ${restaurant.name}',
                                        );
                                        Navigator.of(context).pushNamed(
                                          '/menu',
                                          arguments: restaurant.name,
                                        );
                                      },
                                    );
                                  },
                                ),
                        ),
                        const SizedBox(height: 24),

                        // All Restaurants Section
                        _buildSectionHeader(
                          'All Restaurants',
                          onViewAll: () => _showAllRestaurants(
                            'All Restaurants',
                            allRestaurants,
                          ),
                        ),
                        SizedBox(
                          height: 300,
                          child: allRestaurants.isEmpty
                              ? const Center(
                                  child: Text(
                                    'No restaurants found',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                )
                              : ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  itemCount: allRestaurants.take(5).length,
                                  itemBuilder: (context, index) {
                                    final restaurant = allRestaurants[index];
                                    return _RestaurantCard(
                                      name: restaurant.name,
                                      rating: 4.5,
                                      tagline: 'Delicious food',
                                      onViewMenu: () {
                                        print(
                                          'View Menu clicked for all: ${restaurant.name}',
                                        );
                                        Navigator.of(context).pushNamed(
                                          '/menu',
                                          arguments: restaurant.name,
                                        );
                                      },
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.of(context).pushNamed('/cart'),
            backgroundColor: Colors.pink,
            foregroundColor: Colors.white,
            elevation: 8,
            icon: const Icon(Icons.shopping_cart),
            label: const Text(
              'View Cart',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onViewAll}) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.pink,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: onViewAll,
            style: TextButton.styleFrom(
              foregroundColor: Colors.pink,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: const Text(
              'View All',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  void _showAllRestaurants(String title, List<Restaurant> restaurants) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            _AllRestaurantsScreen(title: title, restaurants: restaurants),
      ),
    );
  }
}

class _CustomerDrawer extends StatelessWidget {
  const _CustomerDrawer({
    required this.name,
    required this.email,
    required this.profile,
  });
  final String name;
  final String email;
  final UserProfile? profile;

  Future<void> _signOut(BuildContext context) async {
    try {
      print('Sign out button pressed');

      // Close the drawer first
      Navigator.pop(context);
      print('Drawer closed');

      // Show confirmation dialog
      final bool? shouldSignOut = await showDialog<bool>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          title: const Text('Sign Out'),
          content: const Text('Are you sure you want to sign out?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                print('Sign out cancelled');
                Navigator.of(context).pop(false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                print('Sign out confirmed');
                Navigator.of(context).pop(true);
              },
              child: const Text(
                'Sign Out',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      );

      print('Dialog result: $shouldSignOut');

      if (shouldSignOut == true) {
        print('Starting sign out process...');

        // Sign out from Firebase
        await AuthService.signOut();
        print('Firebase sign out completed');

        // Small delay to ensure context is stable
        await Future.delayed(const Duration(milliseconds: 100));

        // Navigate to role selection screen
        print('Navigating to role selection screen...');
        try {
          // Use global navigation key to ensure navigation works
          MyApp.navigatorKey.currentState?.pushNamedAndRemoveUntil(
            '/role',
            (Route<dynamic> route) => false,
          );
          print('Navigation completed');
        } catch (navError) {
          print('Navigation error: $navError');
          // Fallback navigation
          try {
            MyApp.navigatorKey.currentState?.pushReplacementNamed('/role');
            print('Fallback navigation completed');
          } catch (fallbackError) {
            print('Fallback navigation also failed: $fallbackError');
            // Last resort - use pushNamed
            MyApp.navigatorKey.currentState?.pushNamed('/role');
            print('Last resort navigation completed');
          }
        }
      }
    } catch (e) {
      print('Error during sign out: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error signing out: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: <Widget>[
          // Profile Header
          Container(
            height: 180,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.pink.shade400, Colors.pink.shade600],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 12),
                    // Profile Avatar and Info
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.white,
                          child: Text(
                            profile?.initials ?? 'G',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.pink.shade600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                email,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white.withOpacity(0.9),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (profile != null) ...[
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: (profile?.isProfileComplete ?? false)
                                        ? Colors.green.shade100
                                        : Colors.orange.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    (profile?.isProfileComplete ?? false)
                                        ? 'Complete'
                                        : 'Incomplete',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          (profile?.isProfileComplete ?? false)
                                          ? Colors.green.shade700
                                          : Colors.orange.shade700,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            ),
          ),

          // Menu Items
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Home'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: const Text('Orders'),
            onTap: () => Navigator.of(context).pushNamed('/orders-profile'),
          ),
          ListTile(
            leading: Icon(
              profile == null || !(profile?.isProfileComplete ?? false)
                  ? Icons.person_add_outlined
                  : Icons.person_outline,
            ),
            title: Text(
              profile == null || !(profile?.isProfileComplete ?? false)
                  ? 'Create Profile'
                  : 'My Profile',
            ),
            onTap: () {
              Navigator.pop(context);
              if (profile == null || !(profile?.isProfileComplete ?? false)) {
                Navigator.of(context).pushNamed('/profile-creation');
              } else {
                Navigator.of(context).pushNamed('/profile-display');
              }
            },
          ),
          const Spacer(),
          const Divider(height: 0),

          // Sign Out Button
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Sign Out', style: TextStyle(color: Colors.red)),
            onTap: () async {
              await _signOut(context);
            },
          ),
        ],
      ),
    );
  }
}

class _RestaurantCard extends StatelessWidget {
  const _RestaurantCard({
    required this.name,
    required this.rating,
    required this.tagline,
    required this.onViewMenu,
  });
  final String name;
  final double rating;
  final String tagline;
  final VoidCallback onViewMenu;

  // Generate different colors for variety
  List<Color> get _cardColors {
    final colors = [
      [Colors.orange.shade100, Colors.orange.shade200],
      [Colors.blue.shade100, Colors.blue.shade200],
      [Colors.green.shade100, Colors.green.shade200],
      [Colors.purple.shade100, Colors.purple.shade200],
      [Colors.red.shade100, Colors.red.shade200],
      [Colors.teal.shade100, Colors.teal.shade200],
    ];
    return colors[name.hashCode % colors.length];
  }

  IconData get _restaurantIcon {
    final icons = [
      Icons.restaurant,
      Icons.local_pizza,
      Icons.cake,
      Icons.local_cafe,
      Icons.fastfood,
      Icons.icecream,
    ];
    return icons[name.hashCode % icons.length];
  }

  @override
  Widget build(BuildContext context) {
    final colors = _cardColors;

    return Container(
      width: 180,
      height: 300, // Increased height to accommodate button
      margin: const EdgeInsets.only(right: 16),
      child: Card(
        elevation: 8,
        shadowColor: Colors.black26,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min, // Prevent overflow
                children: <Widget>[
                  // Restaurant icon with better styling
                  Flexible(
                    flex: 2,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          _restaurantIcon,
                          size: 40,
                          color: colors[1].withOpacity(0.8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Restaurant name
                  Flexible(
                    flex: 1,
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Colors.black87,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Rating row
                  Flexible(
                    flex: 1,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(Icons.star, size: 16, color: Colors.amber),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              rating.toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                                fontSize: 12,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Tagline
                  Flexible(
                    flex: 1,
                    child: Text(
                      tagline,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // View Menu button
                  SizedBox(
                    height: 40,
                    child: ElevatedButton(
                      onPressed: onViewMenu,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: colors[1],
                        elevation: 6,
                        shadowColor: Colors.black38,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: colors[1].withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      child: const Text(
                        'View Menu',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AllRestaurantsScreen extends StatelessWidget {
  const _AllRestaurantsScreen({required this.title, required this.restaurants});

  final String title;
  final List<Restaurant> restaurants;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: restaurants.length,
        itemBuilder: (context, index) {
          final restaurant = restaurants[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.restaurant)),
              title: Text(restaurant.name),
              subtitle: Text(
                restaurant.distanceKm != null
                    ? '${restaurant.distanceKm!.toStringAsFixed(2)} km away'
                    : 'Restaurant location',
              ),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.of(
                  context,
                ).pushNamed('/menu', arguments: restaurant.name);
              },
            ),
          );
        },
      ),
    );
  }
}
