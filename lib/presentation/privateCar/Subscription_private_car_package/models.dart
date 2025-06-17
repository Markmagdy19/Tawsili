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
      message: json['message'],
      status: json['status'],
      data: SubscriptionData.fromJson(json['data']),
    );
  }
}

class SubscriptionData {
  final Subscription subscription;

  SubscriptionData({required this.subscription});

  factory SubscriptionData.fromJson(Map<String, dynamic> json) {
    return SubscriptionData(
      subscription: Subscription.fromJson(json['subscription']),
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
    addressesList.map((i) => Address.fromJson(i)).toList();

    var weekdaysList = json['weekdays'] as List;
    List<String> weekdays =
    weekdaysList.map((i) => i.toString()).toList();

    var timeList = json['time'] as List;
    List<TimeEntry> timeEntries =
    timeList.map((i) => TimeEntry.fromJson(i)).toList();

    return Subscription(
      id: json['id'],
      code: json['code'],
      subscriptionDate: json['subscription_date'],
      subscriptionRenewalDate: json['subscription_renewal_date'],
      addresses: addresses,
      weekdays: weekdays,
      time: timeEntries,
      subscriptionFees: json['subscription_fees'].toDouble(),
      discount: json['discount'].toDouble(),
      total: json['total'].toDouble(),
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
      id: json['id'],
      title: json['title'],
      address: json['address'],
      lng: json['lng'].toDouble(),
      lat: json['lat'].toDouble(),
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
      addressId: json['address_id'],
      time: json['time'],
    );
  }
}

