
class Admin {
  final String id;
  final String name;
  final String email;
  final String password;
  final String phone;
  final String compagny_id;
  final int synchronise;

  const Admin(
      {required this.id,
      required this.name,
      required this.email,
      required this.password,
      required this.phone,
      required this.compagny_id,
      required this.synchronise});
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "email": email,
      "password": password,
      "phone": phone,
      "compagny_id": compagny_id,
      'synchronise': synchronise
    };
  }
}
