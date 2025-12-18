import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../../../../common/common.dart';
import '../../../../core/utils/custom_dialoges.dart';
import '../../../../core/utils/custom_loader.dart';
import '../../../../core/utils/custom_text.dart';
import '../../../../core/utils/custom_textfield.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../loading/application/loader_bloc.dart';
import '../../application/auth_bloc.dart';
import 'forgot_password_page.dart';
import 'register_page.dart';

class VerifyPage extends StatefulWidget {
  static const String routeName = '/verifyPage';
  final VerifyArguments arg;
  const VerifyPage({super.key, required this.arg});

  @override
  State<VerifyPage> createState() => _VerifyPageState();
}

class _VerifyPageState extends State<VerifyPage>
    with SingleTickerProviderStateMixin {
  Timer? timer;
  timerCount(BuildContext cont,
      {required int duration, bool? isCloseTimer}) async {
    int count = duration;

    if (isCloseTimer == null) {
      timer = Timer.periodic(const Duration(seconds: 1), (t) {
        count--;
        if (count <= 0) {
          timer?.cancel();
        }
        cont.read<AuthBloc>().add(VerifyTimerEvent(duration: count));
      });
    }

    if (isCloseTimer != null && isCloseTimer) {
      timer?.cancel();
      cont.read<AuthBloc>().add(VerifyTimerEvent(duration: 0));
    }
  }

  @override
  void dispose() {
    if (timer != null) {
      timer?.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthBloc()
        ..add(GetDirectionEvent())
        ..add(GetCommonModuleEvent()),
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthInitialState) {
            CustomLoader.loader(context);
          } else if (state is AuthDataLoadingState) {
            CustomLoader.loader(context);
          } else if (state is AuthDataSuccessState) {
            CustomLoader.dismiss(context);
            if (!widget.arg.userExist && widget.arg.isOtpVerify) {
              context.read<AuthBloc>().add(
                    SignInWithOTPEvent(
                      isOtpVerify: widget.arg.isOtpVerify,
                      isForgotPassword: false,
                      mobileOrEmail: widget.arg.mobileOrEmail,
                      dialCode: widget.arg.dialCode,
                      isLoginByEmail: widget.arg.isLoginByEmail,
                      context: context,
                    ),
                  );
              timerCount(context, duration: 60);
            }
          } else if (state is ForgotPasswordOTPSendState) {
            Navigator.pushNamed(
              context,
              ForgotPasswordPage.routeName,
              arguments: ForgotPasswordPageArguments(
                isLoginByEmail: widget.arg.isLoginByEmail,
                contryCode: widget.arg.dialCode,
                countryFlag: widget.arg.countryFlag,
                emailOrMobile: widget.arg.mobileOrEmail,
              ),
            );
          } else if (state is NewUserRegisterState) {
            Navigator.pushNamed(context, RegisterPage.routeName,
                arguments: RegisterPageArguments(
                  isLoginByEmail: widget.arg.isLoginByEmail,
                  dialCode: widget.arg.dialCode,
                  contryCode: widget.arg.countryCode,
                  countryFlag: widget.arg.countryFlag,
                  emailOrMobile: widget.arg.mobileOrEmail,
                  countryList: widget.arg.countryList,
                  isRefferalEarnings: widget.arg.isRefferalEarnings,
                ));
          } else if (state is LoginSuccessState ||
              state is ConfirmMobileOrEmailState) {
            context.read<LoaderBloc>().add(UpdateUserLocationEvent());
            Navigator.pushNamedAndRemoveUntil(
                context, HomePage.routeName, (route) => false);
          } else if (state is LoginFailureState) {
            CustomLoader.dismiss(context);
            // Show popup dialog for wrong password only on this page
            showDialog(
              context: context,
              builder: (context) => CustomSingleButtonDialoge(
                title: AppLocalizations.of(context)!.alert,
                content: AppLocalizations.of(context)!.validPassword,
                btnName: AppLocalizations.of(context)!.okText,
                onTap: () => Navigator.pop(context),
              ),
            );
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
                child: Scaffold(
                  resizeToAvoidBottomInset: true,
                  body: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFFF8FFFE),
                          Color(0xFFE8F5F0),
                        ],
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: MediaQuery.of(context).size.height * 0.02,
                        ),
                        child: Column(
                          children: [
                            // Header section
                            Padding(
                              padding: EdgeInsets.only(
                                top: MediaQuery.of(context).size.height * 0.025,
                                bottom:
                                    MediaQuery.of(context).size.height * 0.025,
                              ),
                              child: Column(
                                children: [
                                  // Back button and title
                                  Row(
                                    children: [
                                      InkWell(
                                        onTap: () => Navigator.pop(context),
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: AppColors.white,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withOpacity(0.05),
                                                blurRadius: 10,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: const Icon(
                                            Icons.arrow_back_ios_new,
                                            size: 20,
                                            color: AppColors.black,
                                          ),
                                        ),
                                      ),
                                      const Spacer(),
                                      MyText(
                                        text:
                                            context.read<AuthBloc>().isOtpVerify
                                                ? 'Verify OTP'
                                                : 'Enter Password',
                                        textStyle: Theme.of(context)
                                            .textTheme
                                            .titleLarge!
                                            .copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.black,
                                            ),
                                      ),
                                      const Spacer(),
                                      const SizedBox(
                                          width: 40), // Balance the back button
                                    ],
                                  ),

                                  SizedBox(
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.025),

                                  // Main icon
                                  Container(
                                    width: MediaQuery.of(context).size.width *
                                        0.25,
                                    height: MediaQuery.of(context).size.width *
                                        0.25,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      context.read<AuthBloc>().isOtpVerify
                                          ? Icons.sms
                                          : Icons.lock,
                                      size: MediaQuery.of(context).size.width *
                                          0.1,
                                      color: AppColors.primary,
                                    ),
                                  ),

                                  SizedBox(
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.025),

                                  // Title
                                  MyText(
                                    text: context.read<AuthBloc>().isOtpVerify
                                        ? 'Enter Verification Code'
                                        : 'Enter Your Password',
                                    textStyle: Theme.of(context)
                                        .textTheme
                                        .headlineSmall!
                                        .copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.black,
                                        ),
                                    textAlign: TextAlign.center,
                                  ),

                                  SizedBox(
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.01),

                                  // Description
                                  MyText(
                                    text: context.read<AuthBloc>().isOtpVerify
                                        ? AppLocalizations.of(context)!
                                            .otpSendContent
                                        : AppLocalizations.of(context)!
                                            .passwordContent,
                                    textAlign: TextAlign.center,
                                    textStyle: Theme.of(context)
                                        .textTheme
                                        .bodyMedium!
                                        .copyWith(
                                          color: AppColors.greyHintColor,
                                          height: 1.4,
                                        ),
                                  ),

                                  SizedBox(
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.02),

                                  // Phone number display
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal:
                                          MediaQuery.of(context).size.width *
                                              0.05,
                                      vertical:
                                          MediaQuery.of(context).size.height *
                                              0.02,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: AppColors.grey.withOpacity(0.2),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.05),
                                          blurRadius: 10,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        if (!widget.arg.isLoginByEmail) ...[
                                          Container(
                                            height: 24,
                                            width: 32,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              border: Border.all(
                                                color: AppColors.grey
                                                    .withOpacity(0.3),
                                              ),
                                            ),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              child: CachedNetworkImage(
                                                imageUrl:
                                                    widget.arg.countryFlag,
                                                fit: BoxFit.cover,
                                                placeholder: (context, url) =>
                                                    Container(
                                                  color: AppColors.grey
                                                      .withOpacity(0.2),
                                                  child: const Center(
                                                    child: SizedBox(
                                                      width: 12,
                                                      height: 12,
                                                      child:
                                                          CircularProgressIndicator(
                                                        strokeWidth: 1.5,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                errorWidget:
                                                    (context, url, error) =>
                                                        Container(
                                                  color: AppColors.grey
                                                      .withOpacity(0.2),
                                                  child: const Icon(
                                                    Icons.flag,
                                                    size: 12,
                                                    color: AppColors.grey,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                        ],
                                        MyText(
                                          text: widget.arg.mobileOrEmail,
                                          textStyle: Theme.of(context)
                                              .textTheme
                                              .titleMedium!
                                              .copyWith(
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.black,
                                              ),
                                        ),
                                        const SizedBox(width: 12),
                                        InkWell(
                                          onTap: () => Navigator.pop(context),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.primary
                                                  .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: MyText(
                                              text:
                                                  AppLocalizations.of(context)!
                                                      .change,
                                              textStyle: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall!
                                                  .copyWith(
                                                    color: AppColors.primary,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Form section
                            Expanded(
                              child: SingleChildScrollView(
                                child: Column(
                                  children: [
                                    if (widget.arg.userExist &&
                                        !context.read<AuthBloc>().isOtpVerify)
                                      passwordField(context),
                                    if (!widget.arg.userExist ||
                                        context.read<AuthBloc>().isOtpVerify)
                                      buildPinField(context),
                                    SizedBox(
                                        height:
                                            MediaQuery.of(context).size.height *
                                                0.04),
                                    buildLoginButton(context),
                                    // Add bottom padding to ensure button is visible on all screen sizes
                                    SizedBox(
                                        height: MediaQuery.of(context)
                                                .padding
                                                .bottom +
                                            20),
                                  ],
                                ),
                              ),
                            ),
                          ],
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

  Widget passwordField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Password field label and OTP option
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            MyText(
              text: AppLocalizations.of(context)!.password,
              textStyle: Theme.of(context).textTheme.titleMedium!.copyWith(
                    color: AppColors.black,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            InkWell(
              onTap: () {
                context.read<AuthBloc>().isOtpVerify = true;
                context.read<AuthBloc>().add(SignInWithOTPEvent(
                      isOtpVerify: true,
                      isForgotPassword: false,
                      dialCode: widget.arg.dialCode,
                      mobileOrEmail: widget.arg.mobileOrEmail,
                      isLoginByEmail: widget.arg.isLoginByEmail,
                      context: context,
                    ));

                timerCount(context, duration: 60);
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: MyText(
                  text: AppLocalizations.of(context)!.signInUsingOtp,
                  textStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: MediaQuery.of(context).size.height * 0.02),

        // Password input field
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.grey.withOpacity(0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: CustomTextField(
            controller: context.read<AuthBloc>().passwordController,
            filled: false,
            obscureText: !context.read<AuthBloc>().showPassword,
            hintText: AppLocalizations.of(context)!.enterYourPassword,
            suffixIcon: InkWell(
              onTap: () {
                context.read<AuthBloc>().add(ShowPasswordIconEvent(
                    showPassword: context.read<AuthBloc>().showPassword));
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: !context.read<AuthBloc>().showPassword
                    ? const Icon(
                        Icons.visibility_off_outlined,
                        color: AppColors.grey,
                        size: 20,
                      )
                    : const Icon(
                        Icons.visibility,
                        color: AppColors.primary,
                        size: 20,
                      ),
              ),
            ),
          ),
        ),

        SizedBox(height: MediaQuery.of(context).size.height * 0.02),

        // Forgot password link
        Center(
          child: InkWell(
            onTap: () {
              context.read<AuthBloc>().add(
                    SignInWithOTPEvent(
                      isOtpVerify: true,
                      isForgotPassword: true,
                      mobileOrEmail: widget.arg.mobileOrEmail,
                      dialCode: widget.arg.dialCode,
                      isLoginByEmail: widget.arg.isLoginByEmail,
                      context: context,
                    ),
                  );
            },
            child: MyText(
              text: '${AppLocalizations.of(context)!.forgetPassword}?',
              textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                    decoration: TextDecoration.underline,
                  ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildPinField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // OTP field label and password option
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            MyText(
              text: AppLocalizations.of(context)!.enterOtp,
              textStyle: Theme.of(context).textTheme.titleMedium!.copyWith(
                    color: AppColors.black,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            if (widget.arg.userExist &&
                context.read<AuthBloc>().timerDuration == 0)
              InkWell(
                onTap: () {
                  context.read<AuthBloc>().isOtpVerify = false;
                  timerCount(context, duration: 0, isCloseTimer: true);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: MyText(
                    text: AppLocalizations.of(context)!.signInUsingPass,
                    textStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ),
          ],
        ),

        SizedBox(height: MediaQuery.of(context).size.height * 0.025),

        // OTP input fields
        PinCodeTextField(
          appContext: context,
          controller: context.read<AuthBloc>().otpController,
          textStyle: Theme.of(context).textTheme.titleLarge!.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
          length: 6,
          obscureText: false,
          blinkWhenObscuring: false,
          animationType: AnimationType.scale,
          pinTheme: PinTheme(
            shape: PinCodeFieldShape.box,
            borderRadius: BorderRadius.circular(16),
            fieldHeight: MediaQuery.of(context).size.height * 0.075,
            fieldWidth: MediaQuery.of(context).size.width * 0.12,
            activeFillColor: AppColors.white,
            inactiveFillColor: AppColors.white,
            selectedFillColor: AppColors.white,
            activeColor: AppColors.primary,
            inactiveColor: AppColors.grey.withOpacity(0.3),
            selectedColor: AppColors.primary,
            selectedBorderWidth: 2,
            inactiveBorderWidth: 1.5,
            activeBorderWidth: 2,
          ),
          cursorColor: AppColors.primary,
          animationDuration: const Duration(milliseconds: 200),
          enableActiveFill: true,
          enablePinAutofill: false,
          autoDisposeControllers: false,
          keyboardType: TextInputType.number,
          boxShadows: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            )
          ],
          beforeTextPaste: (_) => false,
          onChanged: (_) => context.read<AuthBloc>().add(OTPOnChangeEvent()),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
        ),

        SizedBox(height: MediaQuery.of(context).size.height * 0.03),

        // Resend OTP
        Center(
          child: InkWell(
            onTap: context.read<AuthBloc>().timerDuration != 0
                ? null
                : () {
                    context.read<AuthBloc>().add(
                          SignInWithOTPEvent(
                            isOtpVerify: true,
                            isForgotPassword: false,
                            dialCode: widget.arg.dialCode,
                            mobileOrEmail: widget.arg.mobileOrEmail,
                            isLoginByEmail: widget.arg.isLoginByEmail,
                            context: context,
                          ),
                        );
                    timerCount(context, duration: 60);
                  },
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: MediaQuery.of(context).size.width * 0.04,
                vertical: MediaQuery.of(context).size.height * 0.015,
              ),
              decoration: BoxDecoration(
                color: context.read<AuthBloc>().timerDuration != 0
                    ? AppColors.grey.withOpacity(0.1)
                    : AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: context.read<AuthBloc>().timerDuration != 0
                      ? AppColors.grey.withOpacity(0.3)
                      : AppColors.primary.withOpacity(0.3),
                ),
              ),
              child: MyText(
                text: context.read<AuthBloc>().timerDuration != 0
                    ? '${AppLocalizations.of(context)!.resendOtp} 00:${context.read<AuthBloc>().timerDuration}'
                    : AppLocalizations.of(context)!.resendOtp,
                textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: context.read<AuthBloc>().timerDuration != 0
                          ? AppColors.greyHintColor
                          : AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildLoginButton(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        return SizedBox(
          width: double.infinity,
          height: MediaQuery.of(context).size.height * 0.07,
          child: ElevatedButton(
            onPressed: () {
              if (widget.arg.isOtpVerify ||
                  context.read<AuthBloc>().isOtpVerify) {
                // OTPverify
                context.read<AuthBloc>().add(
                      ConfirmOrVerifyOTPEvent(
                        isUserExist: widget.arg.userExist,
                        isLoginByEmail: widget.arg.isLoginByEmail,
                        isOtpVerify: context.read<AuthBloc>().isOtpVerify,
                        isForgotPasswordVerify: false,
                        mobileOrEmail: widget.arg.mobileOrEmail,
                        otp: context.read<AuthBloc>().otpController.text,
                        password:
                            context.read<AuthBloc>().passwordController.text,
                        firebaseVerificationId:
                            context.read<AuthBloc>().firebaseVerificationId,
                        context: context,
                      ),
                    );
              } else {
                // PasswordLogin
                context.read<AuthBloc>().add(LoginUserEvent(
                      emailOrMobile: widget.arg.mobileOrEmail,
                      otp: context.read<AuthBloc>().otpController.text,
                      password:
                          context.read<AuthBloc>().passwordController.text,
                      isOtpLogin: context.read<AuthBloc>().isOtpVerify,
                      isLoginByEmail: widget.arg.isLoginByEmail,
                      context: context,
                    ));
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              elevation: 0,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: context.read<AuthBloc>().isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.white,
                      ),
                    ),
                  )
                : MyText(
                    text: (!widget.arg.userExist)
                        ? AppLocalizations.of(context)!.confirm
                        : AppLocalizations.of(context)!.login,
                    textStyle:
                        Theme.of(context).textTheme.titleMedium!.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.white,
                            ),
                  ),
          ),
        );
      },
    );
  }
}
