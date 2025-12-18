import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:restart_tagxi/l10n/app_localizations.dart';

import '../../../../common/common.dart';
import '../../../../core/utils/custom_button.dart';
import '../../../../core/utils/custom_loader.dart';
import '../../../../core/utils/custom_text.dart';
import '../../../account/presentation/pages/fav_location/page/fav_location.dart';
import '../../../auth/presentation/pages/auth_page.dart';
import '../../../bookingpage/presentation/page/booking/page/booking_page.dart';
import '../../application/home_bloc.dart';
import '../../domain/models/stop_address_model.dart';
import '../../domain/models/user_details_model.dart';
import '../widgets/leave_instruction.dart';
import '../widgets/select_contact.dart';
import 'confirm_location_page.dart';

class DestinationPage extends StatefulWidget {
  static const String routeName = '/destinationPage';
  final DestinationPageArguments arg;

  const DestinationPage({super.key, required this.arg});

  @override
  State<DestinationPage> createState() => _DestinationPageState();
}

class _DestinationPageState extends State<DestinationPage> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return builderWidget(size);
  }

  Widget builderWidget(Size size) {
    return BlocProvider(
      create: (context) => HomeBloc()
        ..add(GetDirectionEvent())
        ..add(DesinationPageInitEvent(arg: widget.arg)),
      child: BlocListener<HomeBloc, HomeState>(
        listener: (context, state) async {
          final homeBloc = context.read<HomeBloc>();
          if (state is HomeInitialState) {
            CustomLoader.loader(context);
          } else if (state is HomeLoadingStartState) {
            CustomLoader.loader(context);
          } else if (state is HomeLoadingStopState) {
            CustomLoader.dismiss(context);
          } else if (state is LogoutState) {
            if (homeBloc.nearByVechileSubscription != null) {
              homeBloc.nearByVechileSubscription?.cancel();
              homeBloc.nearByVechileSubscription = null;
            }
            Navigator.pushNamedAndRemoveUntil(
                context, AuthPage.routeName, (route) => false);
            await AppSharedPreference.setLoginStatus(false);
          } else if (state is SelectFromMapState) {
            Navigator.pushNamed(context, ConfirmLocationPage.routeName,
                    arguments: ConfirmLocationPageArguments(
                        userData: widget.arg.userData,
                        isPickupEdit: state.isPickUpEdit,
                        isOutstationRide: widget.arg.isOutstationRide,
                        isEditAddress: false,
                        mapType: widget.arg.mapType,
                        transportType: homeBloc.transportType))
                .then(
              (value) {
                if (value != null) {
                  if (!context.mounted) return;
                  final address = value as AddressModel;
                  if (homeBloc.transportType.toLowerCase() == 'delivery') {
                    showModalBottomSheet(
                      context: context,
                      isDismissible: true,
                      enableDrag: false,
                      isScrollControlled: true,
                      barrierColor: Theme.of(context).shadowColor,
                      builder: (_) {
                        return BlocProvider.value(
                          value: homeBloc,
                          child: LeaveInstructions(
                            cont: context,
                            address: address,
                            isReceiveParcel:
                                widget.arg.title == 'Receive Parcel',
                            name: widget.arg.userData.name,
                            number: widget.arg.userData.mobile,
                            transportType: widget.arg.transportType,
                          ),
                        );
                      },
                    );
                  } else {
                    homeBloc.add(AddOrEditStopAddressEvent(
                      isPickUpEdit: state.isPickUpEdit,
                      choosenAddressIndex: homeBloc.choosenAddressIndex,
                      newAddress: address,
                    ));
                  }
                }
              },
            );
          } else if (state is RecentSearchPlaceSelectState) {
            if (homeBloc.choosenAddressIndex == 0) {
              homeBloc.pickUpLatLng =
                  LatLng(state.address.lat, state.address.lng);
            }
            if (homeBloc.transportType.toLowerCase() == 'delivery') {
              showModalBottomSheet(
                context: context,
                isDismissible: true,
                enableDrag: true,
                isScrollControlled: true,
                barrierColor: Theme.of(context).shadowColor,
                builder: (_) {
                  return PopScope(
                    canPop: false,
                    child: BlocProvider.value(
                      value: homeBloc,
                      child: LeaveInstructions(
                        cont: context,
                        address: state.address,
                        isReceiveParcel: widget.arg.title == 'Receive Parcel',
                        name: widget.arg.userData.name,
                        number: widget.arg.userData.mobile,
                        transportType: widget.arg.transportType,
                      ),
                    ),
                  );
                },
              );
            } else {
              homeBloc.addressList[homeBloc.choosenAddressIndex] =
                  state.address;
              context
                  .read<HomeBloc>()
                  .addressTextControllerList[homeBloc.choosenAddressIndex]
                  .text = state.address.address;
              if (!context
                  .read<HomeBloc>()
                  .addressList
                  .any((element) => element.address.isEmpty)) {
                homeBloc.add(ConfirmRideAddressEvent(
                    rideType: widget.arg.transportType,
                    addressList: homeBloc.addressList));
              }
            }
          } else if (state is AddOrEditAddressState) {
            if (!context
                .read<HomeBloc>()
                .addressList
                .any((element) => element.address.isEmpty)) {
              homeBloc.add(ConfirmRideAddressEvent(
                  rideType: widget.arg.isOutstationRide ? 'outstation' : 'taxi',
                  addressList: homeBloc.addressList));
            }
          } else if (state is ReceiverDetailsState) {
            showModalBottomSheet(
              context: context,
              isDismissible: true,
              enableDrag: true,
              isScrollControlled: true,
              barrierColor: Theme.of(context).shadowColor,
              builder: (_) {
                return BlocProvider.value(
                  value: homeBloc,
                  child: LeaveInstructions(
                      cont: context,
                      address: state.address,
                      transportType: widget.arg.transportType,
                      isReceiveParcel: widget.arg.title == 'Receive Parcel',
                      name: widget.arg.userData.name,
                      number: widget.arg.userData.mobile),
                );
              },
            );
          } else if (state is SelectContactDetailsState) {
            homeBloc.isMyself = false;
            showModalBottomSheet(
              context: context,
              isDismissible: true,
              enableDrag: true,
              useRootNavigator: true,
              isScrollControlled: true,
              builder: (_) {
                return BlocProvider.value(
                  value: homeBloc,
                  child: const SelectFromContactList(),
                );
              },
            );
          } else if (state is ConfirmRideAddressState) {
            if (homeBloc.nearByVechileSubscription != null) {
              homeBloc.nearByVechileSubscription?.cancel();
              homeBloc.nearByVechileSubscription = null;
            }
            Navigator.pushNamed(
              context,
              BookingPage.routeName,
              arguments: BookingPageArguments(
                  picklat: homeBloc.pickupAddressList[0].lat.toString(),
                  picklng: homeBloc.pickupAddressList[0].lng.toString(),
                  droplat: homeBloc.stopAddressList.last.lat.toString(),
                  droplng: homeBloc.stopAddressList.last.lng.toString(),
                  userData: widget.arg.userData,
                  transportType: widget.arg.transportType,
                  pickupAddressList: homeBloc.pickupAddressList,
                  stopAddressList: homeBloc.stopAddressList,
                  title: widget.arg.title,
                  polyString: '',
                  distance: '',
                  duration: '',
                  isOutstationRide: widget.arg.isOutstationRide,
                  mapType: widget.arg.mapType,
                  preferenceId: widget.arg.preferenceId),
            );
          } else if (state is RecentRouteSelectState) {
            if (homeBloc.nearByVechileSubscription != null) {
              homeBloc.nearByVechileSubscription?.cancel();
              homeBloc.nearByVechileSubscription = null;
            }
            final bookingArgs = BookingPageArguments(
                picklat: homeBloc.pickupAddressList.first.lat.toString(),
                picklng: homeBloc.pickupAddressList.first.lng.toString(),
                droplat: homeBloc.stopAddressList.last.lat.toString(),
                droplng: homeBloc.stopAddressList.last.lng.toString(),
                userData: widget.arg.userData,
                transportType: widget.arg.transportType,
                pickupAddressList: homeBloc.pickupAddressList,
                stopAddressList: homeBloc.stopAddressList,
                title: widget.arg.title,
                polyString: state.selectedRoute.polyLine,
                distance: (state.selectedRoute.totalDistance * 1000).toString(),
                duration: state.selectedRoute.totalTime.toString(),
                isOutstationRide: widget.arg.isOutstationRide,
                mapType: widget.arg.mapType,
                preferenceId: widget.arg.preferenceId);

            if (!bookingArgs.isOutstationRide) {
              Navigator.pushNamed(
                context,
                BookingPage.routeName,
                arguments: bookingArgs,
              );
            }
          } else if (state is ServiceNotAvailableState) {
            homeBloc.pickupAddressList.clear();
            homeBloc.stopAddressList.clear();
            homeBloc.add(UpdateEvent());
            showDialog(
              context: context,
              builder: (_) {
                return AlertDialog(
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Align(
                          alignment: homeBloc.textDirection == 'rtl'
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                          child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child: Icon(Icons.cancel_outlined,
                                  color: Theme.of(context).primaryColor))),
                      Center(
                        child: MyText(text: state.message, maxLines: 4),
                      ),
                    ],
                  ),
                  actions: [
                    Center(
                      child: CustomButton(
                        buttonName: AppLocalizations.of(context)!.okText,
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    )
                  ],
                );
              },
            );
          }
        },
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            final homeBloc = context.read<HomeBloc>();
            return Directionality(
              textDirection: homeBloc.textDirection == 'rtl'
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: GestureDetector(
                onTap: () {
                  FocusScope.of(context).requestFocus(FocusNode());
                },
                child: Scaffold(
                  backgroundColor: Colors.grey.shade50,
                  appBar: _buildMinimalistAppBar(context, homeBloc),
                  body: _buildMinimalistBody(context, size, homeBloc),
                  bottomNavigationBar:
                      _buildMinimalistBottomBar(context, homeBloc),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  PreferredSizeWidget _buildMinimalistAppBar(
      BuildContext context, HomeBloc homeBloc) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.grey.shade700, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      title: MyText(
        text: "Where to?",
        textStyle: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
      centerTitle: true,
      actions: [
        if (homeBloc.addressList.length < 4 && !widget.arg.isOutstationRide)
          Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: Icon(Icons.add_rounded, color: AppColors.primary, size: 20),
              onPressed: () => context.read<HomeBloc>().add(AddStopEvent()),
            ),
          ),
      ],
    );
  }

  Widget _buildMinimalistBody(
      BuildContext context, Size size, HomeBloc homeBloc) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Address Input Section
          _buildAddressInputSection(context, size, homeBloc),

          const SizedBox(height: 24),

          // Auto Search Results
          if (homeBloc.autoSearchPlaces.isNotEmpty)
            _buildAutoSearchResults(context, size, homeBloc),

          const SizedBox(height: 24),

          // Quick Actions
          _buildQuickActions(context, size, homeBloc),

          const SizedBox(height: 24),

          // Recent Places
          if (homeBloc.recentSearchPlaces.isNotEmpty)
            _buildRecentPlaces(context, size, homeBloc),

          const SizedBox(height: 100), // Bottom padding
        ],
      ),
    );
  }

  Widget _buildAddressInputSection(
      BuildContext context, Size size, HomeBloc homeBloc) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: List.generate(
          homeBloc.addressList.length,
          (index) {
            final controller =
                homeBloc.addressTextControllerList.elementAt(index);
            final isLast = index == homeBloc.addressList.length - 1;

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                border: isLast
                    ? null
                    : Border(
                        bottom:
                            BorderSide(color: Colors.grey.shade100, width: 1),
                      ),
              ),
              child: Row(
                children: [
                  // Icon
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: index == 0
                          ? AppColors.primary.withOpacity(0.1)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      index == 0
                          ? Icons.my_location_rounded
                          : Icons.location_on_rounded,
                      color:
                          index == 0 ? AppColors.primary : Colors.grey.shade600,
                      size: 20,
                    ),
                  ),

                  const SizedBox(width: 16),

                  // Text Field
                  Expanded(
                    child: TextField(
                      controller: controller,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                      decoration: InputDecoration(
                        hintText: index == 0
                            ? "Pickup location"
                            : isLast
                                ? "Where to?"
                                : "Add stop",
                        hintStyle: GoogleFonts.inter(
                          fontSize: 16,
                          color: Colors.grey.shade500,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (value) {
                        homeBloc.debouncer.run(() {
                          if (value.isEmpty) {
                            homeBloc.addressList[index] = AddressModel(
                              orderId: '',
                              address: '',
                              lat: 0,
                              lng: 0,
                              name: '',
                              number: '',
                              pickup: false,
                            );
                          }
                          homeBloc.add(SearchPlacesEvent(
                            context: context,
                            mapType: widget.arg.mapType,
                            countryCode: widget.arg.userData.countryCode,
                            latLng:
                                homeBloc.pickUpLatLng ?? homeBloc.currentLatLng,
                            enbleContryRestrictMap:
                                widget.arg.userData.enableCountryRestrictOnMap,
                            searchText: value,
                          ));
                        });
                      },
                      onTap: () {
                        homeBloc.isPickupSelect = index == 0;
                        homeBloc.choosenAddressIndex = index;
                        homeBloc.add(UpdateEvent());
                      },
                    ),
                  ),

                  // Clear Button
                  if (controller.text.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        controller.clear();
                        homeBloc.addressList[index] = AddressModel(
                          orderId: '',
                          address: '',
                          lat: 0,
                          lng: 0,
                          name: '',
                          number: '',
                          pickup: false,
                        );
                        homeBloc.add(UpdateEvent());
                      },
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildQuickActions(
      BuildContext context, Size size, HomeBloc homeBloc) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MyText(
            text: "Quick actions",
            textStyle: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionCard(
                  context,
                  icon: Icons.map_rounded,
                  title: "Select on map",
                  onTap: () {
                    homeBloc.add(SelectFromMapEvent(
                      selectedAddressIndex: homeBloc.choosenAddressIndex,
                      isPickUpEdit: homeBloc.isPickupSelect,
                    ));
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionCard(
                  context,
                  icon: Icons.favorite_border_rounded,
                  title: "Favorites",
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      FavoriteLocationPage.routeName,
                      arguments: FavouriteLocationPageArguments(
                        userData: widget.arg.userData,
                      ),
                    ).then((value) {
                      if (value != null) {
                        homeBloc.userData = value as UserDetail;
                        homeBloc.add(UpdateEvent());
                      }
                    });
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            MyText(
              text: title,
              textStyle: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentPlaces(
      BuildContext context, Size size, HomeBloc homeBloc) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MyText(
            text: "Recent places",
            textStyle: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: homeBloc.recentSearchPlaces.length,
              itemBuilder: (context, index) {
                final place = homeBloc.recentSearchPlaces[index];
                return ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.history_rounded,
                      color: Colors.grey.shade600,
                      size: 20,
                    ),
                  ),
                  title: MyText(
                    text: place.address.split(',')[0],
                    textStyle: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  subtitle: MyText(
                    text: place.address,
                    textStyle: GoogleFonts.inter(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () {
                    homeBloc.add(RecentSearchPlaceSelectEvent(
                      transportType: widget.arg.isOutstationRide
                          ? 'outstation'
                          : widget.arg.transportType,
                      address: place,
                      isPickupSelect: homeBloc.isPickupSelect,
                    ));
                  },
                );
              },
              separatorBuilder: (context, index) => Divider(
                height: 1,
                color: Colors.grey.shade100,
                indent: 76,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAutoSearchResults(
      BuildContext context, Size size, HomeBloc homeBloc) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MyText(
            text: "Search results",
            textStyle: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: homeBloc.autoSearchPlaces.length,
              itemBuilder: (context, index) {
                final place = homeBloc.autoSearchPlaces[index];
                return ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.location_on_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  title: MyText(
                    text: place.address,
                    textStyle: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () {
                    homeBloc.add(RecentSearchPlaceSelectEvent(
                      transportType: widget.arg.isOutstationRide
                          ? 'outstation'
                          : widget.arg.transportType,
                      address: place,
                      isPickupSelect: homeBloc.isPickupSelect,
                    ));
                  },
                );
              },
              separatorBuilder: (context, index) => Divider(
                height: 1,
                color: Colors.grey.shade100,
                indent: 76,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMinimalistBottomBar(BuildContext context, HomeBloc homeBloc) {
    final isComplete =
        !homeBloc.addressList.any((element) => element.address.isEmpty);

    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: CustomButton(
          buttonName: "Continue",
          buttonColor: isComplete
              ? AppColors.primary
              : AppColors.primary.withOpacity(0.3),
          onTap: isComplete
              ? () {
                  homeBloc.add(ConfirmRideAddressEvent(
                    rideType:
                        widget.arg.isOutstationRide ? 'outstation' : 'taxi',
                    addressList: homeBloc.addressList,
                  ));
                }
              : null,
        ),
      ),
    );
  }
}
