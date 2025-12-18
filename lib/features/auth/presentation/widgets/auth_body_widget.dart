import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../common/common.dart';
import '../../../../core/utils/custom_text.dart';
import '../../../language/presentation/page/choose_language_page.dart';
import '../../application/auth_bloc.dart';

class AuthBodyWidget extends StatelessWidget {
  final BuildContext cont;
  const AuthBodyWidget({super.key, required this.cont});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: cont.read<AuthBloc>(),
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFF8FFFE), Color(0xFFE8F5F0)],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 16,
                ),
                child: Column(
                  children: [
                    // Header with language selector
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // App logo or title
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: MyText(
                            text: 'Rapirun',
                            textStyle: Theme.of(context)
                                .textTheme
                                .titleMedium!
                                .copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                          ),
                        ),
                        // Language selector
                        InkWell(
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              ChooseLanguagePage.routeName,
                              arguments: ChooseLanguageArguments(
                                isInitialLanguageChange: false,
                              ),
                            ).then((value) {
                              if (!context.mounted) return;
                              context.read<AuthBloc>().add(GetDirectionEvent());
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.primary.withOpacity(0.2),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                MyText(
                                  text: context
                                      .read<AuthBloc>()
                                      .languageCode
                                      .toUpperCase(),
                                  textStyle: Theme.of(context)
                                      .textTheme
                                      .bodySmall!
                                      .copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary,
                                      ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.language_outlined,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Main content area
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Welcome illustration
                          Container(
                            width: 200,
                            height: 200,
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: AssetImage("assets/images/logo1.png"),
                                fit: BoxFit.cover,
                              ),
                              color: const Color(0xFFFFC609),
                              shape: BoxShape.circle,
                            ),
                          ),

                          const SizedBox(height: 300),

                          // Welcome text
                          MyText(
                            text: 'Welcome Back!',
                            textStyle: Theme.of(context)
                                .textTheme
                                .headlineMedium!
                                .copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.black,
                                ),
                          ),

                          const SizedBox(height: 12),

                          MyText(
                            text: 'Sign in to continue your journey',
                            textStyle:
                                Theme.of(context).textTheme.bodyLarge!.copyWith(
                                      color: AppColors.greyHintColor,
                                      fontWeight: FontWeight.w400,
                                    ),
                          ),

                          const SizedBox(height: 60),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
