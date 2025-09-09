// import 'dart:convert';
//
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:web_socket_channel/web_socket_channel.dart';
//
// enum HomeCardType {
//   none,
//   upcomingPrivateRide,
//   upcomingSchoolBusRide,
//   privateDriverOnWay,
//   schoolBusOnWay,
// }
//
// class HomeCardState {
//   final HomeCardType activeCard;
//
//   HomeCardState(this.activeCard);
//
//   HomeCardState copyWith({HomeCardType? activeCard}) {
//     return HomeCardState(activeCard ?? this.activeCard);
//   }
// }
//
// class HomeCardNotifier extends StateNotifier<HomeCardState> {
//   HomeCardNotifier() : super(HomeCardState(HomeCardType.none));
//
//   void showUpcomingPrivateRide() {
//     state = state.copyWith(activeCard: HomeCardType.upcomingPrivateRide);
//   }
//
//   void showUpcomingSchoolBusRide() {
//     state = state.copyWith(activeCard: HomeCardType.upcomingSchoolBusRide);
//   }
//
//   void showPrivateDriverOnWay() {
//     state = state.copyWith(activeCard: HomeCardType.privateDriverOnWay);
//   }
//
//   void showSchoolBusOnWay() {
//     state = state.copyWith(activeCard: HomeCardType.schoolBusOnWay);
//   }
//
//   void hideAllRideCards() {
//     state = state.copyWith(activeCard: HomeCardType.none);
//   }
//
//
//   void updateCardType(Map<String, dynamic> message) {
//
//     final String type = message['type'] as String? ?? '';
//
//     switch (type) {
//       case 'UPCOMING_PRIVATE_RIDE':
//         showUpcomingPrivateRide();
//         break;
//       case 'UPCOMING_SCHOOL_BUS_RIDE':
//         showUpcomingSchoolBusRide();
//         break;
//       case 'PRIVATE_DRIVER_ON_WAY':
//         showPrivateDriverOnWay();
//         break;
//       case 'SCHOOL_BUS_ON_WAY':
//         showSchoolBusOnWay();
//         break;
//       case 'NO_ACTIVE_RIDE':
//         hideAllRideCards();
//         break;
//       default:
//         showUpcomingPrivateRide();
//         print('WebSocket: Unknown message type "$type". Defaulting to Upcoming Private Ride.');
//         break;
//     }
//   }
//
//   void connectWebSocket() {
//     final channel = WebSocketChannel.connect(Uri.parse("wss://ws.postman-echo.com/raw"));
//     channel.stream.listen((message) {
//       try {
//         final decodedMessage = jsonDecode(message) as Map<String, dynamic>;
//         updateCardType(decodedMessage);
//       } catch (e) {
//         print('WebSocket Error parsing message: $e');
//         showUpcomingPrivateRide();
//       }
//     }, onError: (error) {
//       print('WebSocket Error: $error');
//       showUpcomingPrivateRide();
//     }, onDone: () {
//       print('WebSocket Disconnected');
//       showUpcomingPrivateRide();
//     });
//   }
// }
//
//
// final homeCardProvider = StateNotifierProvider<HomeCardNotifier, HomeCardState>(
//       (ref) => HomeCardNotifier(),
// );