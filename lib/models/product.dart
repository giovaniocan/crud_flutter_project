class Product {
  final int? id;
  final String nome;
  final double preco;
  final String descricao;
  final String categoria;
  final String imagem;

  const Product({
    this.id,
    required this.nome,
    required this.preco,
    required this.descricao,
    required this.categoria,
    required this.imagem,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int?,
      nome: (json['title'] ?? json['nome'] ?? '') as String,
      preco: (json['price'] as num?)?.toDouble() ??
          (json['preco'] as num?)?.toDouble() ??
          0,
      descricao: (json['description'] ?? json['descricao'] ?? '') as String,
      categoria: (json['category'] ?? json['categoria'] ?? 'Sem categoria')
          as String,
      imagem: (json['image'] ?? json['imagem'] ?? '') as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': nome,
      'price': preco,
      'description': descricao,
      'category': categoria,
      'image': imagem,
    };
  }

  Product copyWith({
    int? id,
    String? nome,
    double? preco,
    String? descricao,
    String? categoria,
    String? imagem,
  }) {
    return Product(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      preco: preco ?? this.preco,
      descricao: descricao ?? this.descricao,
      categoria: categoria ?? this.categoria,
      imagem: imagem ?? this.imagem,
    );
  }
}
