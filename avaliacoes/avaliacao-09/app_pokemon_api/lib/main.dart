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
      title: 'Pokédex API',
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

  List<Pokemon> _pokemons = [];
  bool _carregando = true;
  String? _mensagemErro;

  @override
  void initState() {
    super.initState();
    _carregarPokemons();
  }

  Future<void> _carregarPokemons() async {
    setState(() {
      _carregando = true;
      _mensagemErro = null;
    });

    try {
      final resultado = await _apiService.buscarPokemons();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokédex - Consumo de API'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _construirCorpo(),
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
            Text('Carregando Pokémons...'),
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
                onPressed: _carregarPokemons,
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _carregarPokemons,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _pokemons.length,
        itemBuilder: (context, index) {
          final pokemon = _pokemons[index];
          return Card(
            elevation: 3,
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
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
              subtitle: Text('Pokédex Nº #${pokemon.numero}'),
              trailing: const Icon(Icons.catching_pokemon, color: Colors.redAccent),
            ),
          );
        },
      ),
    );
  }
}