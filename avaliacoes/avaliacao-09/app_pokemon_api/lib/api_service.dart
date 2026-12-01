import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'pokemon_model.dart';

class ApiService {
  static const String _url = 'https://pokeapi.co/api/v2/pokemon?limit=50';

  Future<List<Pokemon>> buscarPokemons() async {
    try {
      final response = await http
          .get(Uri.parse(_url))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final Map<String, dynamic> dadosJson =
            jsonDecode(utf8.decode(response.bodyBytes));
        final List<dynamic> resultados = dadosJson['results'] ?? [];

        return resultados.map((item) => Pokemon.fromJson(item)).toList();
      } else {
        throw Exception('Erro na API (Status ${response.statusCode})');
      }
    } on TimeoutException {
      throw Exception('Tempo limite excedido (Timeout). Tente novamente.');
    } catch (e) {
      throw Exception('Sem conexão com a internet ou falha na requisição.');
    }
  }
}