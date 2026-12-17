# Oráculo — RPG solo com IA local

Aplicativo Flutter de RPG de mesa solo por texto em que um modelo de IA
executado **no próprio aparelho** faz o papel de Mestre. Depois de instalado o
modelo, tudo funciona offline. Não há API de nuvem, chave de API nem fallback
para serviços externos.

> **Estado:** Etapa 1 (fundação + IA local + chat). A Etapa 2 (motor de regras,
> campanhas, ferramentas mecânicas) ainda não foi iniciada.

## Stack

| Item | Escolha | Observação |
|---|---|---|
| Flutter / Dart | 3.50.3 / 3.14.3 | Nesta versão o Material vem do pacote `material_ui` |
| Runtime de IA | LiteRT-LM via `flutter_edge_ai` 2.9.3 + `flutter_edge_ai_litertlm` 1.24.1 | `flutter_gemma` está **descontinuado** no pub.dev e foi substituído por `flutter_edge_ai` (mesmo mantenedor) |
| Modelo | Gemma 4 E4B Instruct, `gemma-4-E4B-it.litertlm` | Baixado dentro do app, nunca incluído no APK |
| Banco | SQLite via Drift | Conversas, mensagens, estado de instalação, configurações |
| Download | Dio | Retomada com `Range`, redirecionamento manual, verificação SHA-256 |

## Arquitetura

```
lib/
  domain/          entidades, contratos de repositório, LocalAIProvider, serviços (interfaces)
  application/     casos de uso: instalação de modelos, runtime, chat, prompts versionados
  infrastructure/  Drift, Dio, SHA-256 em isolate, canal nativo, GemmaLiteRtProvider, catálogo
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
3. Download para `models/<id>/<arquivo>.part` no diretório privado do app
   (Application Support; no Android, `files/`, sem permissão de armazenamento).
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
- O modelo é carregado sob demanda e liberado após 10 min ocioso ou 3 min em
  segundo plano, além do botão manual.
- Métricas por resposta (tempo até o primeiro fragmento, duração,
  fragmentos/s, backend) ficam salvas e aparecem ao pressionar e segurar a
  mensagem. "Fragmento" é o que o streaming entrega; **não é garantido** que
  seja exatamente um token.

### Parâmetros de inferência

Temperatura, top-K, top-P (ou "padrão do modelo"), limite de tokens por
resposta (padrão 768), janela de contexto (padrão 4096; opções 2048/4096/8192)
e processador (GPU→CPU automático ou só CPU). No LiteRT-LM `maxTokens` é a
janela inteira; o limite da resposta é `maxOutputTokens`.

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
  nem Xcode). O código Dart passa no `flutter analyze` e em 36 testes; o código
  Kotlin/Swift do canal `airpg/device` não foi compilado.
- O carregamento real do Gemma 4 E4B, o desempenho e o consumo de memória no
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
