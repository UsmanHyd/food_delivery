import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/cart_request_service.dart';
import '../models/cart_request.dart';
import '../main.dart';

class RiderDashboardNew extends StatefulWidget {
  const RiderDashboardNew({super.key});

  @override
  State<RiderDashboardNew> createState() => _RiderDashboardNewState();
}

class _RiderDashboardNewState extends State<RiderDashboardNew> {
  @override
  void initState() {
    super.initState();
    print('RiderDashboardNew: initState called');
    // Load cart requests when screen initializes with proper delay
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      print('RiderDashboardNew: PostFrameCallback executing');
      // Wait for Firebase to be fully ready
      await Future.delayed(const Duration(milliseconds: 1000));

      if (mounted) {
        print('RiderDashboardNew: Loading cart requests...');
        final cartRequestService = Provider.of<CartRequestService>(
          context,
          listen: false,
        );
        await cartRequestService.loadAllRequests();
        print('RiderDashboardNew: Cart requests loaded');
      } else {
        print('RiderDashboardNew: Widget not mounted, skipping load');
      }
    });
  }

  Future<void> _signOut(BuildContext context) async {
    try {
      print('Rider sign out button pressed');

      // Show confirmation dialog
      final bool? shouldSignOut = await showDialog<bool>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          title: const Text('Sign Out'),
          content: const Text('Are you sure you want to sign out?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                print('Rider sign out cancelled');
                Navigator.of(context).pop(false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                print('Rider sign out confirmed');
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

      print('Rider dialog result: $shouldSignOut');

      if (shouldSignOut == true) {
        print('Starting rider sign out process...');

        // Sign out from Firebase
        await AuthService.signOut();
        print('Rider Firebase sign out completed');

        // Small delay to ensure context is stable
        await Future.delayed(const Duration(milliseconds: 100));

        // Navigate to role selection screen
        print('Rider navigating to role selection screen...');
        try {
          // Use global navigation key to ensure navigation works
          MyApp.navigatorKey.currentState?.pushNamedAndRemoveUntil(
            '/role',
            (Route<dynamic> route) => false,
          );
          print('Rider navigation completed');
        } catch (navError) {
          print('Rider navigation error: $navError');
          // Fallback navigation
          try {
            MyApp.navigatorKey.currentState?.pushReplacementNamed('/role');
            print('Rider fallback navigation completed');
          } catch (fallbackError) {
            print('Rider fallback navigation also failed: $fallbackError');
            // Last resort - use pushNamed
            MyApp.navigatorKey.currentState?.pushNamed('/role');
            print('Rider last resort navigation completed');
          }
        }
      }
    } catch (e) {
      print('Error during rider sign out: $e');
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rider Dashboard'),
        backgroundColor: const Color(0xFFFF4B3E),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              final cartRequestService = Provider.of<CartRequestService>(
                context,
                listen: false,
              );
              await cartRequestService.loadAllRequests();
            },
            tooltip: 'Refresh Requests',
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => _signOut(context),
            tooltip: 'Sign Out',
          ),
        ],
      ),
      body: Consumer<CartRequestService>(
        builder: (context, cartRequestService, child) {
          if (cartRequestService.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading cart requests...'),
                ],
              ),
            );
          }

          if (cartRequestService.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text(
                    cartRequestService.error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () async {
                      await cartRequestService.loadAllRequests();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final requests = cartRequestService.requests;

          if (requests.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No cart requests available',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Check back later for new delivery requests',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (BuildContext context, int index) {
              final request = requests[index];
              return _buildRequestCard(context, request);
            },
          );
        },
      ),
    );
  }

  Widget _buildRequestCard(BuildContext context, CartRequest request) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: InkWell(
        onTap: () => _showRequestDetails(context, request),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(request.status),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      request.statusDisplayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '#${request.id.substring(request.id.length - 6)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.person, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      request.customerName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.email, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      request.customerEmail,
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ),
                ],
              ),
              if (request.customerPhone.isNotEmpty) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.phone, size: 16, color: Colors.grey),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        request.customerPhone,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.location_on, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      request.fullAddress,
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.shopping_bag, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    '${request.items.length} item${request.items.length == 1 ? '' : 's'}',
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const Spacer(),
                  Text(
                    'OMR ${request.total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.access_time, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    _formatDateTime(request.createdAt),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: request.status == CartRequestStatus.pending
                          ? () => _rejectRequest(context, request)
                          : null,
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Reject'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: request.status == CartRequestStatus.pending
                          ? () => _acceptRequest(context, request)
                          : null,
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Accept'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(CartRequestStatus status) {
    switch (status) {
      case CartRequestStatus.pending:
        return Colors.orange;
      case CartRequestStatus.accepted:
        return Colors.green;
      case CartRequestStatus.rejected:
        return Colors.red;
      case CartRequestStatus.expired:
        return Colors.grey;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  void _showRequestDetails(BuildContext context, CartRequest request) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Request #${request.id.substring(request.id.length - 6)}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Customer', request.customerName),
              _buildDetailRow('Email', request.customerEmail),
              if (request.customerPhone.isNotEmpty)
                _buildDetailRow('Phone', request.customerPhone),
              _buildDetailRow('Address', request.fullAddress),
              _buildDetailRow('Status', request.statusDisplayName),
              _buildDetailRow(
                'Total',
                'OMR ${request.total.toStringAsFixed(2)}',
              ),
              if (request.notes != null && request.notes!.isNotEmpty)
                _buildDetailRow('Notes', request.notes!),
              const SizedBox(height: 12),
              const Text(
                'Items:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ...request.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(left: 8, top: 4),
                  child: Text(
                    '${item.quantity}x ${item.name} - OMR ${(item.price * item.quantity).toStringAsFixed(2)}',
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          if (request.status == CartRequestStatus.pending) ...[
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _rejectRequest(context, request);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Reject'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _acceptRequest(context, request);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('Accept'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Future<void> _acceptRequest(BuildContext context, CartRequest request) async {
    try {
      final cartRequestService = Provider.of<CartRequestService>(
        context,
        listen: false,
      );

      // Update request status to accepted
      final success = await cartRequestService.acceptRequest(
        request.id,
        riderId:
            'rider_123', // In a real app, this would be the actual rider ID
        riderName:
            'Rider Name', // In a real app, this would be the actual rider name
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Request accepted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to accept request. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _rejectRequest(BuildContext context, CartRequest request) async {
    // Show rejection reason dialog
    final TextEditingController reasonController = TextEditingController();

    final bool? shouldReject = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Please provide a reason for rejection (optional):'),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                hintText: 'Reason for rejection...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reject'),
          ),
        ],
      ),
    );

    if (shouldReject == true) {
      try {
        final cartRequestService = Provider.of<CartRequestService>(
          context,
          listen: false,
        );

        // Update request status to rejected
        final success = await cartRequestService.rejectRequest(
          request.id,
          rejectionReason: reasonController.text.trim().isNotEmpty
              ? reasonController.text.trim()
              : 'No reason provided',
          riderId:
              'rider_123', // In a real app, this would be the actual rider ID
          riderName:
              'Rider Name', // In a real app, this would be the actual rider name
        );

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Request rejected successfully!'),
              backgroundColor: Colors.orange,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to reject request. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
}
