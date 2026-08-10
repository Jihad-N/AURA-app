import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_project/core/theme/app_colors.dart';
import 'package:ecommerce_project/features/auth/services/auth_service.dart';
import 'package:ecommerce_project/shared/widgets/aura_logo.dart';
import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Function() onNotifi;
  final Function() onLogOut;
  final Function() onProfile;
  const CustomAppBar({
    super.key,
    required this.onNotifi,
    required this.onLogOut,
    required this.onProfile,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      leading: Padding(
        padding: const EdgeInsets.all(6.0),
        child: GestureDetector(
          onTap: onProfile,
          child: StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(AuthService().currentUser?.uid)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const CircularProgressIndicator();
              }

              if (!snapshot.hasData || !snapshot.data!.exists) {
                return const CircleAvatar(
                  radius: 50,
                  backgroundColor: AppColors.onBackground,
                  child: Icon(Icons.person, color: AppColors.primary),
                );
              }

              var userData = snapshot.data!.data() as Map<String, dynamic>?;
              String? imageUrl = userData?['profileImageUrl'];
              return imageUrl != null
                  ? CircleAvatar(
                      radius: 50,
                      backgroundImage: NetworkImage(imageUrl),
                    )
                  : CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.onBackground,
                      child: Icon(Icons.person, color: AppColors.primary),
                    );
            },
          ),
        ),
      ),
      title: AuraLogo(),
      centerTitle: true,
      actions: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: IconButton(
            onPressed: onNotifi,
            icon: Icon(Icons.notifications_none, color: AppColors.darkPrimary),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: IconButton(
            onPressed: onLogOut,
            icon: Icon(Icons.logout_outlined),
          ),
        ),
      ],
    );
  }
}
