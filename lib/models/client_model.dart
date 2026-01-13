class ClientModel {
  String name;
  String email;
  String phone;
  String? company;
  String? address;

  ClientModel({
    required this.name,
    required this.email,
    required this.phone,
    this.company,
    this.address,
  });

  factory ClientModel.fromMap(Map<String, dynamic> map) {
    return ClientModel(
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      company: map['company'],
      address: map['address'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'company': company,
      'address': address,
    };
  }

  bool validate() {
    return name.isNotEmpty && email.isNotEmpty && phone.isNotEmpty;
  }
}