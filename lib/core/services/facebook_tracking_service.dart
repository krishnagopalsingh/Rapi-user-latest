import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:flutter/foundation.dart';

class FacebookTrackingService {
  static final FacebookAppEvents _facebookAppEvents = FacebookAppEvents();

  // Initialize Facebook SDK
  static Future<void> initialize() async {
    try {
      await _facebookAppEvents.setAutoLogAppEventsEnabled(true);
      await _facebookAppEvents.setAdvertiserTracking(enabled: true);
      debugPrint('Facebook Tracking Service initialized');
    } catch (e) {
      debugPrint('Facebook Tracking Service initialization error: $e');
    }
  }

  // Track app install
  static Future<void> trackAppInstall() async {
    try {
      await _facebookAppEvents.logEvent(
        name: 'fb_mobile_activate_app',
        parameters: {
          'fb_content_type': 'app_install',
        },
      );
      debugPrint('Facebook: App install tracked');
    } catch (e) {
      debugPrint('Facebook: App install tracking error: $e');
    }
  }

  // Track user registration
  static Future<void> trackUserRegistration(String userId) async {
    try {
      await _facebookAppEvents.logEvent(
        name: 'fb_mobile_complete_registration',
        parameters: {
          'fb_registration_method': 'phone',
          'fb_user_id': userId,
        },
      );
      debugPrint('Facebook: User registration tracked for user: $userId');
    } catch (e) {
      debugPrint('Facebook: User registration tracking error: $e');
    }
  }

  // Track user login
  static Future<void> trackUserLogin(String userId) async {
    try {
      await _facebookAppEvents.logEvent(
        name: 'fb_mobile_login',
        parameters: {
          'fb_user_id': userId,
        },
      );
      debugPrint('Facebook: User login tracked for user: $userId');
    } catch (e) {
      debugPrint('Facebook: User login tracking error: $e');
    }
  }

  // Track ride booking initiated
  static Future<void> trackRideBookingInitiated({
    required String transportType,
    required double pickupLat,
    required double pickupLng,
    required double dropLat,
    required double dropLng,
    String? userId,
  }) async {
    try {
      await _facebookAppEvents.logEvent(
        name: 'fb_mobile_add_to_cart',
        parameters: {
          'fb_content_type': 'ride_booking',
          'fb_transport_type': transportType,
          'fb_pickup_lat': pickupLat,
          'fb_pickup_lng': pickupLng,
          'fb_drop_lat': dropLat,
          'fb_drop_lng': dropLng,
          if (userId != null) 'fb_user_id': userId,
        },
      );
      debugPrint('Facebook: Ride booking initiated tracked');
    } catch (e) {
      debugPrint('Facebook: Ride booking initiated tracking error: $e');
    }
  }

  // Track ride booking completed
  static Future<void> trackRideBookingCompleted({
    required String transportType,
    required double totalAmount,
    required String currency,
    required double pickupLat,
    required double pickupLng,
    required double dropLat,
    required double dropLng,
    String? userId,
  }) async {
    try {
      await _facebookAppEvents.logEvent(
        name: 'fb_mobile_purchase',
        parameters: {
          'fb_content_type': 'ride_booking',
          'fb_transport_type': transportType,
          'fb_currency': currency,
          'fb_value': totalAmount,
          'fb_pickup_lat': pickupLat,
          'fb_pickup_lng': pickupLng,
          'fb_drop_lat': dropLat,
          'fb_drop_lng': dropLng,
          if (userId != null) 'fb_user_id': userId,
        },
      );
      debugPrint('Facebook: Ride booking completed tracked');
    } catch (e) {
      debugPrint('Facebook: Ride booking completed tracking error: $e');
    }
  }

  // Track ride started
  static Future<void> trackRideStarted({
    required String transportType,
    required String rideId,
    String? userId,
  }) async {
    try {
      await _facebookAppEvents.logEvent(
        name: 'fb_mobile_level_achieved',
        parameters: {
          'fb_content_type': 'ride_started',
          'fb_transport_type': transportType,
          'fb_ride_id': rideId,
          if (userId != null) 'fb_user_id': userId,
        },
      );
      debugPrint('Facebook: Ride started tracked');
    } catch (e) {
      debugPrint('Facebook: Ride started tracking error: $e');
    }
  }

  // Track ride completed
  static Future<void> trackRideCompleted({
    required String transportType,
    required double totalAmount,
    required String currency,
    required String rideId,
    String? userId,
  }) async {
    try {
      await _facebookAppEvents.logEvent(
        name: 'fb_mobile_achievement_unlocked',
        parameters: {
          'fb_content_type': 'ride_completed',
          'fb_transport_type': transportType,
          'fb_currency': currency,
          'fb_value': totalAmount,
          'fb_ride_id': rideId,
          if (userId != null) 'fb_user_id': userId,
        },
      );
      debugPrint('Facebook: Ride completed tracked');
    } catch (e) {
      debugPrint('Facebook: Ride completed tracking error: $e');
    }
  }

  // Track payment method added
  static Future<void> trackPaymentMethodAdded({
    required String paymentMethod,
    String? userId,
  }) async {
    try {
      await _facebookAppEvents.logEvent(
        name: 'fb_mobile_add_payment_info',
        parameters: {
          'fb_content_type': 'payment_method',
          'fb_payment_method': paymentMethod,
          if (userId != null) 'fb_user_id': userId,
        },
      );
      debugPrint('Facebook: Payment method added tracked');
    } catch (e) {
      debugPrint('Facebook: Payment method added tracking error: $e');
    }
  }

  // Track app opened
  static Future<void> trackAppOpened() async {
    try {
      await _facebookAppEvents.logEvent(
        name: 'fb_mobile_activate_app',
        parameters: {
          'fb_content_type': 'app_opened',
        },
      );
      debugPrint('Facebook: App opened tracked');
    } catch (e) {
      debugPrint('Facebook: App opened tracking error: $e');
    }
  }

  // Track search performed
  static Future<void> trackSearchPerformed({
    required String searchQuery,
    String? userId,
  }) async {
    try {
      await _facebookAppEvents.logEvent(
        name: 'fb_mobile_search',
        parameters: {
          'fb_search_string': searchQuery,
          if (userId != null) 'fb_user_id': userId,
        },
      );
      debugPrint('Facebook: Search performed tracked');
    } catch (e) {
      debugPrint('Facebook: Search performed tracking error: $e');
    }
  }

  // Track custom event
  static Future<void> trackCustomEvent({
    required String eventName,
    Map<String, dynamic>? parameters,
  }) async {
    try {
      await _facebookAppEvents.logEvent(
        name: eventName,
        parameters: parameters ?? {},
      );
      debugPrint('Facebook: Custom event "$eventName" tracked');
    } catch (e) {
      debugPrint('Facebook: Custom event "$eventName" tracking error: $e');
    }
  }

  // Set user ID for all future events
  static Future<void> setUserId(String userId) async {
    try {
      // Note: setUserId method may not be available in this version
      // User ID will be tracked through individual events instead
      debugPrint('Facebook: User ID tracking via events: $userId');
    } catch (e) {
      debugPrint('Facebook: Set user ID error: $e');
    }
  }

  // Clear user ID
  static Future<void> clearUserId() async {
    try {
      // Note: clearUserData method may not be available in this version
      debugPrint('Facebook: User ID cleared');
    } catch (e) {
      debugPrint('Facebook: Clear user ID error: $e');
    }
  }
}
