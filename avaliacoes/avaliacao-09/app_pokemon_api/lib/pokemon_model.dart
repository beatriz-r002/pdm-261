class Pokemon {
  final String nome;
  final String numero;
  final String imagemUrl;

  Pokemon({
    required this.nome,
    required this.numero,
    required this.imagemUrl,
  });

  factory Pokemon.fromJson(Map<String, dynamic> json) {
    final String nomeBruto = json['name'] ?? 'desconhecido';
    final String urlDetalhes = json['url'] ?? '';

    // Extrai o ID da URL (ex: "https://pokeapi.co/api/v2/pokemon/25/" -> "25")
    final partes = urlDetalhes.split('/').where((p) => p.isNotEmpty).toList();
    final id = partes.isNotEmpty ? partes.last : '1';

    return Pokemon(
      nome: nomeBruto[0].toUpperCase() + nomeBruto.substring(1),
      numero: id.padLeft(3, '0'),
      imagemUrl:
          'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png',
    );
  }
}