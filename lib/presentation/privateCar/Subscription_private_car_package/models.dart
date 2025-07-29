class ApiResponse {
  final String message;
  final bool status;
  final SubscriptionData data;

  ApiResponse({
    required this.message,
    required this.status,
    required this.data,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(
      message: json['message'] as String,
      status: json['status'] as bool,
      data: SubscriptionData.fromJson(json['data'] as Map<String, dynamic>),
    );
  }
}

class SubscriptionData {
  final Subscription subscription;

  SubscriptionData({required this.subscription});

  factory SubscriptionData.fromJson(Map<String, dynamic> json) {
    // Directly parse the incoming JSON as a Subscription object
    // as the API response 'data' field directly contains the subscription details.
    return SubscriptionData(
      subscription: Subscription.fromJson(json),
    );
  }
}

class Subscription {
  final int id;
  final String code;
  final String subscriptionDate;
  final String subscriptionRenewalDate;
  final List<Address> addresses;
  final List<String> weekdays;
  final List<TimeEntry> time;
  final double subscriptionFees;
  final double discount;
  final double total;

  Subscription({
    required this.id,
    required this.code,
    required this.subscriptionDate,
    required this.subscriptionRenewalDate,
    required this.addresses,
    required this.weekdays,
    required this.time,
    required this.subscriptionFees,
    required this.discount,
    required this.total,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) {
    var addressesList = json['addresses'] as List;
    List<Address> addresses =
    addressesList.map((i) => Address.fromJson(i as Map<String, dynamic>)).toList();

    var weekdaysList = json['weekdays'] as List;
    List<String> weekdays =
    weekdaysList.map((i) => i.toString()).toList();

    var timeList = json['time'] as List;
    List<TimeEntry> timeEntries =
    timeList.map((i) => TimeEntry.fromJson(i as Map<String, dynamic>)).toList();

    return Subscription(
      id: json['id'] as int,
      code: json['code'] as String,
      subscriptionDate: json['subscription_date'] as String,
      subscriptionRenewalDate: json['subscription_renewal_date'] as String,
      addresses: addresses,
      weekdays: weekdays,
      time: timeEntries,
      subscriptionFees: (json['subscription_fees'] as num).toDouble(),
      discount: (json['discount'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
    );
  }
}

class Address {
  final int id;
  final String? title; // This can be null
  final String address;
  final double lng;
  final double lat;

  Address({
    required this.id,
    this.title, // Made optional
    required this.address,
    required this.lng,
    required this.lat,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'] as int,
      title: json['label'] as String?, // Use 'label' from API response and make it nullable
      address: json['address'] as String,
      lng: (json['longitude'] as num).toDouble(), // Use 'longitude' from API response
      lat: (json['latitude'] as num).toDouble(), // Use 'latitude' from API response
    );
  }
}

class TimeEntry {
  final int addressId;
  final String time;

  TimeEntry({
    required this.addressId,
    required this.time,
  });

  factory TimeEntry.fromJson(Map<String, dynamic> json) {
    return TimeEntry(
      addressId: json['address_id'] as int,
      time: json['time'] as String,
    );
  }
}