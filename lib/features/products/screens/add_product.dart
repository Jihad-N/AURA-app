import 'dart:io';

import 'package:ecommerce_project/core/helper/show_error_snack_bar.dart';
import 'package:ecommerce_project/core/helper/show_success_snack_bar.dart';
import 'package:ecommerce_project/core/theme/app_colors.dart';
import 'package:ecommerce_project/core/theme/app_text_styles.dart';
import 'package:ecommerce_project/core/utils/validator.dart';
import 'package:ecommerce_project/features/home/widgets/custom_dark_txt_btn.dart';
import 'package:ecommerce_project/features/products/models/product_model.dart';
import 'package:ecommerce_project/features/products/services/firebase_services.dart';
import 'package:ecommerce_project/features/products/services/product_services.dart';
import 'package:ecommerce_project/shared/widgets/custom_bottom_nav_bar.dart';
import 'package:ecommerce_project/shared/widgets/custom_form_label.dart';
import 'package:ecommerce_project/shared/widgets/custom_simple_app_bar.dart';
import 'package:ecommerce_project/shared/widgets/custom_text_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddProduct extends StatefulWidget {
  static final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  const AddProduct({super.key});

  @override
  State<AddProduct> createState() => _AddProductState();
}

class _AddProductState extends State<AddProduct> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  TextEditingController _MaterialController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();

  // ignore: unused_field
  String? _selectedCategory;
  final List<String> _categoryOptions = [
    'Rings',
    'Earings',
    'Necklaces',
    'Watches',
  ];
  final List<String> _selectedMaterials = [];
  final int currentIndex = 3;

  File? _selectedImage;
  bool _isLoading = false;

  Future<void> _pickImage() async {
    final XFile? image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  late final product = ProductModel(
    name: _nameController.text.trim(),
    description: _descController.text.trim(),
    price: double.parse(_priceController.text),
    stock: int.parse(_stockController.text),
    category: _categoryController.text.trim(),
    thumbnail: '',
    material: _MaterialController.text,
  );
  Future<void> _submitProduct() async {
    final User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      showErrorSnackBar(context, 'Please login first.');
      return;
    }

    if (_selectedImage == null) {
      showErrorSnackBar(context, 'Please select an image.');
      return;
    }

    final double? price = double.tryParse(_priceController.text);
    final int? stock = int.tryParse(_stockController.text);

    if (price == null) {
      showErrorSnackBar(context, 'Please enter a valid price.');
      return;
    }

    if (stock == null) {
      showErrorSnackBar(context, 'Please enter a valid stock amount.');
      return;
    }

    try {
      setState(() {
        _isLoading = true;
      });

      final bool success = await FirebaseServices().addProductToFirebase(
        product: product,
        imageFile: _selectedImage!,
        userId: currentUser.uid,
      );

      if (success) {
        showSuccessSnackBar(context, 'Product added successfully!');

        _nameController.clear();
        _categoryController.clear();
        _priceController.clear();
        _descController.clear();
        _MaterialController.clear();
        _stockController.clear();

        setState(() {
          _selectedImage = null;
        });
      } else {
        showErrorSnackBar(
          context,
          'Could not add product. The image may be too large.',
        );
      }
    } catch (e) {
      print('Submit error: $e');

      showErrorSnackBar(context, 'Something went wrong: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: SimpleCustomAppBar(),
      bottomNavigationBar: CustomBottomNavBar(currentIndex: currentIndex),
      body: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height,
          ),
          child: Container(
            width: double.infinity,
            color: AppColors.background,
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('New Inventory', style: AppTextStyles.headlineSmall),
                Text(
                  'Document your latest exquisite acquisition to the Lumina catalog.',
                  style: AppTextStyles.bodyLarge,
                ),
                Container(
                  height: 300,
                  width: 400,
                  decoration: BoxDecoration(
                    color: AppColors.outlineVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _selectedImage != null
                      ? Image.file(_selectedImage!, fit: BoxFit.cover)
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: () {
                                _pickImage();
                              },
                              child: Container(
                                margin: EdgeInsets.all(5),
                                padding: EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.outline,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.add_a_photo_outlined,
                                  size: 30,
                                ),
                              ),
                            ),
                            Text(
                              'UPLOAD PRODUCT VISUAL',
                              style: AppTextStyles.labelMedium,
                            ),
                            Text(
                              'High-resolution recommended (JPG, PNG)',
                              style: AppTextStyles.bodyMedium,
                            ),
                          ],
                        ),
                ),
                Form(
                  key: AddProduct._formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 10),
                      FormFieldLabel(text: 'PRODUCT NAME'),
                      CustomTextFormField(
                        hintText: 'e.g. OMEGA Speedmaster \'57',
                        isObsecureText: false,
                        icon: Icon(null),
                        controller: _nameController,
                        validator: AppValidators.validateName,
                      ),
                      SizedBox(height: 10),
                      FormFieldLabel(text: 'CATEGORY'),
                      DropdownMenu<String>(
                        controller: _categoryController,
                        width: 400,
                        hintText: 'Select heritage class',
                        enableSearch: true,
                        requestFocusOnTap: true,
                        onSelected: (String? value) {
                          setState(() {
                            _selectedCategory = value;
                          });
                        },
                        dropdownMenuEntries: _categoryOptions
                            .map<DropdownMenuEntry<String>>((String option) {
                              return DropdownMenuEntry<String>(
                                value: option,
                                label: option,
                              );
                            })
                            .toList(),
                      ),
                      SizedBox(height: 10),
                      FormFieldLabel(text: 'MARKET VALUE'),
                      CustomTextFormField(
                        keyboardtype: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        hintText: '\$  0.00',
                        isObsecureText: false,
                        icon: Icon(null),
                        controller: _priceController,
                        validator: AppValidators.validatePrice,
                      ),
                      FormFieldLabel(text: 'STOCK'),
                      CustomTextFormField(
                        keyboardtype: TextInputType.numberWithOptions(
                          decimal: false,
                        ),
                        hintText: '0',
                        isObsecureText: false,
                        icon: Icon(null),
                        controller: _stockController,
                        validator: AppValidators.validatePrice,
                      ),
                      FormFieldLabel(text: 'PRIMARY MATERIALS'),
                      PopupMenuButton<void>(
                        offset: const Offset(0, 50),
                        itemBuilder: (BuildContext context) {
                          final List<String> _options = [
                            '18K Gold',
                            'Platinum',
                            'Diamond',
                            'Sapphire',
                            'Silver',
                            'other',
                          ];
                          return _options.map((option) {
                            return PopupMenuItem<void>(
                              enabled: false,
                              child: StatefulBuilder(
                                builder: (context, menuSetState) {
                                  final isSelected = _selectedMaterials
                                      .contains(option);

                                  return CheckboxListTile(
                                    title: Text(option),
                                    value: isSelected,
                                    contentPadding: EdgeInsets.zero,
                                    onChanged: (bool? checked) {
                                      setState(() {
                                        if (checked == true) {
                                          _selectedMaterials.add(option);
                                        } else {
                                          _selectedMaterials.remove(option);
                                        }
                                      });
                                      menuSetState(() {});
                                      _MaterialController =
                                          TextEditingController(
                                            text: _selectedMaterials.join(', '),
                                          );
                                    },
                                  );
                                },
                              ),
                            );
                          }).toList();
                        },
                        child: IgnorePointer(
                          child: CustomTextFormField(
                            controller: _MaterialController,
                            hintText: 'Select Materials',
                            isObsecureText: false,
                            icon: Icon(Icons.arrow_drop_down),
                          ),
                        ),
                      ),
                      FormFieldLabel(text: 'ARTISANAL DESCRIPTION'),
                      TextFormField(
                        controller: _descController,
                        maxLines: 5,
                        minLines: 3,
                        keyboardType: TextInputType.multiline,
                        textInputAction: TextInputAction.newline,
                        validator: (value) => AppValidators.validateText(
                          value,
                          fieldName: 'Description',
                          minLength: 10,
                          maxLength: 500,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          hintText: 'Enter product description',
                        ),
                      ),
                      Center(
                        child: _isLoading
                            ? CircularProgressIndicator()
                            : CustomDarkTxtBtn(
                                txt: 'SAVE MASTERPIECE',
                                onPressed: _submitProduct,
                              ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 50),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> addProductToApi() async {
    final newProduct = ProductModel(
      name: _nameController.text,
      description: _descController.text,
      price: double.parse(_priceController.text),
      category: _categoryController.text,
      thumbnail: 'thumbnail',
      material: _MaterialController.text,
    );
    try {
      await ProductServices().createProduct(newProduct);
      showSuccessSnackBar(context, 'Product added successfully');
    } catch (e) {
      showErrorSnackBar(context, 'Something get Wrong');
    }
  }
}
