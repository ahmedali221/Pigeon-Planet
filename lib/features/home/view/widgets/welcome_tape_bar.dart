import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/viewmodel/auth_bloc.dart';
import '../../../profile/viewmodel/display_name_cubit.dart';
import 'home_welcome_tape.dart';

/// Drop-in [HomeWelcomeTape] that sources its own seller/customer flag and
/// display name from [AuthBloc] and [DisplayNameCubit] — place it as a fixed
/// (non-scrolling) child directly under a page's app bar/header so it stays
/// visible while the rest of the page scrolls.
class WelcomeTapeBar extends StatelessWidget {
  const WelcomeTapeBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (prev, curr) {
        final prevUser = authStateUser(prev);
        final currUser = authStateUser(curr);
        return prevUser?.isSeller != currUser?.isSeller ||
            prevUser?.phoneNumber != currUser?.phoneNumber;
      },
      builder: (context, authState) {
        final user = authStateUser(authState);
        final isSeller = user?.isSeller ?? false;
        return BlocBuilder<DisplayNameCubit, String?>(
          builder: (context, profileDisplayName) {
            final displayName = profileDisplayName?.trim().isNotEmpty == true
                ? profileDisplayName!
                : (user?.phoneNumber.trim() ?? '');
            return HomeWelcomeTape(
              displayName: displayName,
              isSeller: isSeller,
            );
          },
        );
      },
    );
  }
}
