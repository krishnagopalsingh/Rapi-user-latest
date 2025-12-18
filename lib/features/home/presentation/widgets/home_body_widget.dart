import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:latlong2/latlong.dart' as fmlt;

import '../../../../common/common.dart';
import '../../../../core/utils/custom_button.dart';
import '../../../../core/utils/custom_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/presentation/pages/account_page.dart';
import '../../application/home_bloc.dart';
import '../../domain/models/user_details_model.dart';
import 'bottom_sheet_widget.dart';

class HomeBodyWidget extends StatelessWidget {
  final HomeBloc home;

  const HomeBodyWidget({super.key, required this.home});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final screenWidth = size.width;
    return BlocProvider.value(
      value: home,
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          final homeBloc = context.read<HomeBloc>();
          return Stack(
            children: [
              // The map and other widgets
              SizedBox(
                height: size.height,
                width: size.width,
                child: Stack(
                  children: [
                    (homeBloc.mapType == 'google_map')
                        // GOOGLE MAP
                        ? SizedBox(
                            height: size.height,
                            width: size.width,
                            child: GoogleMap(
                              mapType: homeBloc.selectedMapType,
                              gestureRecognizers: {
                                Factory<OneSequenceGestureRecognizer>(
                                  () => EagerGestureRecognizer(),
                                ),
                              },
                              onMapCreated: (GoogleMapController controller) {
                                if (homeBloc.googleMapController == null) {
                                  homeBloc.add(GoogleControllAssignEvent(
                                      controller: controller,
                                      isFromHomePage: true,
                                      isEditAddress: false,
                                      latlng: homeBloc.currentLatLng));
                                } else {
                                  homeBloc.add(
                                      LocateMeEvent(mapType: homeBloc.mapType));
                                }
                              },
                              padding: EdgeInsets.only(
                                  bottom: screenWidth + size.width * 0.01),
                              initialCameraPosition: CameraPosition(
                                target: homeBloc.currentLatLng,
                                zoom: 15.0,
                              ),
                              onTap: (argument) {
                                homeBloc.currentLatLng = argument;
                                if (homeBloc.googleMapController != null) {
                                  homeBloc.googleMapController!.animateCamera(
                                      CameraUpdate.newCameraPosition(
                                          CameraPosition(
                                              target: argument, zoom: 15)));
                                }
                              },
                              onCameraMoveStarted: () {
                                homeBloc.setDragging(true);

                                homeBloc.isCameraMoveComplete = true;
                              },
                              onCameraMove: (CameraPosition? position) {
                                if (position != null) {
                                  if (!context.mounted) return;
                                  homeBloc.currentLatLng = position.target;
                                }
                              },
                              onCameraIdle: () {
                                homeBloc.setDragging(false);
                                if (homeBloc.isCameraMoveComplete) {
                                  if (homeBloc.pickupAddressList.isEmpty) {
                                    homeBloc.add(UpdateLocationEvent(
                                        isFromHomePage: true,
                                        latLng: homeBloc.currentLatLng,
                                        mapType: homeBloc.mapType));
                                  } else {
                                    homeBloc.confirmPinAddress = true;
                                    homeBloc.add(UpdateEvent());
                                  }
                                }
                              },
                              markers: homeBloc.markerList.isNotEmpty
                                  ? Set.from(homeBloc.markerList)
                                  : {},
                              minMaxZoomPreference:
                                  const MinMaxZoomPreference(13, 20),
                              buildingsEnabled: false,
                              zoomControlsEnabled: false,
                              compassEnabled: false,
                              mapToolbarEnabled: false,
                              myLocationEnabled: true,
                              myLocationButtonEnabled: false,
                            ),
                          ) // OPEN STREET MAP
                        : SizedBox(
                            height: size.height * 0.55,
                            width: size.width,
                            child: fm.FlutterMap(
                              mapController: homeBloc.fmController,
                              options: fm.MapOptions(
                                onTap: (tapPosition, latLng) {
                                  homeBloc.currentLatLng =
                                      LatLng(latLng.latitude, latLng.longitude);
                                  WidgetsBinding.instance
                                      .addPostFrameCallback((_) {
                                    if (homeBloc.fmController != null) {
                                      homeBloc.fmController!.move(latLng, 15);
                                    }
                                  });
                                  homeBloc.add(
                                    UpdateLocationEvent(
                                      isFromHomePage: true,
                                      latLng: homeBloc.currentLatLng,
                                      mapType: homeBloc.mapType,
                                    ),
                                  );
                                },
                                onMapEvent: (v) async {
                                  if (v.source ==
                                      fm.MapEventSource.nonRotatedSizeChange) {
                                    homeBloc.fmLatLng = fmlt.LatLng(
                                        v.camera.center.latitude,
                                        v.camera.center.longitude);
                                    homeBloc.currentLatLng = LatLng(
                                        v.camera.center.latitude,
                                        v.camera.center.longitude);
                                    homeBloc.add(
                                      UpdateLocationEvent(
                                        isFromHomePage: true,
                                        latLng: homeBloc.currentLatLng,
                                        mapType: homeBloc.mapType,
                                      ),
                                    );
                                  }
                                  if (v.source == fm.MapEventSource.onDrag) {
                                    homeBloc.currentLatLng = LatLng(
                                        v.camera.center.latitude,
                                        v.camera.center.longitude);
                                    homeBloc.add(UpdateEvent());
                                  }
                                  if (v.source == fm.MapEventSource.dragEnd) {
                                    homeBloc.add(
                                      UpdateLocationEvent(
                                        isFromHomePage: true,
                                        latLng: LatLng(v.camera.center.latitude,
                                            v.camera.center.longitude),
                                        mapType: homeBloc.mapType,
                                      ),
                                    );
                                  }
                                },
                                onPositionChanged: (p, l) async {
                                  if (l == false) {
                                    homeBloc.currentLatLng = LatLng(
                                        p.center.latitude, p.center.longitude);
                                    homeBloc.add(UpdateEvent());
                                  }
                                },
                                initialCenter: fmlt.LatLng(
                                    homeBloc.currentLatLng.latitude,
                                    homeBloc.currentLatLng.longitude),
                                initialZoom: 16,
                                minZoom: 13,
                                maxZoom: 20,
                              ),
                              children: [
                                fm.TileLayer(
                                  urlTemplate:
                                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                  userAgentPackageName: 'https://booncabs.com/',
                                ),
                                fm.MarkerLayer(
                                  markers: homeBloc.markerList
                                      .asMap()
                                      .map(
                                        (k, value) {
                                          final marker =
                                              homeBloc.markerList.elementAt(k);
                                          return MapEntry(
                                            k,
                                            fm.Marker(
                                              alignment: Alignment.topCenter,
                                              point: fmlt.LatLng(
                                                  marker.position.latitude,
                                                  marker.position.longitude),
                                              child: RotationTransition(
                                                turns: AlwaysStoppedAnimation(
                                                    marker.rotation / 360),
                                                child: Image.asset(
                                                  (marker.markerId.value
                                                          .toString()
                                                          .contains('truck'))
                                                      ? AppImages.truck
                                                      : marker.markerId.value
                                                              .toString()
                                                              .contains(
                                                                  'motor_bike')
                                                          ? AppImages.bike
                                                          : marker.markerId
                                                                  .value
                                                                  .toString()
                                                                  .contains(
                                                                      'auto')
                                                              ? AppImages.auto
                                                              : marker.markerId
                                                                      .value
                                                                      .toString()
                                                                      .contains(
                                                                          'lcv')
                                                                  ? AppImages
                                                                      .lcv
                                                                  : marker.markerId
                                                                          .value
                                                                          .toString()
                                                                          .contains(
                                                                              'ehcv')
                                                                      ? AppImages
                                                                          .ehcv
                                                                      : marker.markerId
                                                                              .value
                                                                              .toString()
                                                                              .contains('hatchback')
                                                                          ? AppImages.hatchBack
                                                                          : marker.markerId.value.toString().contains('hcv')
                                                                              ? AppImages.hcv
                                                                              : marker.markerId.value.toString().contains('mcv')
                                                                                  ? AppImages.mcv
                                                                                  : marker.markerId.value.toString().contains('luxury')
                                                                                      ? AppImages.luxury
                                                                                      : marker.markerId.value.toString().contains('premium')
                                                                                          ? AppImages.premium
                                                                                          : marker.markerId.value.toString().contains('suv')
                                                                                              ? AppImages.suv
                                                                                              : AppImages.car,
                                                  width: 16,
                                                  height: 25,
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      )
                                      .values
                                      .toList(),
                                ),
                                const fm.RichAttributionWidget(
                                  attributions: [],
                                ),
                              ],
                            ),
                          ),

                    // Marker in the center of the screen
                    Positioned(
                      child: Container(
                        height: size.height * 0.8,
                        width: size.width * 1,
                        alignment: Alignment.center,
                        child: Padding(
                          padding: EdgeInsets.only(
                              bottom: screenWidth * 0.6 + size.width * 0.06),
                          child: Image.asset(
                            AppImages.confirmationPin,
                            width: size.width * 0.12,
                            height: size.width * 0.12,
                          ),
                        ),
                      ),
                    ),

                    if (homeBloc.confirmPinAddress)
                      Positioned(
                        top: screenWidth * 0.09,
                        right: screenWidth * 0.38,
                        child: Container(
                          height: size.height * 0.8,
                          alignment: Alignment.center,
                          child: Padding(
                            padding: EdgeInsets.only(
                                bottom: screenWidth * 0.6 + size.width * 0.06),
                            child: Row(
                              children: [
                                BlocBuilder<HomeBloc, HomeState>(
                                  builder: (context, state) {
                                    return homeBloc.isDragging
                                        ? CustomButton(
                                            buttonColor: Theme.of(context)
                                                .disabledColor
                                                .withAlpha((0.5 * 255).toInt()),
                                            height: size.width * 0.08,
                                            width: size.width * 0.25,
                                            onTap: () {},
                                            textSize: 12,
                                            buttonName:
                                                AppLocalizations.of(context)!
                                                    .pickMeHere,
                                          )
                                        : CustomButton(
                                            buttonColor:
                                                Theme.of(context).primaryColor,
                                            height: size.width * 0.08,
                                            width: size.width * 0.25,
                                            onTap: () {
                                              homeBloc.confirmPinAddress =
                                                  false;
                                              if (homeBloc
                                                      .nearByVechileSubscription ==
                                                  null) {
                                                homeBloc
                                                    .nearByVechileCheckStream(
                                                        context, this);
                                              }
                                              homeBloc.add(
                                                UpdateLocationEvent(
                                                  isFromHomePage: true,
                                                  latLng:
                                                      homeBloc.currentLatLng,
                                                  mapType: homeBloc.mapType,
                                                ),
                                              );
                                            },
                                            textSize: 12,
                                            buttonName:
                                                AppLocalizations.of(context)!
                                                    .confirm,
                                          );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // Modern Locate Me and Map Controls
              Positioned(
                bottom: size.height * 0.51,
                right: 20,
                child: Column(
                  children: [
                    if (homeBloc.mapType == 'google_map')
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: PopupMenuButton<MapType>(
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          icon: Icon(
                            Icons.layers_rounded,
                            color: AppColors.primary,
                            size: 24,
                          ),
                          onSelected: (mapType) {
                            homeBloc.add(UpdateMapTypeEvent(mapType));
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                                value: MapType.normal,
                                child: MyText(
                                    text:
                                        AppLocalizations.of(context)!.normal)),
                            PopupMenuItem(
                                value: MapType.satellite,
                                child: MyText(
                                    text: AppLocalizations.of(context)!
                                        .satellite)),
                            PopupMenuItem(
                              value: MapType.terrain,
                              child: MyText(
                                  text: AppLocalizations.of(context)!.terrain),
                            ),
                            PopupMenuItem(
                              value: MapType.hybrid,
                              child: MyText(
                                  text: AppLocalizations.of(context)!.hybrid),
                            ),
                          ],
                        ),
                      ),
                    SizedBox(height: 12),
                    // Modern Locate Me Button
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: InkWell(
                        onTap: () {
                          homeBloc.confirmPinAddress = false;
                          if (homeBloc.nearByVechileSubscription == null) {
                            homeBloc.nearByVechileCheckStream(context, this);
                          }
                          homeBloc
                              .add(LocateMeEvent(mapType: homeBloc.mapType));
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Icon(
                          Icons.my_location_rounded,
                          size: 24,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              //Modern Navigation and location bar
              SafeArea(
                bottom: false,
                top: true,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Row(
                    children: [
                      // Modern Menu Button
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: InkWell(
                          onTap: () {
                            if (homeBloc.userData != null) {
                              Navigator.pushNamed(
                                      context, AccountPage.routeName,
                                      arguments: AccountPageArguments(
                                          userData: homeBloc.userData!))
                                  .then(
                                (value) {
                                  if (!context.mounted) return;
                                  homeBloc.add(GetDirectionEvent());
                                  if (value != null) {
                                    homeBloc.userData = value as UserDetail;
                                    homeBloc.add(UpdateEvent());
                                  }
                                },
                              );
                            }
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Icon(
                            Icons.menu_rounded,
                            size: 24,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      SizedBox(width: 16),
                      // Modern Search Bar
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            homeBloc.add(DestinationSelectEvent(
                                isPickupChange: true,
                                transportType: homeBloc
                                    .selectedServiceType!.transportType));
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: MyText(
                                      text: homeBloc.currentLocation,
                                      textStyle: Theme.of(context)
                                          .textTheme
                                          .bodyMedium!
                                          .copyWith(
                                            color: Colors.grey.shade600,
                                            fontWeight: FontWeight.w500,
                                          ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Icon(
                                    Icons.edit_outlined,
                                    size: 20,
                                    color: Colors.grey.shade400,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: BlocBuilder<HomeBloc, HomeState>(
                  builder: (context, state) {
                    double sheetSize = homeBloc.sheetSize;
                    double minChildSize = homeBloc.minChildSize; // Bottom
                    double midChildSize = homeBloc.midChildSize; // Midpoint
                    double maxChildSize = homeBloc.maxChildSize; // Top
                    double currentSize = sheetSize;
                    return GestureDetector(
                      onVerticalDragUpdate: (details) {
                        final dragAmount = details.primaryDelta ?? 0;

                        currentSize =
                            (currentSize - dragAmount / context.size!.height)
                                .clamp(minChildSize, maxChildSize);
                        homeBloc.add(UpdateScrollPositionEvent(currentSize));
                      },
                      onVerticalDragEnd: (details) {
                        // If scrolling up, snap to the top or midpoint
                        if (details.velocity.pixelsPerSecond.dy < 0) {
                          currentSize = currentSize >= midChildSize
                              ? maxChildSize
                              : midChildSize;
                        } else {
                          // If scrolling down, skip the midpoint and go directly to the bottom
                          currentSize = minChildSize;
                        }

                        homeBloc.add(UpdateScrollPositionEvent(currentSize));
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        height:
                            MediaQuery.of(context).size.height * currentSize,
                        curve: Curves.easeInOut,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(30)),
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(context).shadowColor,
                                blurRadius: 5,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: SingleChildScrollView(
                            physics: const NeverScrollableScrollPhysics(),
                            child: homeBloc.serviceAvailable
                                ? BottomSheetWidget(home: homeBloc)
                                : Column(
                                    children: [
                                      SizedBox(height: size.width * 0.03),
                                      Image.asset(AppImages.noDataFound,
                                          height: size.width * 0.5,
                                          width: size.width),
                                      SizedBox(height: size.width * 0.02),
                                      MyText(
                                          text: AppLocalizations.of(context)!
                                              .serviceNotAvailable)
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    );
                    // },);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
