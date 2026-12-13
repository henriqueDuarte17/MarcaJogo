enum UserRole {  //enum que define os tipos de utilizadores
  admin('Administrador'),
  player('Jogador'),
  manager('Gestor de clube');

  const UserRole(this.label);
  final String label;      //associa um texto a cada opção
}

class AppUser {  //classe que guarda os dados do utilizador
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final bool isBlocked;
  final String? avatarUrl; //string? significa que o campo é opcional

  const AppUser({ //controi a classe "required" significa que é obrigatório
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.isBlocked,
    this.avatarUrl,
  });
// converte o Json em objetos AppUser
  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Sem Nome',
      email: json['email'] as String? ?? 'Sem Email',
      // byName converte 'player' no valor UserRole.player
      role: _parseRole(json['role'] as String?),
      isBlocked: json['is_blocked'] as bool? ?? false,
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  /// Cria uma cópia deste utilizador mudando só os campos indicados.
  /// Usado no painel de admin para atualizar a lista sem voltar à base de dados.
  AppUser copyWith({UserRole? role, bool? isBlocked}) {
    return AppUser(
      id: id,
      name: name,
      email: email,
      role: role ?? this.role, // se não vier valor novo, mantém o atual
      isBlocked: isBlocked ?? this.isBlocked,
      avatarUrl: avatarUrl,
    );
  }

  static UserRole _parseRole(String? roleStr) {
    if (roleStr == null) return UserRole.player;
    try {
      return UserRole.values.byName(roleStr);
    } catch (_) {
      return UserRole.player;
    }
  }
}