import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';

class ProductBiddingPage extends StatefulWidget {
  final Map<String, dynamic> product;
  final Map<String, dynamic>? farmerInfo;

  const ProductBiddingPage({
    super.key,
    required this.product,
    this.farmerInfo,
  });

  @override
  State<ProductBiddingPage> createState() => _ProductBiddingPageState();
}

class _ProductBiddingPageState extends State<ProductBiddingPage> {
  final firestoreService = FirestoreService();
  final authService = AuthService();
  late Future<Map<String, dynamic>> futureBiddingData;
  double currentBid = 0;
  double nextMinimumBid = 0;
  int timeRemainingSeconds = 0;
  bool isPlacingBid = false;
  String debugInfo = 'Loading...';
  late TextEditingController bidController;
  List<Map<String, dynamic>> bidHistory = [];

  @override
  void initState() {
    super.initState();
    bidController = TextEditingController();
    _loadBiddingData();
    // Update time remaining every second
    Future.delayed(const Duration(seconds: 1), _updateTimeRemaining);
  }

  Future<void> _loadBiddingData() async {
    try {
      print('\n🔄 ============ BIDDING DATA LOAD START ============');
      print('Product ID: ${widget.product['id']}');
      print('Product Type: ${widget.product['type']}');
      
      final data = await firestoreService.getAuctionStatus(widget.product['id']);
      final bids = await firestoreService.getProductBids(widget.product['id']);
      
      if (mounted) {
        setState(() {
          currentBid = (data['currentBid'] as num?)?.toDouble() ?? widget.product['price'].toDouble();
          nextMinimumBid = currentBid + 5;
          timeRemainingSeconds = data['timeRemainingSeconds'] ?? 0;
          bidHistory = bids;
          
          debugInfo = '''
🎯 AUCTION DATA LOADED
━━━━━━━━━━━━━━━━━━━━━━
Product ID: ${widget.product['id']}
Product Type: ${widget.product['type']}
Current Bid: \$$currentBid
Next Min Bid: \$$nextMinimumBid
Time Remaining: $timeRemainingSeconds seconds
Status: ${timeRemainingSeconds > 0 ? '✅ ACTIVE' : '❌ ENDED'}
Total Bids: ${bids.length}
━━━━━━━━━━━━━━━━━━━━━━
          ''';
          
          print('✅ Bidding data loaded: currentBid=$currentBid, timeRemaining=$timeRemainingSeconds seconds, totalBids=${bids.length}');
        });
      }
      print('🔄 ============ BIDDING DATA LOAD END ============\n');
    } catch (e) {
      if (mounted) {
        setState(() {
          debugInfo = '❌ Error loading bidding data:\n$e';
        });
      }
      print('❌ Error loading bidding data: $e');
    }
  }

  void _updateTimeRemaining() {
    if (mounted && timeRemainingSeconds > 0) {
      setState(() => timeRemainingSeconds--);
      Future.delayed(const Duration(seconds: 1), _updateTimeRemaining);
    }
  }

  String _formatTimeRemaining(int seconds) {
    if (seconds <= 0) return 'Auction Ended';
    
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;
    
    if (hours > 0) {
      return '$hours h ${minutes}m ${secs}s';
    } else if (minutes > 0) {
      return '$minutes m ${secs}s';
    } else {
      return '${secs}s';
    }
  }

  void _placeBid() async {
    final userId = authService.currentUser?.uid;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to place a bid')),
      );
      return;
    }

    if (timeRemainingSeconds <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Auction has ended')),
      );
      return;
    }

    final bidAmount = double.tryParse(bidController.text);
    if (bidAmount == null || bidAmount < nextMinimumBid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bid must be at least \$${nextMinimumBid.toStringAsFixed(2)}')),
      );
      return;
    }

    setState(() => isPlacingBid = true);

    try {
      final result = await firestoreService.placeBid(
        productId: widget.product['id'],
        userId: userId,
        bidAmount: bidAmount,
      );

      if (mounted) {
        if (result['success']) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Bid placed successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          bidController.clear();
          setState(() => isPlacingBid = false);
          
          // Refresh auction data after successful bid
          await Future.delayed(const Duration(milliseconds: 500));
          await _loadBiddingData();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['message'] ?? 'Failed to place bid')),
          );
          setState(() => isPlacingBid = false);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
        setState(() => isPlacingBid = false);
      }
    }
  }

  void _suggestedBid() {
    bidController.text = nextMinimumBid.toStringAsFixed(2);
  }

  Future<void> _debugCheckFirestore() async {
    print('\n🔍 ===== DEBUG FIRESTORE CHECK =====');
    try {
      final docSnapshot = await FirebaseFirestore.instance
          .collection('listings')
          .doc(widget.product['id'])
          .get();
      
      if (!docSnapshot.exists) {
        print('❌ Document does not exist!');
      } else {
        final data = docSnapshot.data() as Map<String, dynamic>;
        print('✅ Document exists. Raw data:');
        print('   All fields: ${data.keys.toList()}');
        print('');
        
        // Check auctionEndTime specifically
        final auctionEndTime = data['auctionEndTime'];
        print('   auctionEndTime:');
        print('      Value: $auctionEndTime');
        print('      Type: ${auctionEndTime?.runtimeType}');
        print('      IsNull: ${auctionEndTime == null}');
        
        if (auctionEndTime != null) {
          print('      toString(): ${auctionEndTime.toString()}');
          if (auctionEndTime is Timestamp) {
            print('      ✅ Is Timestamp');
            print('      toDate(): ${auctionEndTime.toDate()}');
            print('      Seconds: ${auctionEndTime.seconds}');
            print('      Nanoseconds: ${auctionEndTime.nanoseconds}');
          }
        }
        
        print('   auctionDuration: ${data['auctionDuration']} (type: ${data['auctionDuration']?.runtimeType})');
        print('   createdAt: ${data['createdAt']} (type: ${data['createdAt']?.runtimeType})');
        print('   price: ${data['price']}');
        print('   type: ${data['type']}');
      }
    } catch (e) {
      print('❌ Error: $e');
    }
    print('================================\n');
  }

  @override
  void dispose() {
    bidController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Auction Bidding'),
        backgroundColor: Colors.orange[700],
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            Container(
              width: double.infinity,
              height: 280,
              color: Colors.grey[300],
              child: widget.product['imageUrl'] != null
                  ? Image.network(
                      widget.product['imageUrl'],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Icon(Icons.image_not_supported, size: 64, color: Colors.grey[600]),
                    )
                  : Icon(Icons.image, size: 64, color: Colors.grey[600]),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Title
                  Text(
                    widget.product['title'] ?? 'Auction Item',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Category: ${widget.product['category'] ?? 'N/A'}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 20),

                  // Auction Status Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      border: Border.all(color: Colors.orange[300]!),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Time Remaining
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Time Remaining',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: timeRemainingSeconds <= 300
                                    ? Colors.red[100]
                                    : Colors.green[100],
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _formatTimeRemaining(timeRemainingSeconds),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: timeRemainingSeconds <= 300
                                      ? Colors.red[700]
                                      : Colors.green[700],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Current Bid
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Current Highest Bid',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              '\$${currentBid.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Minimum Increment
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Bid Increment',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.blue[100],
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'Fixed: \$5.00',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Suggested Bid
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Minimum Next Bid',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              '\$${nextMinimumBid.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[700],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Description
                  Text(
                    'Description',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.product['description'] ?? 'No description provided',
                    style: TextStyle(color: Colors.grey[700], height: 1.6),
                  ),
                  const SizedBox(height: 24),

                  // Farmer Info
                  if (widget.farmerInfo != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Seller Information',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Icon(Icons.person, color: Colors.orange[700]),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.farmerInfo!['name'] ?? 'Unknown',
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      widget.farmerInfo!['email'] ?? 'No email',
                                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),

                  // Bid Input Section
                  Text(
                    'Place Your Bid',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: bidController,
                          keyboardType: TextInputType.number,
                          enabled: timeRemainingSeconds > 0 && !isPlacingBid,
                          decoration: InputDecoration(
                            hintText: 'Enter bid amount',
                            prefixText: '\$ ',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: _suggestedBid,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[600],
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                        child: const Text(
                          'Suggest',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Place Bid Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: (timeRemainingSeconds > 0 && !isPlacingBid)
                          ? _placeBid
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange[700],
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        disabledBackgroundColor: Colors.grey[400],
                      ),
                      child: isPlacingBid
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              timeRemainingSeconds > 0
                                  ? 'Place Bid'
                                  : 'Auction Ended',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Recent Bids History (from web project)
                  Text(
                    'Recent Bids',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  bidHistory.isEmpty
                      ? Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              'No bids yet',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              // Header Row
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(8),
                                    topRight: Radius.circular(8),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        'Bidder',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        'Amount',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Colors.grey[700],
                                        ),
                                        textAlign: TextAlign.right,
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        'Time',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Colors.grey[700],
                                        ),
                                        textAlign: TextAlign.right,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Bid Rows
                              ...bidHistory.asMap().entries.map((entry) {
                                final index = entry.key;
                                final bid = entry.value;
                                final isHighest = index == 0;
                                return Container(
                                  decoration: BoxDecoration(
                                    color: isHighest ? Colors.orange[50] : Colors.white,
                                    border: Border(
                                      bottom: BorderSide(
                                        color: Colors.grey[300]!,
                                        width: 0.5,
                                      ),
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              bid['buyerName'] ?? 'Unknown',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w500,
                                                fontSize: 13,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            if (isHighest)
                                              Text(
                                                'Highest',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.orange[700],
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: Text(
                                          '\$${(bid['bidAmount'] as num?)?.toStringAsFixed(2) ?? '0.00'}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                            color: isHighest
                                                ? Colors.orange[700]
                                                : Colors.black,
                                          ),
                                          textAlign: TextAlign.right,
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: Text(
                                          _formatBidTime(bid['createdAt']),
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey[600],
                                          ),
                                          textAlign: TextAlign.right,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ],
                          ),
                        ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatBidTime(dynamic timestamp) {
    try {
      if (timestamp == null) return 'N/A';
      
      final dateTime = timestamp is DateTime 
          ? timestamp 
          : DateTime.parse(timestamp.toString());
      
      final now = DateTime.now();
      final diff = now.difference(dateTime);
      
      if (diff.inSeconds < 60) {
        return '${diff.inSeconds}s ago';
      } else if (diff.inMinutes < 60) {
        return '${diff.inMinutes}m ago';
      } else if (diff.inHours < 24) {
        return '${diff.inHours}h ago';
      } else {
        return dateTime.toString().split('.').first;
      }
    } catch (e) {
      return 'N/A';
    }
  }
}
