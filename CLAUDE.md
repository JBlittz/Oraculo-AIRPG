# Oráculo — regras do projeto

## Git / GitHub
- **Somente a branch `master` existe no GitHub** e ela é a branch padrão.
  Não criar nem enviar nenhuma outra branch (nada de `claude/...`, `feature/...`
  ou similares). Commits vão direto para `master`; não abrir pull requests
  sem o usuário pedir.
- Todo push na `master` dispara o workflow `.github/workflows/build-apk.yml`,
  que gera o APK. Rodar `flutter analyze` e `flutter test` antes de enviar.

## Projeto
- App Flutter chamado **Oráculo** (id do pacote `dev.jblittz.airpg`).
- Versão 1.0: IA local + chat, memória fixa, imagens da campanha, fundo do
  chat e campanha com regras (Cinzas de Velmora). Detalhes em `README.md`.
  Push de tag `v*` gera release com o APK.
- Modelo recomendado/padrão: Gemma 4 E2B (`ModelCatalog.defaultModel`). Os
  modelos ficam no armazenamento privado do app (`files/models`), fora do
  backup; desinstalar o app apaga todos.
- Criação de campanha: `application/campaign/CampaignBuilder` (mundo → classe
  → jogador, em segundo plano; estado em `ChatSessions.setupStatus`); a tela
  `CampaignSetupPage` só mostra o carregamento. O plano secreto nunca é exibido.
  Mundos em `engine/world.dart` (`builtInWorlds`, `mundoLivre`); classes
  próprias passam por `engine/custom_class.dart`.
- Testes/ataques/habilidades do Mestre viram mensagens `MessageRole.roll`
  (cartão "Rolar"); o motor só rola ao toque (`ChatController.rollPending`).
- Texto exibido no app não usa a voz do assistente (nada de "eu...", "[Inferência]").
- `lib/engine/`: motor de regras em Dart puro (dados, perícias, personagem,
  combate, mundo). O Mestre nunca escreve números: pede operações
  `[[NOME: …]]` e `application/rpg/tool_executor.dart` as executa.
- Marcações do Mestre (`[[MEMÓRIA]]`, `[[IMAGEM]]`, `[[FUNDO]]` e as
  operações) são lidas só por `application/chat/reply_protocol.dart` e saem do
  texto exibido e do histórico. Imagens (role `image`) nunca entram no contexto.
- Download dos modelos: `background_downloader` (segundo plano, notificação);
  o manifesto Android declara os serviços/permissões dele. Modelos têm
  `kind` texto/imagem; só os de texto podem ser o Mestre.
- Camadas: `domain` → `application` → `infrastructure` → `presentation`;
  `app/` faz a composição. Só `infrastructure/ai/gemma_litert_provider.dart`
  pode importar os pacotes de inferência (`flutter_edge_ai*`), e só
  `infrastructure/ai/llamadart_image_generator.dart` importa `llamadart`.
  Imagens ficam em `files/images/<campanha>/` (`FileImageStorage`).
- Código gerado do Drift (`*.g.dart`) fica versionado; regenerar com
  `dart run build_runner build --delete-conflicting-outputs` ao mudar tabelas.
- Flutter 3.50.3 (Material vem de `package:material_ui/material_ui.dart`).
- Ícone: `assets/branding/icon.svg`. Os PNGs do Android/iOS foram gerados a
  partir dele.
- Android: `minSdk 30` e somente `arm64-v8a` (exigências do LiteRT-LM).
- Textos da interface em português do Brasil. Não afirmar como verificado o
  que não foi testado em aparelho.
