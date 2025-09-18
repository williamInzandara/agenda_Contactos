
class Contact {
  int? id;
  String name;
  String phone;
  String? email;
  String? address;

  Contact({
    this.id,
    required this.name,
    required this.phone,
    this.email,
    this.address,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'address': address,
      };

  factory Contact.fromMap(Map<String, dynamic> map) => Contact(
        id: map['id'] as int?,
        name: (map['name'] ?? '') as String,
        phone: (map['phone'] ?? '') as String,
        email: map['email'] as String?,
        address: map['address'] as String?,
      );
}
