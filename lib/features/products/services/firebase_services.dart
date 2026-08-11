import 'dart:convert';
import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_project/features/products/models/product_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseServices {

  Future<bool> addProductToFirebase({
    required ProductModel product,
    required File imageFile,
    required String userId,
  }) async {
    try {
      final imageBytes = await imageFile.readAsBytes();

      final originalImage = img.decodeImage(imageBytes);

      if (originalImage == null) {
        print('Could not read image');
        return false;
      }

      final resizedImage = img.copyResize(originalImage, width: 800);

      final compressedBytes = img.encodeJpg(resizedImage, quality: 70);

      final base64Image = base64Encode(compressedBytes);

      if (base64Image.length > 700000) {
        print('Image is still too large for Firestore');
        return false;
      }

      final productData = product.toJson();

      // Put Base64 image in thumbnail
      productData['thumbnail'] = base64Image;

      // Add user ID
      productData['userId'] = userId;

      // Created time
      productData['createdAt'] = FieldValue.serverTimestamp();

      await FirebaseFirestore.instance.collection('products').add(productData);

      return true;
    } catch (e) {
      print('Error adding product: $e');
      return false;
    }
  }

  Stream<List<ProductModel>> getProductsFromFirebase() {
    final User? currentUser = FirebaseAuth.instance.currentUser;

 if (currentUser == null) {
    return Stream.value(<ProductModel>[]);
  }
  return  FirebaseFirestore.instance
        .collection('products')
        .where('userId', isEqualTo: currentUser.uid)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();

            return ProductModel.fromJson({
              ...data, 
              'id': doc.id
            });
          }).toList();
        });
        
  }
  
}