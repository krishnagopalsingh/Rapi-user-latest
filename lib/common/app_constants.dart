// ignore_for_file: file_names

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:restart_tagxi/db/app_database.dart';

import '../features/language/domain/models/language_listing_model.dart';
import 'dart:io';

class AppConstants {
  static const String title = 'Rapirun';
  static const String baseUrl = 'https://rapirun.in/';
  static String firbaseApiKey = (Platform.isAndroid)
      ? "1:477039504081:android:fc9dcb1dcb990268f933f0"
      : "ios firebase api key";
  static String firebaseAppId = (Platform.isAndroid)
      ? "AIzaSyAsjv469fmJAGBR5fnRHSvJ1VDvY6mk_wY"
      : "ios firebase app id";
  static String firebasemessagingSenderId =
      (Platform.isAndroid) ? "477039504081" : "ios firebase sender id";
  static String firebaseProjectId =
      (Platform.isAndroid) ? "rapirun-4aebe" : "ios firebase project id";

  static String mapKey = (Platform.isAndroid)
      ? 'AIzaSyDv4-PGu1YFJ0bfbgiXV93SRftlr8_0X-w'
      : 'ios map key';
  static const String privacyPolicy = 'your privacy policy url';
  static const String termsCondition = 'your terms and condition url';

  static const String stripPublishKey = '';

  static String packageName = '';
  static String signKey = '';

  static List<LocaleLanguageList> languageList = [
    LocaleLanguageList(name: 'English', lang: 'en'),
    LocaleLanguageList(name: 'Hindi', lang: 'hi'),
  ];

  static LatLng currentLocations = const LatLng(0, 0);
}

AppDatabase db = AppDatabase();
bool isAppMapChange = false;
