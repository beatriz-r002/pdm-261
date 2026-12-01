# Avaliação 09 — Consumo de API REST e ListView Dinâmica em Flutter

Aplicação desenvolvida em **Flutter/Dart** que consome a **PokéAPI** via requisições HTTP `GET`, converte os dados JSON em objetos tipados (`Pokemon`) e exibe os resultados em tempo real através de um `ListView.builder`.

## Funcionalidades Implementadas
- **Consumo de API REST (`http`):** Requisições assíncronas com tratamento de `timeout` e falhas de rede.
- **Busca em Tempo Real:** Filtro dinâmico por nome ou número da Pokédex com *debounce*.
- **Consulta de Detalhes:** Requisição secundária ao tocar em um card, exibindo tipo, altura e peso em um modal.
- **Gestão de Estado (`setState`) e Atualização:** Indicador de carregamento (`CircularProgressIndicator`), *pull-to-refresh* (`RefreshIndicator`) e tela de erro amigável com opção de tentar novamente.

## Evidências de Execução

| Tela Inicial | Busca em Tempo Real |
| :---: | :---: |
| ![Tela Inicial](app_pokemon_api/img/Tela%20Inicial.png) | ![Busca](app_pokemon_api/img/Pesquisa.png) |

| Detalhes do Pokémon | Tratamento de Erro (Offline) |
| :---: | :---: |
| ![Detalhes](app_pokemon_api/img/Detalhes.png) | ![Erro Offline](app_pokemon_api/img/Erro.png) |
