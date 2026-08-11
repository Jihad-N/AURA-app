import 'package:ecommerce_project/core/helper/show_success_snack_bar.dart';
import 'package:ecommerce_project/core/routes/app_routes.dart';
import 'package:ecommerce_project/core/theme/app_colors.dart';
import 'package:ecommerce_project/core/theme/app_text_styles.dart';
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:flutter/material.dart';

class CustomBottomNavBar extends StatefulWidget {
  final int currentIndex;
  const CustomBottomNavBar({super.key, required this.currentIndex});

  @override
  State<CustomBottomNavBar> createState() => _CustomBottomNavBarState();
}

class _CustomBottomNavBarState extends State<CustomBottomNavBar> {
  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: widget.currentIndex,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textSecondary,
      items: [
        BottomNavigationBarItem(
          label: 'Home',
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
        ),
        BottomNavigationBarItem(
          label: 'Cart',
          icon: Icon(Icons.shopping_bag_outlined),
          activeIcon: Icon(Icons.shopping_bag),
        ),
        BottomNavigationBarItem(
          label: 'Favourites',
          icon: Icon(Icons.favorite_border),
          activeIcon: Icon(Icons.favorite),
        ),
        BottomNavigationBarItem(
          label: 'Add',
          icon: Icon(Icons.add_box_outlined),
          activeIcon: Icon(Icons.add_box),
        ),
        BottomNavigationBarItem(
          label: 'Profile',
          icon: Icon(Icons.person_2_outlined),
          activeIcon: Icon(Icons.person_2),
        ),
      ],
      onTap: (int index) {
        if (index == widget.currentIndex) return;
        switch (index) {
          case 0:
            Navigator.pushReplacementNamed(context, AppRoutes.home);
            break;
          case 1:
            Navigator.pushNamed(context, AppRoutes.cart);
            break;
          case 2:
            Navigator.pushNamed(context, AppRoutes.favorite).then((_) {
              setState(() {});
            });
            break;
          case 3:
            Navigator.pushNamed(context, AppRoutes.addProduct);
            break;
          case 4:
            Navigator.push(
              context,
              MaterialPageRoute<ProfileScreen>(
                builder: (context) => ProfileScreen(
                  appBar: AppBar(title: const Text('User Profile')),
                  actions: [
                    SignedOutAction((context) {
                      Navigator.of(
                        context,
                      ).pushReplacementNamed(AppRoutes.login);
                    }),
                    AuthStateChangeAction<CredentialLinked>((context, state) {
                      showSuccessSnackBar(
                        context,
                        'Provider sucessfully linked!',
                      );
                    }),
                  ],
                  
                ),
              ),
            );
            break;
        }
      },
    );
  }
}
