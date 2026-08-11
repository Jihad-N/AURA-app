import 'dart:convert';
import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_project/features/products/models/product_model.dart';
// import 'package:firebase_storage/firebase_storage.dart';
import 'package:http/http.dart' as http;

class ProductServices {
  var baseUrl = Uri.parse('https://dummyjson.com');
  var url = Uri.parse('https://dummyjson.com/products');

  Future<List<ProductModel>> getProducts() async {
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final List products = (json['products'] ?? []) as List;

      return products
          .map(
            (product) => ProductModel.fromJson(product as Map<String, dynamic>),
          )
          .toList();
    } else {
      throw Exception('Failed to load products');
    }
  }

  Future<ProductModel?> createProduct(ProductModel product) async {
    final url = Uri.parse('$baseUrl/products');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(product.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return ProductModel.fromJson(responseData);
      } else {
        throw Exception('Prosses Failed: ${response.statusCode}');
      }
    } catch (e) {
      print("Error: $e");
      return null;
    }
  }

  // final FirebaseStorage _storage = FirebaseStorage.instance;

  // Future<bool> addProductToFirebase({
  //   required String title,
  //   required String category,
  //   required double price,
  //   required int stock,
  //   required String material,
  //   required String description,
  //   required File imageFile,
  //   required String userId,
  // }) async {
  //   try {
  //     Reference ref = _storage.ref().child('product_images/${imageFile.path}');
  //     UploadTask imageUpload = ref.putFile(imageFile);
  //     TaskSnapshot snapshot = await imageUpload;
  //     String imageUrl = await snapshot.ref.getDownloadURL();

  //     await FirebaseFirestore.instance.collection('products').add({
  //       'title': title,
  //       'category': category,
  //       'price': price,
  //       'stock':stock,
  //       'description': description,
  //       'material': material,
  //       'thumbnail': imageUrl,
  //       'userId': userId,
  //       'createdAt': FieldValue.serverTimestamp(),
  //     });

  //     return true;
  //   } on Exception catch (e) {
  //     print('error: $e');
  //     return false;
  //   }
  // }


  Future<bool> addProductToFirebase({required ProductModel product,required File imageFile, required String userId,}) async {
    try {
      
      final imageBytes = await imageFile.readAsBytes();

      
      final originalImage = img.decodeImage(imageBytes);

      if (originalImage == null) {
        print('Could not read image');
        return false;
      }

      
      final resizedImage = img.copyResize(
        originalImage,
        width: 800,
      );

      
      final compressedBytes = img.encodeJpg(
        resizedImage,
        quality: 70,
      );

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
}
