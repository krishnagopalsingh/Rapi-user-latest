import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../common/common.dart';
import '../../../../core/utils/custom_loader.dart';
import '../../../../core/utils/custom_text.dart';
import '../../../../core/utils/custom_textfield.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../loading/application/loader_bloc.dart';
import '../../application/auth_bloc.dart';
import '../widgets/select_country_widget.dart';
import 'refferal_page.dart';

class RegisterPage extends StatelessWidget {
  static const String routeName = '/registerPage';
  final RegisterPageArguments arg;
  const RegisterPage({super.key, required this.arg});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return BlocProvider(
      create: (context) => AuthBloc()
        ..add(GetDirectionEvent())
        ..add(RegisterPageInitEvent(arg: arg)),
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthInitialState) {
            CustomLoader.loader(context);
          }
          if (state is AuthDataLoadingState) {
            CustomLoader.loader(context);
          }
          if (state is AuthDataSuccessState) {
            CustomLoader.dismiss(context);
          }
          if (state is LoginSuccessState) {
            context.read<LoaderBloc>().add(UpdateUserLocationEvent());
            if (arg.isRefferalEarnings == 1) {
              Navigator.pushNamedAndRemoveUntil(
                  context, RefferalPage.routeName, (route) => false);
            } else {
              Navigator.pushNamedAndRemoveUntil(
                  context, HomePage.routeName, (route) => false);
            }
          }
        },
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            return GestureDetector(
              onTap: () {
                FocusScope.of(context).requestFocus(FocusNode());
              },
              child: Directionality(
                textDirection: context.read<AuthBloc>().textDirection == 'rtl'
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: SafeArea(
                  child: Scaffold(
                    backgroundColor: const Color(0xFFFAFAFA),
                    body: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFFFFFFFF),
                            Color(0xFFF8F9FA),
                            Color(0xFFF1F3F4),
                          ],
                          stops: [0.0, 0.5, 1.0],
                        ),
                      ),
                      child: SafeArea(
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Form(
                              key: context.read<AuthBloc>().formKey,
                              child: Column(
                                children: [
                                  const SizedBox(height: 20),

                                  // Modern Header Card
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(24),
                                      border: Border.all(
                                        color: Colors.grey.withOpacity(0.1),
                                        width: 1,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.05),
                                          blurRadius: 20,
                                          offset: const Offset(0, 10),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      children: [
                                        // Back button and title row
                                        Row(
                                          children: [
                                            InkWell(
                                              onTap: () =>
                                                  Navigator.pop(context),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.all(12),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey
                                                      .withOpacity(0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(16),
                                                  border: Border.all(
                                                    color: Colors.grey
                                                        .withOpacity(0.2),
                                                  ),
                                                ),
                                                child: const Icon(
                                                  Icons.arrow_back_ios_new,
                                                  size: 18,
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ),
                                            const Spacer(),
                                            MyText(
                                              text:
                                                  AppLocalizations.of(context)!
                                                      .register,
                                              textStyle: Theme.of(context)
                                                  .textTheme
                                                  .headlineSmall!
                                                  .copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.black,
                                                    letterSpacing: 0.5,
                                                  ),
                                            ),
                                            const Spacer(),
                                            const SizedBox(
                                                width: 48), // Balance
                                          ],
                                        ),

                                        const SizedBox(height: 30),

                                        // Profile Picture Section
                                        buildProfilePictureSection(
                                            size, context),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 30),

                                  // Form Fields
                                  buildSimpleFormField(
                                    context,
                                    AppLocalizations.of(context)!.name,
                                    buildUserNameField(context),
                                    Icons.person_outline,
                                  ),

                                  const SizedBox(height: 20),

                                  buildSimpleFormField(
                                    context,
                                    AppLocalizations.of(context)!.mobile,
                                    buildMobileField(context, size),
                                    Icons.phone_outlined,
                                  ),

                                  const SizedBox(height: 20),

                                  buildSimpleFormField(
                                    context,
                                    '${AppLocalizations.of(context)!.email} (optional)',
                                    buildEmailField(context),
                                    Icons.email_outlined,
                                  ),

                                  const SizedBox(height: 20),

                                  buildSimpleFormField(
                                    context,
                                    AppLocalizations.of(context)!.gender,
                                    buildDropDownGenderField(context),
                                    Icons.person_outline,
                                  ),

                                  const SizedBox(height: 20),

                                  buildSimpleFormField(
                                    context,
                                    AppLocalizations.of(context)!.password,
                                    buildPasswordField(context, size),
                                    Icons.lock_outline,
                                  ),

                                  const SizedBox(height: 40),

                                  // Floating Action Button
                                  buildFloatingButton(context),

                                  const SizedBox(height: 40),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget buildSimpleFormField(
      BuildContext context, String label, Widget field, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MyText(
          text: label,
          textStyle: Theme.of(context).textTheme.titleMedium!.copyWith(
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        field,
      ],
    );
  }

  Widget buildProfilePictureSection(Size size, BuildContext context) {
    return Column(
      children: [
        Stack(
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey.shade100,
                border: Border.all(
                  color: AppColors.primary,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 57,
                backgroundColor: Colors.grey.shade100,
                backgroundImage:
                    context.read<AuthBloc>().profileImage.isNotEmpty
                        ? FileImage(File(context.read<AuthBloc>().profileImage))
                        : const AssetImage(AppImages.defaultProfile),
                child: context.read<AuthBloc>().profileImage.isEmpty
                    ? Icon(
                        Icons.person,
                        size: 50,
                        color: Colors.grey.shade400,
                      )
                    : null,
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: InkWell(
                onTap: () {
                  _showImageSourceSheet(context);
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary,
                    border: Border.all(
                      color: Colors.white,
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        MyText(
          text: 'Add Profile Picture',
          textStyle: Theme.of(context).textTheme.titleMedium!.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
        ),
        const SizedBox(height: 4),
        MyText(
          text: 'Tap to change your profile picture',
          textStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w400,
              ),
        ),
      ],
    );
  }

  Widget buildFloatingButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            if (context.read<AuthBloc>().formKey.currentState!.validate() &&
                !context.read<AuthBloc>().isLoading) {
              context.read<AuthBloc>().add(RegisterUserEvent(
                  userName: context.read<AuthBloc>().rUserNameController.text,
                  mobileNumber: context.read<AuthBloc>().rMobileController.text,
                  emailAddress: context.read<AuthBloc>().rEmailController.text,
                  password: context.read<AuthBloc>().rPasswordController.text,
                  countryCode: context.read<AuthBloc>().countryCode,
                  gender: context.read<AuthBloc>().selectedGender,
                  profileImage: context.read<AuthBloc>().profileImage,
                  context: context));
            }
          },
          child: Center(
            child: context.read<AuthBloc>().isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.white,
                      ),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      MyText(
                        text: AppLocalizations.of(context)!.register,
                        textStyle:
                            Theme.of(context).textTheme.titleMedium!.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.arrow_forward,
                        color: Colors.white,
                        size: 20,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget buildPasswordField(BuildContext context, Size size) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.grey.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: CustomTextField(
        controller: context.read<AuthBloc>().rPasswordController,
        filled: false,
        obscureText: !context.read<AuthBloc>().showPassword,
        hintText: AppLocalizations.of(context)!.enterYourPassword,
        hintTextStyle: TextStyle(color: Colors.grey.shade500),
        style: const TextStyle(color: Colors.black),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        focusedBorder: InputBorder.none,
        enabledBorder: InputBorder.none,
        prefixIcon: Padding(
          padding: const EdgeInsets.all(16),
          child: Icon(
            Icons.lock_outline,
            color: Colors.grey.shade500,
            size: 20,
          ),
        ),
        suffixConstraints: BoxConstraints(maxWidth: size.width * 0.2),
        suffixIcon: InkWell(
          onTap: () {
            context.read<AuthBloc>().add(ShowPasswordIconEvent(
                showPassword: context.read<AuthBloc>().showPassword));
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: !context.read<AuthBloc>().showPassword
                ? Icon(
                    Icons.visibility_off_outlined,
                    color: Colors.grey.shade500,
                    size: 20,
                  )
                : const Icon(
                    Icons.visibility,
                    color: AppColors.primary,
                    size: 20,
                  ),
          ),
        ),
        validator: (value) {
          if (value!.isEmpty) {
            return AppLocalizations.of(context)!.enterPassword;
          } else if (value.length < 8) {
            return AppLocalizations.of(context)!.minPassRequired;
          } else {
            return null;
          }
        },
      ),
    );
  }

  Widget buildEmailField(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.grey.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: CustomTextField(
        controller: context.read<AuthBloc>().rEmailController,
        enabled: !context.read<AuthBloc>().isLoginByEmail,
        filled: false,
        fillColor: context.read<AuthBloc>().isLoginByEmail
            ? Colors.grey.withOpacity(0.05)
            : null,
        hintText: 'Enter your email address (optional)',
        hintTextStyle: TextStyle(color: Colors.grey.shade500),
        style: const TextStyle(color: Colors.black),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        focusedBorder: InputBorder.none,
        enabledBorder: InputBorder.none,
        prefixIcon: Padding(
          padding: const EdgeInsets.all(16),
          child: Icon(
            Icons.email_outlined,
            color: Colors.grey.shade500,
            size: 20,
          ),
        ),
        validator: (value) {
          if (value!.isNotEmpty && !AppValidation.emailValidate(value)) {
            return AppLocalizations.of(context)!.validEmail;
          } else {
            return null;
          }
        },
      ),
    );
  }

  Widget buildMobileField(BuildContext context, Size size) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.grey.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: CustomTextField(
        controller: context.read<AuthBloc>().rMobileController,
        filled: false,
        fillColor: !context.read<AuthBloc>().isLoginByEmail
            ? Colors.white.withOpacity(0.05)
            : null,
        enabled: context.read<AuthBloc>().isLoginByEmail,
        hintText: AppLocalizations.of(context)!.enterYourMobile,
        hintTextStyle: TextStyle(color: Colors.grey.shade500),
        style: const TextStyle(color: Colors.black),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        focusedBorder: InputBorder.none,
        enabledBorder: InputBorder.none,
        keyboardType: TextInputType.number,
        prefixConstraints: BoxConstraints(maxWidth: size.width * 0.25),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 16, right: 8),
          child: InkWell(
            onTap: () {
              showModalBottomSheet(
                isScrollControlled: true,
                enableDrag: true,
                context: context,
                builder: (cont) {
                  return SelectCountryWidget(
                      countries: arg.countryList, cont: context);
                },
              );
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 24,
                  width: 32,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: CachedNetworkImage(
                      imageUrl: context.read<AuthBloc>().flagImage,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: Colors.white,
                        child: const Center(
                          child: SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.5,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.white,
                        child: Icon(
                          Icons.flag,
                          size: 12,
                          color: Colors.white.withOpacity(0.6),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                MyText(
                  text: context.read<AuthBloc>().dialCode,
                  textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 1,
                  height: 20,
                  color: Colors.white.withOpacity(0.3),
                ),
              ],
            ),
          ),
        ),
        validator: (value) {
          if (value!.isNotEmpty && !AppValidation.mobileNumberValidate(value)) {
            return AppLocalizations.of(context)!.validMobile;
          } else if (value.isEmpty) {
            return AppLocalizations.of(context)!.enterMobile;
          } else {
            return null;
          }
        },
      ),
    );
  }

  Widget buildUserNameField(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.grey.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: CustomTextField(
        controller: context.read<AuthBloc>().rUserNameController,
        filled: false,
        hintText: AppLocalizations.of(context)!.enterYourName,
        hintTextStyle: TextStyle(color: Colors.grey.shade500),
        style: const TextStyle(color: Colors.black),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        focusedBorder: InputBorder.none,
        enabledBorder: InputBorder.none,
        prefixIcon: Padding(
          padding: const EdgeInsets.all(16),
          child: Icon(
            Icons.person_outline,
            color: Colors.grey.shade500,
            size: 20,
          ),
        ),
        validator: (value) {
          if (value!.isEmpty) {
            return AppLocalizations.of(context)!.enterUserName;
          } else {
            return null;
          }
        },
      ),
    );
  }

  Widget buildDropDownGenderField(BuildContext context) {
    List<String> showGenderList = [
      AppLocalizations.of(context)!.male,
      AppLocalizations.of(context)!.female,
      AppLocalizations.of(context)!.preferNotSay,
    ];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.grey.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: DropdownButtonFormField(
        isExpanded: true,
        decoration: InputDecoration(
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          hintText: '',
          filled: false,
          border: InputBorder.none,
          errorStyle: TextStyle(
            color: AppColors.red,
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: AppColors.red, width: 1.5),
            borderRadius: BorderRadius.circular(20),
          ),
          errorBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: AppColors.red, width: 1.5),
            borderRadius: BorderRadius.circular(20),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            borderRadius: BorderRadius.circular(20),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: Colors.grey.withOpacity(0.3),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        hint: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Icon(
                Icons.person_outline,
                color: Colors.grey.shade500,
                size: 20,
              ),
            ),
            Text(
              AppLocalizations.of(context)!.selectGender,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Colors.grey.shade500,
                  ),
            ),
          ],
        ),
        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              color: Colors.black,
            ),
        dropdownColor: Colors.white,
        icon: Icon(
          Icons.keyboard_arrow_down,
          color: Colors.grey.shade500,
        ),
        iconSize: 24,
        elevation: 8,
        onChanged: (newValue) {
          int index = showGenderList.indexOf(newValue.toString());
          if (index != -1) {
            String codedValue = context.read<AuthBloc>().genderList[index];
            context.read<AuthBloc>().selectedGender = codedValue;
          }
        },
        items: showGenderList.map<DropdownMenuItem>((value) {
          return DropdownMenuItem(
            value: value,
            alignment: AlignmentDirectional.centerStart,
            child: MyText(
              text: value,
              textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Colors.black,
                  ),
            ),
          );
        }).toList(),
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: (value) {
          if (context.read<AuthBloc>().selectedGender.isEmpty) {
            return AppLocalizations.of(context)!.requiredField;
          } else {
            return null;
          }
        },
      ),
    );
  }

  void _showImageSourceSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          border: Border.all(
            color: Colors.white,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                const SizedBox(height: 24),

                // Title
                MyText(
                  text: 'Select Photo Source',
                  textStyle: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                ),

                const SizedBox(height: 24),

                // Camera option
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    context
                        .read<AuthBloc>()
                        .add(ImageUpdateEvent(source: ImageSource.camera));
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        vertical: 16, horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.primary, Color(0xFF00D4AA)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        MyText(
                          text: AppLocalizations.of(context)!.cameraText,
                          textStyle:
                              Theme.of(context).textTheme.titleMedium!.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Gallery option
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    context
                        .read<AuthBloc>()
                        .add(ImageUpdateEvent(source: ImageSource.gallery));
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        vertical: 16, horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.primary, Color(0xFF00D4AA)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.photo_library,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        MyText(
                          text: AppLocalizations.of(context)!.galleryText,
                          textStyle:
                              Theme.of(context).textTheme.titleMedium!.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
