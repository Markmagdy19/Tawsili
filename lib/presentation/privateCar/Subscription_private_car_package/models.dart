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
    return SubscriptionData(
      subscription: Subscription.fromJson(json),
    );
  }
}

class Subscription {
  final int id;
  final String code;
  // MODIFIED: Changed from String to String? to allow null values
  final String? subscriptionDate;
  final String? subscriptionRenewalDate;
  final List<Address> addresses;
  final List<String> weekdays;
  final List<TimeEntry> time;
  final double subscriptionFees;
  final double discount;
  final double total;
  final String? cancelledAt;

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
    this.cancelledAt,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) {
    final List<dynamic> addressesJson = json['addresses'] as List<dynamic>;
    List<Address> addresses = addressesJson.map((i) =>
        Address.fromJson(i as Map<String, dynamic>)).toList();

    final List<dynamic> weekdaysJson = json['weekdays'] as List<dynamic>;
    List<String> weekdays = weekdaysJson.map((i) => i as String).toList();

    final List<dynamic> timeJson = json['time'] as List<dynamic>;
    List<TimeEntry> timeEntries = timeJson.map((i) =>
        TimeEntry.fromJson(i as Map<String, dynamic>)).toList();

    return Subscription(
      id: json['id'] as int,
      code: json['code'] as String,
      // MODIFIED: Cast to String? to handle null from API
      subscriptionDate: json['subscription_date'] as String?,
      // MODIFIED: Cast to String? to handle null from API
      subscriptionRenewalDate: json['subscription_renewal_date'] as String?,
      addresses: addresses,
      weekdays: weekdays,
      time: timeEntries,
      subscriptionFees: (json['subscription_fees'] ?? 0).toDouble(),
      discount: (json['discount'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
      cancelledAt: json['cancelled_at'] as String?,
    );
  }
}

class Address {
  final int id;
  final String? title;
  final String address;
  final double lng;
  final double lat;

  Address({
    required this.id,
    this.title,
    required this.address,
    required this.lng,
    required this.lat,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'] as int,
      title: json['label'] as String?,
      address: json['address'] as String,
      lng: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      lat: (json['latitude'] as num?)?.toDouble() ?? 0.0,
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