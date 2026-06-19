enum UserRole {
  admin(0),
  capoCantiere(1),
  operaio(2);

  final int id;
  const UserRole(this.id);

  // Metodo factory per mappare l'intero del DB all'Enum
  static UserRole fromId(int id) {
    return UserRole.values.firstWhere(
          (role) => role.id == id,
      orElse: () => UserRole.operaio,
    );
  }
}