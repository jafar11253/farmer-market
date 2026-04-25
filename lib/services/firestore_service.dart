import 'package:cloud_firestore/cloud_firestore.dart';
import 'cloudinary_service.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 
  // USERS MANAGEMENT
  // 

  /// Get all users
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      final snapshot = await _db.collection('users').get();
      return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    } catch (e) {
      print('Error fetching users: $e');
      return [];
    }
  }

  /// Get users by role
  Future<List<Map<String, dynamic>>> getUsersByRole(String role) async {
    try {
      final snapshot = await _db
          .collection('users')
          .where('role', isEqualTo: role)
          .get();
      return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    } catch (e) {
      print('Error fetching users by role: $e');
      return [];
    }
  }

  /// Delete user
  Future<bool> deleteUser(String userId) async {
    try {
      await _db.collection('users').doc(userId).delete();
      return true;
    } catch (e) {
      print('Error deleting user: $e');
      return false;
    }
  }

  /// Update user status
  Future<bool> updateUserStatus(String userId, bool isActive) async {
    try {
      await _db.collection('users').doc(userId).update({
        'isActive': isActive,
      });
      return true;
    } catch (e) {
      print('Error updating user status: $e');
      return false;
    }
  }

  //
  // LISTINGS MANAGEMENT
  // 

  /// Get all listings
  Future<List<Map<String, dynamic>>> getAllListings() async {
    try {
      final snapshot = await _db.collection('listings').get();
      return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    } catch (e) {
      print('Error fetching listings: $e');
      return [];
    }
  }

  /// Get listings by status
  Future<List<Map<String, dynamic>>> getListingsByStatus(String status) async {
    try {
      final snapshot = await _db
          .collection('listings')
          .where('status', isEqualTo: status)
          .get();
      return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    } catch (e) {
      print('Error fetching listings: $e');
      return [];
    }
  }

  /// Update listing status
  Future<bool> updateListingStatus(String listingId, String status) async {
    try {
      await _db.collection('listings').doc(listingId).update({
        'status': status,
      });
      return true;
    } catch (e) {
      print('Error updating listing: $e');
      return false;
    }
  }

  /// Delete listing
  Future<bool> deleteListing(String listingId) async {
    try {
      await _db.collection('listings').doc(listingId).delete();
      return true;
    } catch (e) {
      print('Error deleting listing: $e');
      return false;
    }
  }

  /// Backfill district field for existing products (migration)
  Future<Map<String, dynamic>> backfillProductDistricts() async {
    try {
      int updated = 0;
      int skipped = 0;

      final allListings = await getAllListings();
      
      for (var listing in allListings) {
        // Skip if district already exists
        if (listing['district'] != null && listing['district'].toString().isNotEmpty) {
          skipped++;
          continue;
        }

        final userId = listing['userId'];
        if (userId == null) continue;

        // Get farmer's district
        final farmerProfile = await getFarmerProfile(userId);
        final district = farmerProfile?['district'] ?? 'Unknown';

        // Update listing with district
        await _db.collection('listings').doc(listing['id']).update({
          'district': district,
        });
        updated++;

        print('Updated listing ${listing['id']} with district: $district');
      }

      return {
        'success': true,
        'updated': updated,
        'skipped': skipped,
        'message': 'Backfill complete: Updated $updated products, Skipped $skipped',
      };
    } catch (e) {
      print('Error backfilling districts: $e');
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  // 
  // ORDERS & ANALYTICS
  // 

  /// Get all orders
  Future<List<Map<String, dynamic>>> getAllOrders() async {
    try {
      final snapshot = await _db.collection('orders').get();
      return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    } catch (e) {
      print('Error fetching orders: $e');
      return [];
    }
  }

  /// Get total revenue
  Future<double> getTotalRevenue() async {
    try {
      final snapshot = await _db.collection('orders').get();
      double total = 0;
      for (var doc in snapshot.docs) {
        final amount = doc.data()['amount'] as num?;
        if (amount != null) {
          total += amount.toDouble();
        }
      }
      return total;
    } catch (e) {
      print('Error calculating revenue: $e');
      return 0.0;
    }
  }

  /// Get dashboard stats
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final usersCount = await _db.collection('users').count().get();
      final listingsCount = await _db.collection('listings').count().get();
      final ordersCount = await _db.collection('orders').count().get();
      final revenue = await getTotalRevenue();

      return {
        'totalUsers': usersCount.count ?? 0,
        'totalListings': listingsCount.count ?? 0,
        'totalOrders': ordersCount.count ?? 0,
        'totalRevenue': revenue,
      };
    } catch (e) {
      print('Error fetching stats: $e');
      return {
        'totalUsers': 0,
        'totalListings': 0,
        'totalOrders': 0,
        'totalRevenue': 0.0,
      };
    }
  }

  // 
  // REVIEWS & REPORTS
  // 

  /// Get reported listings
  Future<List<Map<String, dynamic>>> getReportedListings() async {
    try {
      final snapshot = await _db
          .collection('reports')
          .where('type', isEqualTo: 'listing')
          .get();
      return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    } catch (e) {
      print('Error fetching reports: $e');
      return [];
    }
  }

  /// Get reviews
  Future<List<Map<String, dynamic>>> getReviews({int limit = 20}) async {
    try {
      final snapshot = await _db
          .collection('reviews')
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();
      return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    } catch (e) {
      print('Error fetching reviews: $e');
      return [];
    }
  }

  // 
  // FARMER METHODS
  // 

  /// Create a new listing (product)
  Future<Map<String, dynamic>> createListing({
    required String userId,
    required String title,
    required String description,
    required String category,
    required double price,
    required int quantity,
    required String type,
    required dynamic imageFile,
    DateTime? auctionEndTime,
  }) async {
    try {
      String? imageUrl;

      // Upload image to Cloudinary if provided
      if (imageFile != null) {
        final cloudinaryService = CloudinaryService();
        imageUrl = await cloudinaryService.uploadImage(imageFile);

        if (imageUrl == null) {
          return {
            'success': false,
            'message': 'Failed to upload image. Please try again.',
          };
        }
      }

      // Get farmer's profile to retrieve district
      final farmerProfile = await getFarmerProfile(userId);
      final farmerDistrict = farmerProfile?['district'] ?? 'Unknown';

      // Build listing data
      Map<String, dynamic> listingData = {
        'userId': userId,
        'title': title,
        'description': description,
        'category': category,
        'price': price,
        'quantity': quantity,
        'type': type,
        'imageUrl': imageUrl,
        'district': farmerDistrict,
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Add auction end time for auction types
      if (type == 'auction') {
        if (auctionEndTime != null) {
          final timestamp = Timestamp.fromDate(auctionEndTime);
          listingData['auctionEndTime'] = timestamp;
          listingData['auctionDuration'] = auctionEndTime.difference(DateTime.now()).inHours;
          
          print('🎯 ===== AUCTION PRODUCT CREATED =====');
          print('   Type: $type');
          print('   DateTime received: $auctionEndTime');
          print('   DateTime type: ${auctionEndTime.runtimeType}');
          print('   DateTime milliseconds: ${auctionEndTime.millisecondsSinceEpoch}');
          print('   Timestamp created: $timestamp');
          print('   Timestamp type: ${timestamp.runtimeType}');
          print('   Current time: ${DateTime.now()}');
          print('   Current time milliseconds: ${DateTime.now().millisecondsSinceEpoch}');
          print('   Duration Hours: ${listingData['auctionDuration']}');
          print('   Duration Seconds: ${auctionEndTime.difference(DateTime.now()).inSeconds}');
          print('   Storing in Firestore:');
          print('      auctionEndTime = $timestamp (type: ${timestamp.runtimeType})');
          print('      auctionDuration = ${listingData['auctionDuration']} (type: int)');
          print('   ================================');
        } else {
          print('❌ ERROR: Auction type but auctionEndTime is null!');
          return {
            'success': false,
            'message': 'Auction end time is missing',
          };
        }
      } else {
        print('📦 FIXED PRICE PRODUCT CREATED - Type: $type');
      }

      final docRef = await _db.collection('listings').add(listingData);
      print('✅ Product stored with ID: ${docRef.id}');

      return {
        'success': true,
        'message': 'Product created successfully',
        'id': docRef.id,
      };
    } catch (e) {
      print('Error creating listing: $e');
      return {
        'success': false,
        'message': 'Failed to create product: $e',
      };
    }
  }

  /// Get farmer's listings
  Future<List<Map<String, dynamic>>> getFarmerListings(String userId) async {
    try {
      final snapshot = await _db
          .collection('listings')
          .where('userId', isEqualTo: userId)
          .get();
      
      // Sort in memory to avoid composite index requirement
      final listings = snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
      listings.sort((a, b) {
        final aTime = (a['createdAt'] as dynamic)?.millisecondsSinceEpoch ?? 0;
        final bTime = (b['createdAt'] as dynamic)?.millisecondsSinceEpoch ?? 0;
        return bTime.compareTo(aTime); // descending order
      });
      
      return listings;
    } catch (e) {
      print('Error fetching farmer listings: $e');
      return [];
    }
  }

  /// Get farmer profile
  Future<Map<String, dynamic>?> getFarmerProfile(String userId) async {
    try {
      final doc = await _db.collection('users').doc(userId).get();
      if (doc.exists) {
        return {...doc.data() as Map<String, dynamic>, 'id': doc.id};
      }
      return null;
    } catch (e) {
      print('Error fetching farmer profile: $e');
      return null;
    }
  }

  /// Update farmer profile
  Future<bool> updateFarmerProfile({
    required String userId,
    required String name,
    required String district,
    required String bio,
  }) async {
    try {
      await _db.collection('users').doc(userId).update({
        'name': name,
        'district': district,
        'bio': bio,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('Error updating farmer profile: $e');
      return false;
    }
  }

  /// Get farmer statistics
  Future<Map<String, dynamic>> getFarmerStats(String userId) async {
    try {
      // Get active products count
      final activeListingsSnap = await _db
          .collection('listings')
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: 'active')
          .count()
          .get();

      // Get total sales from orders
      final ordersSnap = await _db
          .collection('orders')
          .where('farmerId', isEqualTo: userId)
          .get();

      double totalSales = 0;
      int completedOrders = 0;
      int pendingOrders = 0;

      for (var doc in ordersSnap.docs) {
        final amount = doc.data()['amount'] as num?;
        if (amount != null) {
          totalSales += amount.toDouble();
        }
        final status = doc.data()['status'] as String?;
        if (status == 'completed') {
          completedOrders++;
        } else if (status == 'pending') {
          pendingOrders++;
        }
      }

      return {
        'activeProducts': activeListingsSnap.count ?? 0,
        'totalSales': totalSales,
        'totalOrders': ordersSnap.size,
        'completedOrders': completedOrders,
        'pendingOrders': pendingOrders,
      };
    } catch (e) {
      print('Error fetching farmer stats: $e');
      return {
        'activeProducts': 0,
        'totalSales': 0.0,
        'totalOrders': 0,
        'completedOrders': 0,
        'pendingOrders': 0,
      };
    }
  }

  // 
  // BUYER METHODS
  // 

  /// Add product to cart
  Future<bool> addToCart({
    required String userId,
    required String listingId,
    required int quantity,
  }) async {
    try {
      await _db.collection('cart').add({
        'userId': userId,
        'listingId': listingId,
        'quantity': quantity,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('Error adding to cart: $e');
      return false;
    }
  }

  /// Get buyer's cart items
  Future<List<Map<String, dynamic>>> getCartItems(String userId) async {
    try {
      final snapshot = await _db
          .collection('cart')
          .where('userId', isEqualTo: userId)
          .get();

      List<Map<String, dynamic>> cartItems = [];

      for (var doc in snapshot.docs) {
        final cartData = doc.data();
        final listingSnapshot = await _db.collection('listings').doc(doc['listingId']).get();
        if (listingSnapshot.exists) {
          final listingData = listingSnapshot.data() as Map<String, dynamic>;
          final cartQuantity = cartData['quantity'] as int?;
          
          cartItems.add({
            ...listingData,
            'cartId': doc.id,
            'id': listingSnapshot.id,
            'quantity': cartQuantity, // Use cart quantity, not product quantity
            'availableStock': listingData['quantity'], // Rename product quantity to avoid conflict
          });
        }
      }

      return cartItems;
    } catch (e) {
      print('Error fetching cart items: $e');
      return [];
    }
  }

  /// Remove item from cart
  Future<bool> removeFromCart(String cartId) async {
    try {
      await _db.collection('cart').doc(cartId).delete();
      return true;
    } catch (e) {
      print('Error removing from cart: $e');
      return false;
    }
  }

  /// Update cart item quantity
  Future<bool> updateCartQuantity(String cartId, int quantity) async {
    try {
      await _db.collection('cart').doc(cartId).update({
        'quantity': quantity,
      });
      return true;
    } catch (e) {
      print('Error updating cart quantity: $e');
      return false;
    }
  }

  /// Place order (from cart)
  Future<Map<String, dynamic>> placeOrder({
    required String userId,
    required List<Map<String, dynamic>> cartItems,
    required double totalAmount,
  }) async {
    try {
      final orderRef = await _db.collection('orders').add({
        'userId': userId,
        'items': cartItems.map((item) => {
          'listingId': item['listingId'],
          'title': item['title'],
          'quantity': item['quantity'],
          'price': item['price'],
        }).toList(),
        'subtotal': totalAmount - 5,
        'shipping': 5.0,
        'total': totalAmount,
        'status': 'pending',
        'paymentStatus': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Clear cart items
      for (var item in cartItems) {
        await _db.collection('cart').doc(item['cartId']).delete();
      }

      return {
        'success': true,
        'orderId': orderRef.id,
        'message': 'Order placed successfully',
      };
    } catch (e) {
      print('Error placing order: $e');
      return {
        'success': false,
        'message': 'Failed to place order: $e',
      };
    }
  }

  /// Get buyer's orders
  Future<List<Map<String, dynamic>>> getBuyerOrders(String userId) async {
    try {
      final snapshot = await _db
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    } catch (e) {
      print('Error fetching buyer orders: $e');
      return [];
    }
  }

  /// Get buyer profile
  Future<Map<String, dynamic>?> getBuyerProfile(String userId) async {
    try {
      final doc = await _db.collection('users').doc(userId).get();
      if (doc.exists) {
        return {...doc.data() as Map<String, dynamic>, 'id': doc.id};
      }
      return null;
    } catch (e) {
      print('Error fetching buyer profile: $e');
      return null;
    }
  }

  /// Update buyer profile
  Future<bool> updateBuyerProfile({
    required String userId,
    required String name,
    required String district,
  }) async {
    try {
      await _db.collection('users').doc(userId).update({
        'name': name,
        'district': district,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('Error updating buyer profile: $e');
      return false;
    }
  }

  //
  // AUCTION & BIDDING
  //

  /// Place a bid on an auction product
  Future<Map<String, dynamic>> placeBid({
    required String productId,
    required String userId,
    required double bidAmount,
  }) async {
    try {
      // Get current listing to check if auction is still active
      final listingDoc = await _db.collection('listings').doc(productId).get();
      if (!listingDoc.exists) {
        return {'success': false, 'message': 'Product not found'};
      }

      final listing = listingDoc.data() as Map<String, dynamic>;
      
      // Check if auction has ended
      final auctionEndTimeData = listing['auctionEndTime'];
      final now = DateTime.now();
      
      if (auctionEndTimeData != null) {
        try {
          final Timestamp auctionTimestamp = auctionEndTimeData as Timestamp;
          final endTime = auctionTimestamp.toDate();
          print('Checking auction: End time: $endTime, Now: $now');
          
          if (now.isAfter(endTime)) {
            return {'success': false, 'message': 'Auction has ended'};
          }
        } catch (e) {
          print('Error checking auction time: $e');
          return {'success': false, 'message': 'Error validating auction time'};
        }
      } else {
        return {'success': false, 'message': 'Auction time not found'};
      }

      // Get current highest bid - NO orderBy to avoid index requirement
      final bidsSnapshot = await _db
          .collection('bids')
          .where('productId', isEqualTo: productId)
          .get();

      double currentBid = listing['price'].toDouble();
      if (bidsSnapshot.docs.isNotEmpty) {
        // Sort in memory to find highest bid
        final bids = bidsSnapshot.docs.map((doc) => (doc['bidAmount'] as num).toDouble()).toList();
        bids.sort((a, b) => b.compareTo(a)); // descending
        currentBid = bids.first;
      }

      // Check if new bid meets minimum increment
      double minimumBid = currentBid + 5;
      if (bidAmount < minimumBid) {
        return {
          'success': false,
          'message': 'Bid must be at least \$${minimumBid.toStringAsFixed(2)}'
        };
      }

      // Place the bid
      await _db.collection('bids').add({
        'productId': productId,
        'userId': userId,
        'bidAmount': bidAmount,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return {
        'success': true,
        'message': 'Bid placed successfully',
        'bidAmount': bidAmount,
      };
    } catch (e) {
      print('Error placing bid: $e');
      return {'success': false, 'message': 'Failed to place bid: $e'};
    }
  }

  /// Get current auction status (highest bid and time remaining)
  Future<Map<String, dynamic>> getAuctionStatus(String productId) async {
    try {
      final listingDoc = await _db.collection('listings').doc(productId).get();
      if (!listingDoc.exists) {
        print('❌ Product not found: $productId');
        return {'currentBid': 0, 'timeRemainingSeconds': 0};
      }

      final listing = listingDoc.data() as Map<String, dynamic>;
      print('\n🔄 AUCTION STATUS CHECK - START');
      print('   Product ID: $productId');
      print('   Current DateTime.now(): ${DateTime.now()}');
      print('   Type: ${listing['type']}');
      
      double currentBid = (listing['price'] as num).toDouble();

      // Get highest bid - NO orderBy to avoid index requirement
      final bidsSnapshot = await _db
          .collection('bids')
          .where('productId', isEqualTo: productId)
          .get();

      if (bidsSnapshot.docs.isNotEmpty) {
        // Sort in memory to get highest bid
        final bids = bidsSnapshot.docs.map((doc) => doc.data()).toList();
        bids.sort((a, b) => (b['bidAmount'] as num).compareTo(a['bidAmount'] as num));
        currentBid = (bids.first['bidAmount'] as num).toDouble();
      }

      // Calculate time remaining - PRIMARY METHOD
      int timeRemainingSeconds = 0;
      DateTime? endTime;
      
      final auctionEndTimeData = listing['auctionEndTime'];
      print('\n   ⏱️ TIMESTAMP CONVERSION:');
      print('      auctionEndTime exists: ${auctionEndTimeData != null}');
      print('      Type: ${auctionEndTimeData?.runtimeType}');
      
      // Try direct Timestamp conversion (most reliable)
      if (auctionEndTimeData != null) {
        try {
          if (auctionEndTimeData is Timestamp) {
            print('      ✅ Detected as Timestamp');
            endTime = auctionEndTimeData.toDate();
            print('      ✅ Converted to DateTime: $endTime');
          } else {
            print('      ⚠️ Not a direct Timestamp, type is: ${auctionEndTimeData.runtimeType}');
          }
        } catch (e) {
          print('      ❌ Direct conversion failed: $e');
        }
      }

      // FALLBACK: If primary method failed, use createdAt + duration
      if (endTime == null) {
        print('\n   📋 FALLBACK: Using createdAt + auctionDuration');
        try {
          final createdAt = listing['createdAt'];
          final auctionDuration = listing['auctionDuration'];
          
          if (createdAt != null && auctionDuration != null) {
            DateTime createdDateTime;
            
            if (createdAt is Timestamp) {
              createdDateTime = createdAt.toDate();
            } else {
              throw Exception('createdAt is not Timestamp');
            }
            
            endTime = createdDateTime.add(Duration(hours: auctionDuration as int));
            print('      Created: $createdDateTime');
            print('      Duration: $auctionDuration hours');
            print('      Calculated End: $endTime');
            print('      ✅ Fallback successful');
          } else {
            print('      ❌ Missing createdAt or auctionDuration');
          }
        } catch (e) {
          print('      ❌ Fallback failed: $e');
        }
      }

      // Calculate remaining time
      if (endTime != null) {
        final now = DateTime.now();
        final differenceSeconds = endTime.difference(now).inSeconds;
        timeRemainingSeconds = differenceSeconds > 0 ? differenceSeconds : 0;
        
        print('\n   📊 TIME CALCULATION:');
        print('      End Time: $endTime');
        print('      Now: $now');
        print('      Difference: $differenceSeconds seconds');
        print('      TimeRemaining: $timeRemainingSeconds seconds');
        print('      Hours remaining: ${(timeRemainingSeconds / 3600).toStringAsFixed(2)}');
        print('      Status: ${timeRemainingSeconds > 0 ? "✅ ACTIVE" : "❌ ENDED"}');
      } else {
        print('\n   ❌ FAILED: Could not determine end time from any method');
        timeRemainingSeconds = 0;
      }

      print('🔄 AUCTION STATUS CHECK - END\n');

      return {
        'currentBid': currentBid,
        'timeRemainingSeconds': timeRemainingSeconds,
      };
    } catch (e) {
      print('❌ Error getting auction status: $e');
      return {'currentBid': 0, 'timeRemainingSeconds': 0};
    }
  }

  /// Get all bids for a product
  Future<List<Map<String, dynamic>>> getProductBids(String productId) async {
    try {
      // NO orderBy to avoid index requirement - sort in memory instead
      final bidSnapshot = await _db
          .collection('bids')
          .where('productId', isEqualTo: productId)
          .get();

      // Sort by bid amount descending in memory
      final bids = bidSnapshot.docs.toList();
      bids.sort((a, b) {
        final aAmount = (a['bidAmount'] as num?)?.toDouble() ?? 0;
        final bAmount = (b['bidAmount'] as num?)?.toDouble() ?? 0;
        return bAmount.compareTo(aAmount); // descending
      });

      // Fetch user details for each bid to get buyer names
      List<Map<String, dynamic>> bidsWithNames = [];
      
      for (var bidDoc in bids) {
        final bidData = bidDoc.data();
        final userId = bidData['userId'];
        
        try {
          final userDoc = await _db.collection('users').doc(userId).get();
          final userName = userDoc.data()?['name'] ?? userDoc.data()?['username'] ?? 'Unknown';
          
          bidsWithNames.add({
            ...bidData,
            'id': bidDoc.id,
            'buyerName': userName,
          });
        } catch (e) {
          // If user fetch fails, add bid without name
          bidsWithNames.add({
            ...bidData,
            'id': bidDoc.id,
            'buyerName': 'Unknown',
          });
        }
      }
      
      return bidsWithNames;
    } catch (e) {
      print('Error fetching bids: $e');
      return [];
    }
  }
}
