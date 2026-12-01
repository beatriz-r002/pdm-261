import 'dart:async';
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'pokemon_model.dart';

void main() {
  runApp(const MeuApp());
}

class MeuApp extends StatelessWidget {
  const MeuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pokédex Interativa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.red,
        useMaterial3: true,
      ),
      home: const TelaPokemons(),
    );
  }
}

class TelaPokemons extends StatefulWidget {
  const TelaPokemons({super.key});

  @override
  State<TelaPokemons> createState() => _TelaPokemonsState();
}

class _TelaPokemonsState extends State<TelaPokemons> {
  final ApiService _apiService = ApiService();
  final TextEditingController _buscaController = TextEditingController();
  Timer? _debounce;

  List<Pokemon> _pokemons = [];
  bool _carregando = true;
  String? _mensagemErro;

  @override
  void initState() {
    super.initState();
    _carregarPokemons();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _buscaController.dispose();
    super.dispose();
  }

  Future<void> _carregarPokemons({String filtro = ''}) async {
    setState(() {
      _carregando = true;
      _mensagemErro = null;
    });

    try {
      final resultado = await _apiService.buscarPokemons(filtro: filtro);
      setState(() {
        _pokemons = resultado;
        _carregando = false;
      });
    } catch (e) {
      setState(() {
        _mensagemErro = e.toString().replaceAll('Exception: ', '');
        _carregando = false;
      });
    }
  }

  void _aoDigitarBusca(String texto) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _carregarPokemons(filtro: texto);
    });
  }

  void _mostrarDetalhes(Pokemon pokemon) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return FutureBuilder<dynamic>(
          future: _apiService.buscarDetalhesPokemon(pokemon.numero),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 220,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (snapshot.hasError || !snapshot.hasData) {
              return const SizedBox(
                height: 180,
                child: Center(child: Text('Erro ao buscar detalhes na API.')),
              );
            }

            final dados = snapshot.data;
            final tipos = (dados['types'] as List)
                .map((t) => t['type']['name'].toString().toUpperCase())
                .join(' / ');
            final altura = (dados['height'] ?? 0) / 10;
            final peso = (dados['weight'] ?? 0) / 10;

            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.network(pokemon.imagemUrl, height: 110),
                  const SizedBox(height: 8),
                  Text(
                    '#${pokemon.numero} - ${pokemon.nome}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Chip(label: Text('Tipo: $tipos')),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text('Altura: ${altura.toStringAsFixed(1)} m',
                          style: const TextStyle(fontSize: 16)),
                      Text('Peso: ${peso.toStringAsFixed(1)} kg',
                          style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokédex em Tempo Real'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: _buscaController,
              onChanged: _aoDigitarBusca,
              decoration: InputDecoration(
                hintText: 'Buscar Pokémon por nome ou número (ex: Pikachu, 25)...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _buscaController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _buscaController.clear();
                          _carregarPokemons();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
              ),
            ),
          ),
          Expanded(child: _construirCorpo()),
        ],
      ),
    );
  }

  Widget _construirCorpo() {
    if (_carregando) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Consultando PokéAPI...'),
          ],
        ),
      );
    }

    if (_mensagemErro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                _mensagemErro!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () =>
                    _carregarPokemons(filtro: _buscaController.text),
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    if (_pokemons.isEmpty) {
      return const Center(
        child: Text(
          'Nenhum Pokémon encontrado para essa busca.',
          style: TextStyle(fontSize: 16),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _carregarPokemons(filtro: _buscaController.text),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _pokemons.length,
        itemBuilder: (context, index) {
          final pokemon = _pokemons[index];
          return Card(
            elevation: 3,
            margin: const EdgeInsets.symmetric(vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              onTap: () => _mostrarDetalhes(pokemon),
              contentPadding: const EdgeInsets.all(12),
              leading: Image.network(
                pokemon.imagemUrl,
                width: 65,
                height: 65,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.catching_pokemon, size: 48),
              ),
              title: Text(
                pokemon.nome,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text('Pokédex Nº #${pokemon.numero} • Toque para detalhes'),
              trailing: const Icon(Icons.chevron_right),
            ),
          );
        },
      ),
    );
  }
}