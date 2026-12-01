import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'pokemon_model.dart';

class ApiService {
  static const String _baseUrl = 'https://pokeapi.co/api/v2/pokemon';

  Future<List<Pokemon>> buscarPokemons({String filtro = ''}) async {
    try {
      final termo = filtro.trim().toLowerCase();

      if (termo.isNotEmpty) {
        final responseLista = await http
            .get(Uri.parse('$_baseUrl?limit=1000'))
            .timeout(const Duration(seconds: 15));

        if (responseLista.statusCode == 200) {
          final dados = jsonDecode(utf8.decode(responseLista.bodyBytes));
          final List<dynamic> todos = dados['results'] ?? [];

          final filtrados = todos.where((item) {
            final nome = item['name'].toString().toLowerCase();
            final url = item['url'].toString();
            return nome.contains(termo) || url.contains('/$termo/');
          }).toList();

          return filtrados.map((item) => Pokemon.fromJson(item)).toList();
        } else {
          throw Exception('Erro na API (Status ${responseLista.statusCode})');
        }
      }

      final response = await http
          .get(Uri.parse('$_baseUrl?limit=50'))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final dadosJson = jsonDecode(utf8.decode(response.bodyBytes));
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

  Future<dynamic> buscarDetalhesPokemon(String numero) async {
    final id = int.parse(numero).toString();
    final response = await http
        .get(Uri.parse('$_baseUrl/$id'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Não foi possível carregar os detalhes.');
    }
  }
}