import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class CreateProductPage extends StatefulWidget {
  const CreateProductPage({super.key});

  @override
  State<CreateProductPage> createState() => _CreateProductPageState();
}

class _CreateProductPageState extends State<CreateProductPage> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final quantityController = TextEditingController();
  final auctionHoursController = TextEditingController(text: '24');

  String? selectedCategory;
  String? selectedType; // 'fixed' or 'auction'
  File? selectedImage;
  bool isLoading = false;
  String? errorMessage;
  String? successMessage;
  String? uploadStatus; // Track upload progress

  final List<String> categories = ['Vegetables', 'Fruits', 'Grains', 'Dairy', 'Other'];
  final List<String> types = ['Fixed Price', 'Auction'];

  final authService = AuthService();
  final firestoreService = FirestoreService();
  final imagePicker = ImagePicker();

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    quantityController.dispose();
    auctionHoursController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await imagePicker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() => selectedImage = File(pickedFile.path));
      }
    } catch (e) {
      setState(() => errorMessage = 'Error picking image: $e');
    }
  }

  void _handleCreateProduct() async {
    // Validation
    if (titleController.text.isEmpty ||
        descriptionController.text.isEmpty ||
        priceController.text.isEmpty ||
        quantityController.text.isEmpty ||
        selectedCategory == null ||
        selectedType == null ||
        selectedImage == null) {
      setState(() => errorMessage = 'Please fill all fields and select an image');
      return;
    }

    // Additional validation for auction
    if (selectedType == 'Auction') {
      final hours = int.tryParse(auctionHoursController.text);
      if (hours == null || hours < 1 || hours > 720) {
        setState(() => errorMessage = 'Auction duration must be between 1 and 720 hours');
        return;
      }
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      successMessage = null;
      uploadStatus = '⏳ Uploading image to cloud...';
    });

    try {
      final userId = authService.currentUser?.uid;
      if (userId == null) {
        setState(() {
          errorMessage = 'User not authenticated';
          isLoading = false;
          uploadStatus = null;
        });
        return;
      }

      setState(() => uploadStatus = '📤 Uploading image to Cloudinary...');

      // Calculate auction end time if auction type
      DateTime? auctionEndTime;
      if (selectedType == 'Auction') {
        final hoursStr = auctionHoursController.text.trim();
        final hours = int.tryParse(hoursStr);
        if (hours == null || hours < 1) {
          print('❌ INVALID AUCTION DURATION: "$hoursStr" parsed to $hours');
          setState(() {
            errorMessage = 'Invalid auction duration. Please enter a number between 1 and 720.';
            isLoading = false;
            uploadStatus = null;
          });
          return;
        }
        
        auctionEndTime = DateTime.now().add(Duration(hours: hours));
        print('⏰ CREATING AUCTION');
        print('   Input hours: $hoursStr');
        print('   Parsed hours: $hours');
        print('   Current time: ${DateTime.now()}');
        print('   Auction end time: $auctionEndTime');
        print('   Duration in seconds: ${auctionEndTime.difference(DateTime.now()).inSeconds}');
      }

      final result = await firestoreService.createListing(
        userId: userId,
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        category: selectedCategory!,
        price: double.parse(priceController.text),
        quantity: int.parse(quantityController.text),
        type: selectedType == 'Fixed Price' ? 'fixed' : 'auction',
        imageFile: selectedImage,
        auctionEndTime: auctionEndTime,
      );

      if (mounted) {
        if (result['success']) {
          setState(() {
            successMessage = 'Product created successfully with image! ✅';
            uploadStatus = null;
            titleController.clear();
            descriptionController.clear();
            priceController.clear();
            quantityController.clear();
            selectedCategory = null;
            selectedType = null;
            selectedImage = null;
            isLoading = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Product created successfully with image uploaded to cloud!'),
              duration: Duration(seconds: 2),
            ),
          );
        } else {
          setState(() {
            errorMessage = result['message'] ?? 'Failed to create product';
            isLoading = false;
            uploadStatus = null;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'Error: $e';
          isLoading = false;
          uploadStatus = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create New Product'),
        backgroundColor: Colors.green[700],
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Error Message
            if (errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  border: Border.all(color: Colors.red[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red[600]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        errorMessage!,
                        style: TextStyle(color: Colors.red[600]),
                      ),
                    ),
                  ],
                ),
              ),

            // Upload Status
            if (uploadStatus != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  border: Border.all(color: Colors.blue[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[600]!),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        uploadStatus!,
                        style: TextStyle(color: Colors.blue[600]),
                      ),
                    ),
                  ],
                ),
              ),

            // Success Message
            if (successMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  border: Border.all(color: Colors.green[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green[600]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        successMessage!,
                        style: TextStyle(color: Colors.green[600]),
                      ),
                    ),
                  ],
                ),
              ),

            // Product Image
            Text(
              'Product Image',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!, width: 2),
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey[50],
              ),
              child: selectedImage != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.file(selectedImage!, fit: BoxFit.cover),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image, size: 48, color: Colors.grey[400]),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: isLoading ? null : _pickImage,
                          icon: const Icon(Icons.upload_file),
                          label: const Text('Choose Image'),
                        ),
                      ],
                    ),
            ),
            if (selectedImage != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: ElevatedButton.icon(
                  onPressed: () => setState(() => selectedImage = null),
                  icon: const Icon(Icons.delete),
                  label: const Text('Change Image'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[600],
                  ),
                ),
              ),
            const SizedBox(height: 24),

            // Product Title
            Text(
              'Product Title',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: titleController,
              enabled: !isLoading,
              decoration: InputDecoration(
                hintText: 'e.g., Fresh Tomatoes',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 20),

            // Category
            Text(
              'Category',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedCategory,
              items: categories.map((cat) {
                return DropdownMenuItem(value: cat, child: Text(cat));
              }).toList(),
              onChanged: isLoading ? null : (value) => setState(() => selectedCategory = value),
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 20),

            // Description
            Text(
              'Description',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: descriptionController,
              enabled: !isLoading,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Describe your product...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 20),

            // Product Type
            Text(
              'Sale Type',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedType,
              items: types.map((type) {
                return DropdownMenuItem(value: type, child: Text(type));
              }).toList(),
              onChanged: isLoading ? null : (value) => setState(() => selectedType = value),
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 20),

            // Auction Duration (if Auction selected)
            if (selectedType == 'Auction')
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Auction Duration (Hours)',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: auctionHoursController,
                    enabled: !isLoading,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'Enter hours (1-720)',
                      helperText: 'How long should the auction last? (1 hour to 30 days)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),

            // Price
            Text(
              'Price (\$)',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: priceController,
              enabled: !isLoading,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Enter price',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 20),

            // Quantity
            Text(
              'Quantity (Units)',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: quantityController,
              enabled: !isLoading,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Enter quantity',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 32),

            // Create Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _handleCreateProduct,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Create Product',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
