class Item {
  final int? id;
  final String name;
  final String category;
  final String description;
  final String status;

  static const statuses = ['Quero ouvir', 'Ouvindo', 'Ouvida'];

  const Item({
    this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.status,
  });

  // Converte a linha do SQLite em um objeto Dart.
  factory Item.fromMap(Map<String, Object?> map) {
    return Item(
      id: map['id'] as int,
      name: map['name'] as String,
      category: map['category'] as String,
      description: map['description'] as String,
      status: map['status'] as String,
    );
  }

  // As chaves correspondem às colunas. O SQLite gera o ID no cadastro.
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name.trim(),
      'category': category.trim(),
      'description': description.trim(),
      'status': status,
    };
  }
}
