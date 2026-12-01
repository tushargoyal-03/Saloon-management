class EventsModel {
  bool? success;
  int? count;
  Data? data;
  List<Events>? events;

  EventsModel({this.success, this.count, this.data, this.events});

  EventsModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    count = json['count'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
    if (json['events'] != null) {
      events = <Events>[];
      json['events'].forEach((v) {
        events!.add(Events.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['count'] = count;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    if (events != null) {
      data['events'] = events!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Data {
  List<Events>? events;

  Data({this.events});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['events'] != null) {
      events = <Events>[];
      json['events'].forEach((v) {
        events!.add(Events.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (events != null) {
      data['events'] = events!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Events {
  String? sId;
  String? title;
  String? category;
  String? description;
  String? image;
  String? imageUrl;
  String? startDateTime;
  String? endDateTime;
  Branch? branch;
  String? location;
  int? totalSeats;
  int? registeredSeats;
  int? availableSeats;
  String? registrationDeadline;
  String? status;
  bool? isFeatured;
  bool? registrationEnabled;
  String? discountType;
  int? discountValue;
  int? maxDiscountAmount;
  int? minOrderAmount;
  bool? appliesToAllServices;
  String? offerBadge;
  bool? isRegistrationOpen;
  bool? alreadyRegistered;

  Events({
    this.sId,
    this.title,
    this.category,
    this.description,
    this.image,
    this.imageUrl,
    this.startDateTime,
    this.endDateTime,
    this.branch,
    this.location,
    this.totalSeats,
    this.registeredSeats,
    this.availableSeats,
    this.registrationDeadline,
    this.status,
    this.isFeatured,
    this.registrationEnabled,
    this.discountType,
    this.discountValue,
    this.maxDiscountAmount,
    this.minOrderAmount,
    this.appliesToAllServices,
    this.offerBadge,
    this.isRegistrationOpen,
    this.alreadyRegistered,
  });

  Events.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    title = json['title'];
    category = json['category'];
    description = json['description'];
    image = json['image'];
    imageUrl = json['imageUrl'];
    startDateTime = json['startDateTime'];
    endDateTime = json['endDateTime'];
    branch = json['branch'] != null ? Branch.fromJson(json['branch']) : null;
    location = json['location'];
    totalSeats = json['totalSeats'];
    registeredSeats = json['registeredSeats'];
    availableSeats = json['availableSeats'];
    registrationDeadline = json['registrationDeadline'];
    status = json['status'];
    isFeatured = json['isFeatured'];
    registrationEnabled = json['registrationEnabled'];
    discountType = json['discountType'];
    discountValue = json['discountValue'];
    maxDiscountAmount = json['maxDiscountAmount'];
    minOrderAmount = json['minOrderAmount'];
    appliesToAllServices = json['appliesToAllServices'];
    offerBadge = json['offerBadge'];
    isRegistrationOpen = json['isRegistrationOpen'];
    alreadyRegistered = json['alreadyRegistered'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['title'] = title;
    data['category'] = category;
    data['description'] = description;
    data['image'] = image;
    data['imageUrl'] = imageUrl;
    data['startDateTime'] = startDateTime;
    data['endDateTime'] = endDateTime;
    if (branch != null) {
      data['branch'] = branch!.toJson();
    }
    data['location'] = location;
    data['totalSeats'] = totalSeats;
    data['registeredSeats'] = registeredSeats;
    data['availableSeats'] = availableSeats;
    data['registrationDeadline'] = registrationDeadline;
    data['status'] = status;
    data['isFeatured'] = isFeatured;
    data['registrationEnabled'] = registrationEnabled;
    data['discountType'] = discountType;
    data['discountValue'] = discountValue;
    data['maxDiscountAmount'] = maxDiscountAmount;
    data['minOrderAmount'] = minOrderAmount;
    data['appliesToAllServices'] = appliesToAllServices;
    data['offerBadge'] = offerBadge;
    data['isRegistrationOpen'] = isRegistrationOpen;
    data['alreadyRegistered'] = alreadyRegistered;
    return data;
  }
}

class Branch {
  String? sId;
  String? name;
  String? code;
  String? city;
  String? address;

  Branch({this.sId, this.name, this.code, this.city, this.address});

  Branch.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    name = json['name'];
    code = json['code'];
    city = json['city'];
    address = json['address'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['name'] = name;
    data['code'] = code;
    data['city'] = city;
    data['address'] = address;
    return data;
  }
}
