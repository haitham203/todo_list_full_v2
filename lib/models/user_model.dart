class User {
  int? id;
  String? username;
  String? email;
  String? firstName;
  String? lastName;
  String? image;
  String? phone;
  String? birthDate;
  String? gender;
  String? address;
  String? city;
  String? state;
  String? postalCode;
  String? university;
  String? company;
  String? jobTitle;
  String? createdAt;

  User({
    this.id,
    this.username,
    this.email,
    this.firstName,
    this.lastName,
    this.image,
    this.phone,
    this.birthDate,
    this.gender,
    this.address,
    this.city,
    this.state,
    this.postalCode,
    this.university,
    this.company,
    this.jobTitle,
    this.createdAt,
  });

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    username = json['username'];
    email = json['email'];
    firstName = json['firstName'] ?? json['first_name'];
    lastName = json['lastName'] ?? json['last_name'];
    image = json['image'];
    phone = json['phone'];
    birthDate = json['birthDate'] ?? json['birth_date'];
    gender = json['gender'];
    address = json['address']?['address'] ?? json['address'];
    city = json['address']?['city'] ?? json['city'];
    state = json['address']?['state'] ?? json['state'];
    postalCode = json['address']?['postalCode'] ?? json['postal_code'];
    university = json['university'];
    company = json['company']?['name'] ?? json['company'];
    jobTitle = json['company']?['title'] ?? json['job_title'];
    createdAt = json['createdAt'] ?? json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['username'] = username;
    data['email'] = email;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['image'] = image;
    data['phone'] = phone;
    data['birthDate'] = birthDate;
    data['gender'] = gender;
    data['address'] = address;
    data['city'] = city;
    data['state'] = state;
    data['postalCode'] = postalCode;
    data['university'] = university;
    data['company'] = company;
    data['jobTitle'] = jobTitle;
    data['createdAt'] = createdAt;
    return data;
  }
}
