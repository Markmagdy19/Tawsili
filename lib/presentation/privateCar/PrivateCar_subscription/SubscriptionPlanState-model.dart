import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

// 1. Define the state model
class SubscriptionPlanState {
  final Set<String> selectedDaysOfWeek;
  final TimeOfDay pickUpTime;
  final TimeOfDay dropOffTime;

  SubscriptionPlanState({
    required this.selectedDaysOfWeek,
    required this.pickUpTime,
    required this.dropOffTime,
  });

  SubscriptionPlanState copyWith({
    Set<String>? selectedDaysOfWeek,
    TimeOfDay? pickUpTime,
    TimeOfDay? dropOffTime,
  }) {
    return SubscriptionPlanState(
      selectedDaysOfWeek: selectedDaysOfWeek ?? this.selectedDaysOfWeek,
      pickUpTime: pickUpTime ?? this.pickUpTime,
      dropOffTime: dropOffTime ?? this.dropOffTime,
    );
  }
}

// 2. Define the StateNotifier to manage the state
class SubscriptionPlanNotifier extends StateNotifier<SubscriptionPlanState> {
  SubscriptionPlanNotifier()
      : super(SubscriptionPlanState(
    selectedDaysOfWeek: {},
    pickUpTime: TimeOfDay(hour: 0, minute: 0),
    dropOffTime: TimeOfDay(hour: 0, minute: 0),
  ));

  void toggleDay(String day) {
    final newDays = Set<String>.from(state.selectedDaysOfWeek);
    if (newDays.contains(day)) {
      newDays.remove(day);
    } else {
      newDays.add(day);
    }
    state = state.copyWith(selectedDaysOfWeek: newDays);
  }

  void setPickUpTime(TimeOfDay newTime) {
    state = state.copyWith(pickUpTime: newTime);
  }

  void setDropOffTime(TimeOfDay newTime) {
    state = state.copyWith(dropOffTime: newTime);
  }
}

// 3. Define the provider
final subscriptionPlanProvider = StateNotifierProvider<SubscriptionPlanNotifier, SubscriptionPlanState>((ref) {
  return SubscriptionPlanNotifier();
});