# Oráculo — RPG solo com IA local

Aplicativo Flutter de RPG de mesa solo por texto em que um modelo de IA
executado **no próprio aparelho** faz o papel de Mestre. Depois de instalado o
modelo, tudo funciona offline. Não há API de nuvem, chave de API nem fallback
para serviços externos.

> **Estado:** versão 1.0 — IA local + chat, memória fixa, imagens da campanha,
> fundo do chat e uma campanha com regras (Cinzas de Velmora). Nada disso foi
> testado em aparelho; ver "O que ainda não foi verificado".

## Stack

| Item | Escolha | Observação |
|---|---|---|
| Flutter / Dart | 3.50.3 / 3.14.3 | Nesta versão o Material vem do pacote `material_ui` |
| Runtime de IA | LiteRT-LM via `flutter_edge_ai` 2.9.3 + `flutter_edge_ai_litertlm` 1.24.1 | `flutter_gemma` está **descontinuado** no pub.dev e foi substituído por `flutter_edge_ai` (mesmo mantenedor) |
| Modelos de texto | Gemma 4 E2B (leve, padrão), Gemma 4 E4B, Qwen3 8B INT4 (pesado) | Baixados dentro do app, nunca incluídos no APK; só um é o Mestre por vez, os três podem estar no disco |
| Modelo de imagem | SDXS-512 Q8_0 (GGUF, 683 MB), opcional, via `llamadart` 0.31.0 (stable-diffusion.cpp, CPU) | Pode ser desligado nas configurações sem apagar o arquivo |
| Banco | SQLite via Drift | Conversas, mensagens, estado de instalação, configurações |
| Download | `background_downloader` 9.8 | Segue em segundo plano com notificação de progresso, retoma após fechar o app, verificação SHA-256 do app. `DioFileDownloader` continua no código (primeiro plano, testado com servidor local) mas não é mais usado |

## Arquitetura

```
lib/
  domain/          entidades, contratos de repositório, LocalAIProvider, serviços (interfaces)
  application/     casos de uso: instalação de modelos, runtime, chat, prompts versionados
  infrastructure/  Drift, background_downloader, Dio (checagem de atualização), SHA-256 em isolate, canal nativo, GemmaLiteRtProvider, catálogo
  presentation/    páginas e widgets
  app/             composição (injeção de dependências) e tema
```

- `LocalAIProvider` (domain) é o único contrato que a aplicação e a interface
  conhecem. `GemmaLiteRtProvider` é o **único arquivo** que importa os pacotes
  de inferência.
- Novo modelo = nova entrada em `infrastructure/catalog/model_catalog.dart`
  (e, se for outro runtime, um novo provider registrado em `app/dependencies.dart`).
- Prompts ficam em `application/prompts/prompt_registry.dart`, com id + versão
  gravados em cada conversa.

### Fluxo de instalação

1. O usuário confirma o download (nada é baixado automaticamente).
2. Verificação de espaço livre (arquivo restante + 1 GiB de margem).
3. Download em segundo plano para `models/<id>/<arquivo>.part` no diretório
   privado do app (Application Support; no Android, `files/`, sem permissão de
   armazenamento). Enquanto baixa, a biblioteca usa um temporário e o arquivo
   só aparece em `.part` ao terminar; ao reabrir o app, o app reata o que
   ainda corre, verifica o que já terminou e mostra o progresso do que está
   pausado. O Android pede a permissão de notificações (Android 13+).
4. SHA-256 calculado em isolate e comparado ao do catálogo.
5. O hash verificado é gravado **antes** de o arquivo ganhar o nome final.
6. Registro no runtime (`installModel(...).fromFile(path)`).

Garantias cobertas por testes: arquivo `.part` ou sem verificação nunca conta
como instalado; hash divergente descarta o arquivo; pausa/queda preserva o
parcial; reabrir o app reconstrói o estado; chamadas repetidas não duplicam o
download; remover o modelo apaga os arquivos e **não** toca nas conversas. Os
arquivos de modelo ficam fora do backup (regras no manifesto Android;
`isExcludedFromBackup` no iOS).

### Chat

- Streaming, botão de interromper, sem envios concorrentes.
- Mensagens persistidas ao serem confirmadas; resposta interrompida é salva
  como "interrompida".
- O histórico enviado ao modelo é recortado por `ContextWindowPlanner`.
  A contagem de tokens é **estimada** (3 caracteres/token), pois o runtime não
  expõe tokenizador; se falhar, o provider recebe `ContextLimitException` e
  recorta mais.
- O modelo é carregado sob demanda e liberado conforme o modo de desempenho
  (ver o modo de desempenho), além do botão manual.
- Métricas por resposta (tempo até o primeiro fragmento, duração,
  fragmentos/s, backend) ficam salvas e aparecem ao pressionar e segurar a
  mensagem. "Fragmento" é o que o streaming entrega; **não é garantido** que
  seja exatamente um token.

### Parâmetros de inferência

Temperatura, top-K, top-P (ou "padrão do modelo"), limite de tokens por
resposta (padrão 768) e processador (GPU→CPU automático ou só CPU). No
LiteRT-LM `maxTokens` é a janela inteira; o limite da resposta é
`maxOutputTokens`.

### Desempenho e contexto (tela de modelos)

- **Modo Lento | Normal | Rápido**, com um "?" que explica o efeito. O modo
  define o contexto padrão (4096 / 8192 / 16384 tokens) e por quanto tempo o
  modelo fica na memória sem uso (2 min / 10 min / 30 min ocioso; 30 s / 3 min /
  10 min em segundo plano). Os efeitos em CPU, RAM, temperatura e bateria são
  **[Inferência]**, não foram medidos.
- **Janela de contexto personalizável**: padrão do modo, 2048 a 32768 ou
  qualquer valor a partir de 1024, limitado pelo teto do modelo selecionado
  (Gemma 4: 32768, segundo as páginas dos modelos; Qwen3 8B: 2048). Não testei
  janelas acima de 2048 em aparelho; contextos grandes usam mais RAM.
- Aviso de RAM abaixo da recomendada: **só avisa**, nunca bloqueia.

### Memória fixa da aventura

- O Mestre (a IA) julga o que é importante e, quando é, termina a resposta com
  `[[MEMÓRIA: ...]]` (protocolo no prompt v2). O app remove a marcação do
  texto, salva o ponto (tabela `memory_notes`, esquema do banco v2) e inclui
  **todos os pontos** no prompt de sistema de cada mensagem, até 30% da janela
  de contexto (os mais novos primeiro; se faltar espaço, avisa quantos
  ficaram de fora, mas continuam salvos).
- Quando o histórico não cabe, o app deixa de enviar as mensagens mais
  antigas ao modelo (cortando de uma vez até ~60% do orçamento, para o chat do
  runtime não ser refeito a cada mensagem). **Nenhuma mensagem é apagada do
  banco.**
- O botão de marcador no chat abre a memória: dá para adicionar, editar e
  apagar pontos.
- **[Não verificado]** Não sei com que confiabilidade cada modelo segue o
  protocolo `[[MEMÓRIA: ...]]` (o E2B e o Qwen3 podem falhar); por isso os
  pontos também podem ser escritos à mão. Os pontos antigos não são
  resumidos pela IA: quando não cabem, ficam de fora do prompt.

## Os três modelos de texto e o de imagem

| Modelo | Tamanho | vs. E4B | Licença | RAM recomendada* |
|---|---|---|---|---|
| Gemma 4 E2B (`gemma-4-e2b-it`, **padrão/recomendado**) | 2,59 GB | −29% | Apache 2.0 | 6 GB |
| Gemma 4 E4B (`gemma-4-e4b-it`) | 3,66 GB | — | Apache 2.0 | 8 GB |
| Qwen3 8B INT4 (`qwen3-8b-int4`) | 4,89 GB | +34% | Apache 2.0 | 12 GB |
| SDXS-512 Q8_0 (imagem) | 0,68 GB | −81% | OpenRAIL++ | 6 GB |

\* **[Inferência]** do projeto, não medida em aparelho. As velocidades
relativas exibidas no app (≈1,4× e ≈0,75×) são só a razão entre os tamanhos de
arquivo.

- E2B: revisão, tamanho e SHA-256 iguais aos do catálogo do pacote
  `flutter_edge_ai_litertlm` (teste compara).
- Qwen3 8B: dados lidos da API do Hugging Face (repositório
  `litert-community/Qwen3-8B`, `gated: false`, `apache-2.0`, revisão
  `0c83ba17…`). **Risco conhecido:** a página do modelo avisa que, desde o
  LiteRT-LM 0.18, o modelo de conversa dos arquivos dessa origem lê só texto
  e renderiza a mensagem do usuário vazia (resposta fora do assunto), e o
  pacote `flutter_edge_ai_litertlm` bloqueia o Qwen3 0.6B da mesma origem por
  isso. **Não sei se o 8B é afetado com o runtime do app**; está marcado como
  experimental. Alternativas fora da faixa pedida: Gemma 3n E4B (4,92 GB)
  exige login e aceite de termos no Hugging Face; Gemma 4 12B é 70–88% maior.
- SDXS-512: dados da API do Hugging Face (`concedo/sdxs-512-tinySDdistilled-GGUF`).
  A geração usa `llamadart` (receita documentada: 512×512, 1 passo, guidance 1)
  e só o arquivo `infrastructure/ai/llamadart_image_generator.dart` importa o
  pacote. Os runtimes nativos de LLM do `llamadart` ficam fora do APK
  (`hooks.user_defines` no `pubspec.yaml` deixa só o `stable_diffusion`).
  **[Não verificado]** que o APK compile com esse hook no CI, que o aparelho
  tenha a CPU exigida (Armv8.2 com dot-product e fp16) e a qualidade/RAM da
  geração.

## O modelo: o que foi verificado

Verificado na API do Hugging Face em 2026-12-17:

- Repositório público (`gated: false`), licença `apache-2.0`.
- O app fixa a revisão `2eee7ac325f20eb8c9ac1d0e972f7c84663062da`, onde
  `gemma-4-E4B-it.litertlm` tem **3.659.530.240 bytes** e SHA-256
  `0b2a8980…bd52e0`, os mesmos valores do catálogo do
  `flutter_edge_ai_litertlm` 1.24.1 (há teste que compara os dois).
- **Atenção:** em 2026-12-14 o ramo `main` recebeu um novo
  `gemma-4-E4B-it.litertlm` (3.486.040.064 bytes, SHA-256 `5fe10535…bd1d`).
  O app continua instalando a revisão fixada e verificada; a tela do modelo
  acusa "atualização disponível". Migrar exige atualizar o catálogo e testar o
  novo arquivo.
- O download redireciona (302) para uma CDN (`us.aws.cdn.hf.co`). Não foi
  possível testar se a CDN aceita `Range`, porque esse host não está liberado
  neste ambiente. Se não aceitar, o download recomeça do zero em vez de
  corromper o arquivo (comportamento coberto por teste).

Foi escolhida a variante `generic` (CPU+GPU, com imagem/áudio). A variante
`-gpu` exige a biblioteca proprietária "GPU artisan" e não tem CPU como
alternativa.

## Build

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # código do Drift
flutter test
flutter run            # Android arm64, minSdk 30
```

- Android: `minSdk 30` (exigido pelo LiteRT-LM), somente `arm64-v8a`,
  permissão `INTERNET` declarada para builds de release.
- iOS: alvo mínimo 15.0 e `Runner.entitlements` com os limites de memória
  ampliados, como pede a documentação do `flutter_edge_ai`. **Não compilado**
  (este ambiente é Linux). Os entitlements de memória exigem uma conta de
  desenvolvedor que os permita.

## O que ainda não foi verificado

- **Nenhuma build Android ou iOS foi feita** (o ambiente não tem Android SDK
  nem Xcode). O código Dart passa no `flutter analyze` e nos testes; o código
  Kotlin/Swift do canal `airpg/device` não foi compilado.
- O download em segundo plano (notificação, retomada após o sistema matar o
  app, pausa — que depende de o servidor aceitar `Range`/ETag) só foi
  compilado no CI; não foi testado em aparelho.
- O carregamento real dos três modelos de texto, o desempenho e o consumo de memória no
  POCO F8 Pro ainda não foram medidos.
- O comportamento narrativo do prompt v1 com o Gemma ainda não foi testado.

## Roteiro de testes no aparelho (POCO F8 Pro, 12 GB de RAM física)

1. Instalar: tempo de download, pausar/retomar, matar o app no meio e reabrir.
2. Verificação SHA-256: tempo.
3. Carregar o modelo (GPU automático e só CPU): tempo de carregamento e
   backend efetivo (exibido na tela do modelo).
4. Responder: tempo até o primeiro fragmento e fragmentos/s (pressione e
   segure a resposta).
5. RAM (`adb shell dumpsys meminfo dev.jblittz.airpg`) e temperatura em
   sessões de 30+ minutos.
6. Alternar de app durante e depois de uma geração; voltar após mais de 3 min.
7. Contexto 2048 vs 4096 vs 8192: estabilidade e velocidade.
8. Modo avião: carregar, conversar, reabrir conversas.

## Imagens, fundo e rascunho

- **Imagens** (`application/images`, `llamadart_image_generator.dart`): o Mestre
  escreve `[[IMAGEM: tipo | descrição em inglês | estilo]]` **antes** da
  narração; o app interrompe a geração, pergunta ao jogador (o diálogo mostra
  só o tipo: figura importante, lugar ou objeto), gera a imagem, mostra na
  conversa e refaz a resposta sabendo que a imagem já foi mostrada. Se recusar,
  a narração segue normal. A permissão vale só para aquele pedido. O estilo
  escolhido na primeira imagem fica gravado na campanha. Se o Mestre pedir
  depois de narrar, a imagem é oferecida ao fim.
- Arquivos em `files/images/<campanha>/<id>.png` (armazenamento privado); a
  imagem **nunca** entra no contexto do modelo. Galeria (grade, mais recente
  primeiro) dentro do anel de contexto; tocar amplia e permite excluir.
- Modelo de imagem pode ser desligado em Modelos → SDXS-512 → "Gerar imagens".
- **Fundo do chat**: `[[FUNDO: #corEscura | #destaque | motivos]]`, sem
  permissão, só mudanças marcantes. O fundo é uma cor escura + ícones vetoriais
  do Material espalhados (28 motivos). **Não** há SVG livre escrito pela IA.
  "Travar cor" impede só mudanças feitas pelo Mestre; "Mudar cor" (jogador)
  funciona sempre e não passa pelo chat.
- **Rascunho**: o texto digitado é salvo a cada 1 s (se mudou), ao sair da tela
  e ao ir para segundo plano, separado por campanha.
- **Anel de contexto** (canto do chat): enche com o uso estimado da janela;
  amarelo a partir de 50%, vermelho a partir de 85%. Toque abre contexto,
  memória fixa e galeria. A estimativa usa 3 caracteres/token.

## Campanha com regras (Cinzas de Velmora)

`lib/engine/` (Dart puro, testado) porta as regras e os números do documento de
contexto fornecido: 24 perícias, treino por uso, XP (`round(100·(n−1)^1.6)`),
PV/PM, CA, RD, vulnerabilidade/imunidade, caído (sem morte automática),
descansos, 7 espaços de equipamento, combate com iniciativa e limites de
inimigos. O documento foi usado só como referência de regras e números; o
prompt do Mestre é do app.

- O Mestre **nunca escreve números**: pede operações (`[[TESTE: …]]`,
  `[[ATAQUE: …]]`, `[[INIMIGO: …]]`, `[[DANO: …]]`, `[[XP: …]]`…); o motor do
  app rola os dados, grava a ficha e o combate e devolve um cartão de
  resultado, que o Mestre narra (até 3 gerações por mensagem do jogador).
- **Definições do app, não do documento:** valores iniciais de perícia,
  equipamento inicial e desbloqueios por nível das quatro classes (o documento
  só fixa PV/PM, ganhos por nível, habilidade-base e as regras de validação).
- **Simplificação:** a iniciativa é exibida, mas os inimigos agem depois do
  jogador em cada rodada.
- **Rolagens na tela:** testes, ataques e habilidades pedidos pelo Mestre viram
  um cartão com o botão "Rolar". O número do d20 troca depressa e desacelera
  (efeito de cassino), mas isso é só visual: a rolagem real é feita pelo motor
  de regras ao tocar. As demais operações (inimigo, item, XP, dano do cenário…)
  se aplicam sozinhas. Operações recusadas por regra (`Não aplicado…`) não viram
  cartão nem nova narração: o Mestre só recebe um aviso silencioso. Cartões
  ignorados somem quando o jogador escreve outra mensagem.
- **Modo direto** (por mesa, em "Parâmetros de inferência"): o Mestre escreve
  menos por parágrafo e devolve a vez ao jogador com mais frequência.
- **Ficha:** perícias com bônus colorido (verde/vermelho), nível (0 = valor
  inicial; +1 a cada melhora por treino) e usos até o próximo nível. Botão de
  ficha ao lado do anel de contexto.

## Mundos e criação da campanha

Três opções em "Nova aventura": **Cinzas de Velmora**, **Ecos de Neon** (Nova
Kyoto, 2189; cyberpunk adulto) e **Aventura livre** (o jogador escreve o mundo e
a classe). O sistema de regras é sempre o do app; o mundo só dá contexto, tema e
tom. Ao continuar, o app abre uma tela de carregamento em três etapas (mundo,
classe, jogador) que roda fora da tela:

1. **Mundo:** só na aventura livre a IA resume o texto do jogador num documento
   de consulta (≤1500 caracteres). Os mundos prontos usam os dados do app.
2. **Classe:** Velmora usa as quatro classes prontas. Ecos de Neon e a aventura
   livre pedem uma classe em texto; a IA propõe a ficha e o app **corrige tudo
   que sair das regras** (`engine/custom_class.dart`: PV/PM, perícias, arma,
   armadura); se a IA falhar, vale uma classe segura.
3. **Jogador:** a IA lê aparência e história e escreve 3 a 5 ajustes secretos
   ao plano da campanha. O plano (marcos por classe + ajustes) vai ao prompt do
   Mestre como "PLANO SECRETO" e não aparece ao jogador.

Se a criação falhar ou o app for fechado no meio, a campanha aparece na lista
como "falhou" e a tela permite tentar de novo. **Não há notificação do
sistema:** ao terminar, a tela de carregamento abre o chat se ainda estiver
aberta; senão a campanha fica pronta na lista de aventuras recentes.

## Assinatura do APK

O release usa o keystore indicado por `android/key.properties` (local) ou pelos
secrets do GitHub `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`,
`ANDROID_KEY_ALIAS` e `ANDROID_KEY_PASSWORD`. Sem eles, o APK sai com a chave de
debug (que muda a cada build e impede atualizar um app já instalado). Nunca
versionar `*.jks`/`*.keystore`/`key.properties`.

## Release 1.0

Um push de tag `v*` gera o APK e o publica numa release do GitHub.

## Licença e contribuições

Copyright © 2026 João Vitor Sant'ana.

O código do Oráculo é software livre sob a **GNU GPL v3.0** (arquivo
`LICENSE`): quem distribuir uma versão modificada deve manter a mesma licença
e abrir o código-fonte. A tela de modelos e configurações do app termina com
este aviso e um link para esta página.

**O projeto é aberto para que tragam sistemas próprios.** O motor de regras é do
app (`lib/engine/`), e os mundos só dão contexto, tema e tom, então dá para:

- **Criar um mundo:** acrescentar uma `WorldDefinition` em `lib/engine/world.dart`
  e listá-la em `builtInWorlds` (premissa, regras do mundo, locais, facções,
  inimigos, marcos, tipos de dano, classes ou sugestões de classe e, se houver
  classes, os marcos da história por classe). Siga o modelo de Cinzas de
  Velmora e de Ecos de Neon e mantenha o texto resumido, como lista de consulta.
- **Propor outro sistema de regras:** o motor é Dart puro e testado (dados,
  perícias, personagem, combate). Mudanças de regra devem vir com testes em
  `test/`, e o Mestre continua sem escrever números: ele pede operações e
  `application/rpg/tool_executor.dart` as executa.

Antes de enviar uma contribuição, rode `flutter analyze` e `flutter test`. Quem
contribui com código ou com um mundo concorda em licenciá-lo sob a mesma
GPL-3.0.

### Origem dos textos dos mundos

Os textos de ambientação de Cinzas de Velmora e Ecos de Neon foram **gerados por
IA**. Não há garantia de que sejam protegidos por direito autoral, e a
GPL-3.0 é oferecida sobre eles apenas na medida em que haja direitos.

### Licenças de terceiros (verificação)

- **Pacotes Dart** (`pubspec.lock`: 140 pacotes do pub.dev, classificados pelo
  texto do `LICENSE` de cada um, com checagem automática por palavras-chave; os
  5 do SDK do Flutter ficaram fora): BSD, MIT e Apache 2.0, exceto `dbus` e `nm`, que são
  MPL 2.0 (dependências do Linux, que não entram no APK; a MPL 2.0 é
  compatível com a GPL-3.0).
- **Modelos** (baixados pelo app, não distribuídos aqui; licença conforme a
  página de cada modelo no Hugging Face): Gemma 4 E2B/E4B e Qwen3-8B em
  Apache 2.0; SDXS-512 em OpenRAIL++ (permite uso comercial, com restrições de
  uso).
- **Bibliotecas nativas embutidas no APK** (LiteRT-LM, llama.cpp,
  stable-diffusion.cpp, empacotadas pelos pacotes `litertlm_dart` e
  `llamadart`): **não verificadas**; os projetos de origem não foram
  consultados. Os pacotes Dart que as empacotam são MIT.
