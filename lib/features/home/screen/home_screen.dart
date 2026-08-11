import 'package:ecommerce_project/core/routes/app_routes.dart';
import 'package:ecommerce_project/core/theme/app_colors.dart';
import 'package:ecommerce_project/core/theme/app_text_styles.dart';
import 'package:ecommerce_project/features/auth/services/auth_service.dart';
import 'package:ecommerce_project/features/favorite/screens/favorites_manager.dart';
import 'package:ecommerce_project/features/home/widgets/home_carousel.dart';
import 'package:ecommerce_project/features/products/models/product_model.dart';
import 'package:ecommerce_project/features/products/screens/product_detail.dart';
import 'package:ecommerce_project/features/products/widgets/product_card.dart';
import 'package:ecommerce_project/features/profile/services/profile_services.dart';
import 'package:ecommerce_project/shared/widgets/custom_app_bar.dart';
import 'package:ecommerce_project/shared/widgets/custom_bottom_nav_bar.dart';
import 'package:ecommerce_project/shared/widgets/custom_icon_btn_outlined.dart';
import 'package:flutter/material.dart';
import 'package:ecommerce_project/features/products/services/product_services.dart';

class CollectionItem {
  final String title;
  final String img;

  CollectionItem({required this.title, required this.img});
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final authService = AuthService();
  String userId = AuthService().currentUser!.uid;

  late Future<List<ProductModel>> _productsFuture;

  final List<String> _images = [
    'assets/images/home-page-img.png',
    'assets/images/ring.png',
    'assets/images/earing.png',
  ];

  final List<CollectionItem> _collections = [
    CollectionItem(title: 'Watches', img: 'assets/images/Watches.png'),
    CollectionItem(title: 'Rings', img: 'assets/images/Rings.png'),
    CollectionItem(title: 'Nexklaces', img: 'assets/images/Necklaces.png'),
    CollectionItem(title: 'Earings', img: 'assets/images/earrings.png'),
  ];
  @override
  void initState() {
    super.initState();
    _productsFuture = ProductServices().getProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: CustomBottomNavBar(currentIndex: 0),
      appBar: CustomAppBar(
        onNotifi: () {},
        onLogOut: () {
          AuthService().logout();
          Navigator.pushReplacementNamed(context, AppRoutes.login);
        },
        onProfile: () async {
          await ProfileServices().uploadAndSaveProfileImage(userId);
        },
      ),
      body: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          color: AppColors.background,
          child: Column(
            children: [
              HomeCarousel(
                images: _images,
                currentIndex: _currentIndex,
                onPageChanged: (index) => setState(() => _currentIndex = index),
              ),
              Container(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).pushNamed(AppRoutes.myProducts);
                      },
                      child: Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.darkPrimary),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Text(
                          'View My Products',
                          style: AppTextStyles.bLabelSmall,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Text('Collections', style: AppTextStyles.bLabelMedium),
                      ],
                    ),
                    SizedBox(
                      height: 120,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _collections.length,
                        itemBuilder: (BuildContext context, int index) {
                          final item = _collections[index];
                          return Padding(
                            padding: const EdgeInsets.only(
                              right: 8.0,
                              left: 8.0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                CustomIconBtnOutlined(
                                  img: item.img,
                                  onpressed: () {
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.productList,
                                    );
                                  },
                                ),
                                SizedBox(height: 10),
                                Text(
                                  item.title,
                                  style: AppTextStyles.bodyLarge,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                    FutureBuilder<List<ProductModel>>(
                      future: _productsFuture,
                      builder: (context, AsyncSnapshot<dynamic> snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Center(child: CircularProgressIndicator());
                        } else if (snapshot.hasError) {
                          return Center(
                            child: Text('Error : ${snapshot.error}'),
                          );
                        } else if (!snapshot.hasData ||
                            snapshot.data!.isEmpty) {
                          return Center(child: Text('No Products Available '));
                        }
                        final List<ProductModel> products = snapshot.data;

                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.only(top: 12),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.78,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            final product = products[index];
                            final isFav = FavoritesManager.favoritesList.any(
                              (item) => item.id == product.id,
                            );
                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ProductDetail(product: product),
                                  ),
                                );
                              },
                              child: ProductCard(
                                image: product.thumbnail,
                                name: product.name,
                                price: product.price,
                                icon: Icon(
                                  isFav
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  size: 16,
                                  color: isFav
                                      ? Colors.red
                                      : AppColors.inverseSurface,
                                ),
                                onFavPressed: () {
                                  setState(() {
                                    if (isFav) {
                                      FavoritesManager.favoritesList
                                          .removeWhere(
                                            (item) => item.id == product.id,
                                          );
                                    } else {
                                      FavoritesManager.favoritesList.add(
                                        product,
                                      );
                                    }
                                  });
                                },
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
