import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../../core/network/exceptions.dart';
import '../../../../core/network/network.dart';
import '../../domain/models/common_module_model.dart';
import '../../domain/models/country_list_model.dart';
import '../../domain/models/login_model.dart';
import '../../domain/models/register_model.dart';
import '../../domain/models/verify_user_res_model.dart';
import '../../domain/repositories/auth_repo.dart';
import '../repository/auth_api.dart';
import '../../domain/models/send_email_otp_res_model.dart';
import '../../domain/models/send_mobile_otp_res_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthApi _authApi;

  AuthRepositoryImpl(this._authApi);

  // Helper method to safely extract error messages
  String _extractErrorMessage(dynamic responseData, {String? defaultMessage}) {
    try {
      if (responseData is Map) {
        // Try to get message from response.data.message
        if (responseData['message'] != null) {
          return responseData['message'].toString();
        }

        // Try to get error from response.data.errors
        if (responseData['errors'] != null && responseData['errors'] is Map) {
          final errors = responseData['errors'] as Map;

          // Check for specific field errors
          for (final field in ['email', 'mobile', 'otp', 'refferal_code']) {
            if (errors[field] != null &&
                errors[field] is List &&
                (errors[field] as List).isNotEmpty) {
              return (errors[field] as List)[0].toString();
            }
          }

          // Check for general error message
          if (errors['message'] != null) {
            return errors['message'].toString();
          }
        }
      }
    } catch (e) {
      debugPrint('Error extracting error message: $e');
    }

    return defaultMessage ?? 'An error occurred';
  }

  // CountryList
  @override
  Future<Either<Failure, CountryListModel>> getCountryList() async {
    CountryListModel countryListResponseModel;
    try {
      Response response = await _authApi.getLanguagesApi();
      debugPrint('language : $response');

      if (response.data == null || response.data == '') {
        return Left(GetDataFailure(message: 'User bad request'));
      } else if (response.data.toString().contains('error')) {
        return Left(GetDataFailure(message: response.data['errors']));
      } else {
        if (response.statusCode == 400) {
          return Left(GetDataFailure(message: response.data["message"]));
        } else {
          countryListResponseModel = CountryListModel.fromJson(response.data);
        }
      }
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    }

    return Right(countryListResponseModel);
  }

  // VerifyUser
  @override
  Future<Either<Failure, VeifyUserResponseModel>> verifyUser(
      {required String emailOrMobileNumber,
      required bool isLoginByEmail}) async {
    VeifyUserResponseModel verifyUserResponseModel;
    try {
      Response response = await _authApi.verifyUserApi(
          emailOrMobileNumber: emailOrMobileNumber,
          isLoginByEmail: isLoginByEmail);
      debugPrint('verifyuser : $response');

      if (response.data == null || response.data == '') {
        return Left(GetDataFailure(message: 'User bad request'));
      } else if (response.data.toString().contains('error')) {
        return Left(GetDataFailure(message: response.data['errors']));
      } else {
        if (response.statusCode == 400) {
          return Left(GetDataFailure(message: response.data["message"]));
        } else {
          verifyUserResponseModel =
              VeifyUserResponseModel.fromJson(response.data);
        }
      }
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    }
    return Right(verifyUserResponseModel);
  }

  // CommonModuleCheck
  @override
  Future<Either<Failure, CommonModuleModel>> commonModuleCheck() async {
    CommonModuleModel commonModuleResponseModel;
    try {
      Response response = await _authApi.commonModuleCheckApi();
      debugPrint('getUserHistoryDetails : $response');

      if (response.data == null || response.data == '') {
        return Left(GetDataFailure(message: 'User bad request'));
      } else if (response.data.toString().contains('error')) {
        return Left(GetDataFailure(message: response.data['errors']));
      } else {
        if (response.statusCode == 400) {
          return Left(GetDataFailure(message: response.data["message"]));
        } else {
          commonModuleResponseModel = CommonModuleModel.fromJson(response.data);
        }
      }
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    }
    return Right(commonModuleResponseModel);
  }

  // SendMobileOtp
  @override
  Future<Either<Failure, SendMobileOtpResponseModel>> sendMobileOtp(
      {required String mobileNumber, required String dialCode}) async {
    SendMobileOtpResponseModel sendMobileOtpResponseModel;
    try {
      Response response = await _authApi.sendMobileOtpApi(
          mobileNumber: mobileNumber, dialCode: dialCode);
      debugPrint('getUserHistoryDetails : $response');

      if (response.data == null || response.data == '') {
        return Left(GetDataFailure(message: 'User bad request'));
      } else if (response.data.toString().contains('error')) {
        return Left(GetDataFailure(message: response.data['errors']));
      } else {
        if (response.statusCode == 400) {
          return Left(GetDataFailure(message: response.data["message"]));
        } else {
          sendMobileOtpResponseModel =
              SendMobileOtpResponseModel.fromJson(response.data);
        }
      }
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    }
    return Right(sendMobileOtpResponseModel);
  }

  // VerifyMobileOtp
  @override
  Future<Either<Failure, dynamic>> verifyMobileOtp(
      {required String mobileNumber, required String otp}) async {
    dynamic verifyResponseModel;
    try {
      Response response = await _authApi.verifyMobileOtpApi(
          mobileNumber: mobileNumber, otp: otp);
      debugPrint('getUserHistoryDetails : $response');

      if (response.data == null || response.data == '') {
        return Left(GetDataFailure(message: 'User bad request'));
      } else if (response.data.toString().contains('error')) {
        return Left(GetDataFailure(
            message: _extractErrorMessage(response.data,
                defaultMessage: 'OTP verification failed')));
      } else {
        if (response.statusCode == 400) {
          return Left(GetDataFailure(
              message: _extractErrorMessage(response.data,
                  defaultMessage: 'Bad request')));
        } else {
          verifyResponseModel = response.data;
        }
      }
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    }
    return Right(verifyResponseModel);
  }

  // SendEmailOtp
  @override
  Future<Either<Failure, dynamic>> sendEmailOtp(
      {required String emailAddress}) async {
    dynamic sendEmailOtpResponseModel;
    try {
      Response response =
          await _authApi.sendEmailOtpApi(emailAddress: emailAddress);
      debugPrint('getUserHistoryDetails : $response');

      if (response.data == null || response.data == '') {
        return Left(GetDataFailure(message: 'User bad request'));
      } else if (response.data.toString().contains('error')) {
        return Left(
            GetDataFailure(message: response.data['errors']["message"]));
      } else {
        if (response.statusCode == 400) {
          return Left(GetDataFailure(message: response.data["message"]));
        } else {
          sendEmailOtpResponseModel =
              SendEmailOtpResponseModel.fromJson(response.data);
        }
      }
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    }
    return Right(sendEmailOtpResponseModel);
  }

  // VerifyEmailOtp
  @override
  Future<Either<Failure, dynamic>> verifyEmailOtp(
      {required String emailAddress, required String otp}) async {
    dynamic verifyResponseModel;
    try {
      Response response = await _authApi.verifyEmailOtpApi(
          emailAddress: emailAddress, otp: otp);
      debugPrint('getUserHistoryDetails : $response');

      if (response.data == null || response.data == '') {
        return Left(GetDataFailure(message: 'User bad request'));
      } else if (response.data.toString().contains('error')) {
        return Left(GetDataFailure(
            message: _extractErrorMessage(response.data,
                defaultMessage: 'Email OTP verification failed')));
      } else {
        if (response.statusCode == 400) {
          return Left(GetDataFailure(
              message: _extractErrorMessage(response.data,
                  defaultMessage: 'Bad request')));
        } else {
          verifyResponseModel = response.data;
        }
      }
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    }
    return Right(verifyResponseModel);
  }

  // UserLogin
  @override
  Future<Either<Failure, LoginResponseModel>> userLogin(
      {required String emailOrMobile,
      required String otp,
      required String password,
      required bool isOtpLogin,
      required bool isLoginByEmail}) async {
    LoginResponseModel userLoginResponseModel;
    try {
      Response response = await _authApi.userLoginApi(
          emailOrMobile: emailOrMobile,
          otp: otp,
          password: password,
          isOtpLogin: isOtpLogin,
          isLoginByEmail: isLoginByEmail);
      if (response.data == null || response.data == '') {
        return Left(GetDataFailure(message: 'User bad request'));
      } else if (response.data.toString().contains('error')) {
        return Left(GetDataFailure(
            message: _extractErrorMessage(response.data,
                defaultMessage: 'Login failed')));
      } else {
        if (response.statusCode == 400) {
          return Left(GetDataFailure(
              message: _extractErrorMessage(response.data,
                  defaultMessage: 'Bad request')));
        } else {
          userLoginResponseModel = LoginResponseModel.fromJson(response.data);
        }
      }
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    }
    return Right(userLoginResponseModel);
  }

  @override
  Future<Either<Failure, RegisterResponseModel>> userRegister(
      {required String userName,
      required String mobileNumber,
      required String emailAddress,
      required String password,
      required String countryCode,
      required String gender,
      required String profileImage}) async {
    RegisterResponseModel userRegisterResponse;
    try {
      Response response = await _authApi.userRegisterApi(
          userName: userName,
          mobileNumber: mobileNumber,
          emailAddress: emailAddress,
          password: password,
          countryCode: countryCode,
          gender: gender,
          profileImage: profileImage);
      debugPrint('userRegister : $response');

      if (response.data == null || response.data == '') {
        return Left(GetDataFailure(message: 'User bad request'));
      } else if (response.data.toString().contains('error')) {
        return Left(GetDataFailure(
            message: _extractErrorMessage(response.data,
                defaultMessage: 'Registration failed')));
      } else {
        if (response.statusCode == 400 || response.statusCode == 500) {
          return Left(GetDataFailure(
              message: _extractErrorMessage(response.data,
                  defaultMessage: 'Bad request')));
        } else {
          userRegisterResponse = RegisterResponseModel.fromJson(response.data);
        }
      }
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    }
    return Right(userRegisterResponse);
  }

  @override
  Future<Either<Failure, dynamic>> updatePassword(
      {required String emailOrMobile,
      required String password,
      required bool isLoginByEmail}) async {
    dynamic updateResponseModel;
    try {
      Response response = await _authApi.updatePasswordApi(
          emailOrMobile: emailOrMobile,
          password: password,
          isLoginByEmail: isLoginByEmail);
      debugPrint('updatePassword : $response');

      if (response.data == null || response.data == '') {
        return Left(GetDataFailure(message: 'User bad request'));
      } else if (response.data.toString().contains('error')) {
        return Left(GetDataFailure(
            message: _extractErrorMessage(response.data,
                defaultMessage: 'Registration failed')));
      } else {
        if (response.statusCode == 400) {
          return Left(GetDataFailure(
              message: _extractErrorMessage(response.data,
                  defaultMessage: 'Bad request')));
        } else {
          updateResponseModel = response.data;
        }
      }
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    }
    return Right(updateResponseModel);
  }

  @override
  Future<Either<Failure, dynamic>> referralCode(
      {required String referralCode}) async {
    dynamic referralResponse;
    try {
      Response response =
          await _authApi.referralApi(referralCode: referralCode);
      debugPrint('getUserHistoryDetails : $response');

      if (response.data == null || response.data == '') {
        return Left(GetDataFailure(message: 'User bad request'));
      } else if (response.data.toString().contains('error')) {
        return Left(GetDataFailure(
            message: response.data['errors']["refferal_code"][0]));
      } else {
        if (response.statusCode == 400 || response.statusCode == 500) {
          return Left(GetDataFailure(message: response.data["message"]));
        } else {
          referralResponse = response.data;
        }
      }
    } on FetchDataException catch (e) {
      return Left(GetDataFailure(message: e.message));
    } on BadRequestException catch (e) {
      return Left(InPutDataFailure(message: e.message));
    }
    return Right(referralResponse);
  }
}
