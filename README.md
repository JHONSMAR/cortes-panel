# Cortes

Painel web local para **encontrar, ajustar e exportar automaticamente os melhores momentos de lives** (YouTube ou arquivo local) em clipes verticais e horizontais — com detecção por picos de áudio, transcrição por IA e renderização via FFmpeg.

![Painel do Cortes](docs/painel.png)

<p align="center">
  <a href="https://github.com/vicemshorts/cortes-panel/releases/latest"><img alt="Release" src="https://img.shields.io/github/v/release/vicemshorts/cortes-panel?label=release"></a>
  <img alt="Python" src="https://img.shields.io/badge/Python-3.10%2B-blue">
  <img alt="Flask" src="https://img.shields.io/badge/Flask-3.x-000000">
  <img alt="Licenca" src="https://img.shields.io/badge/licen%C3%A7a-MIT-green">
</p>

> Roda localmente em `http://127.0.0.1:8765`. O YouTube pode bloquear downloads por anti-bot/IP; o app tem fallbacks e um fluxo garantido com arquivo local.

---

## Teste rápido (Windows)

1. Baixe o ZIP da última release: **[Releases do Cortes](https://github.com/vicemshorts/cortes-panel/releases/latest)**.
2. Extraia em qualquer pasta.
3. Execute **`INSTALAR.bat`** (duplo clique).

O script cria o ambiente virtual `.venv`, instala as dependências e abre o painel no navegador. Na primeira execução pode demorar (instalação de pacotes e download dos modelos do `faster-whisper`).

**Pré-requisitos:**

| Item | Necessário? | Observação |
|---|---|---|
| Python 3.10+ | Sim | Marque **Add Python to PATH** no instalador |
| FFmpeg + FFprobe | Sim, para cortar/renderizar | Precisa estar no `PATH` |
| GPU NVIDIA + CUDA/cuDNN | Opcional | Acelera bastante a transcrição |

Sem o FFmpeg o painel abre, mas download, corte, prévia e legendas não funcionam.

## Destaques

- **Análise automática de highlights**: detecta picos de energia no áudio (gritos, risadas, momentos quentes) e sugere trechos candidatos.
- **Transcrição com IA**: usa [faster-whisper](https://github.com/SYSTRAN/faster-whisper) para gerar transcrição/legendas (com cache por vídeo), com escolha de idioma (PT-BR, EN, FR, ES, Auto).
- **Editor de cortes no navegador**: ajuste início/fim, duração alvo, nudges finos, prévia por trecho e salvamento individual ou em lote.
- **Exportação multi-formato**: `9:16`, `16:9`, `4:5`, `1:1` em um único fluxo.
- **Modos de enquadramento**: fundo desfocado, corte central, barras pretas e **layout "cam em cima"** para shorts (posicionamento arrastável, detecção automática e marca d'água).
- **Legendas queimadas**: geração de ASS e renderização direto no vídeo.
- **Gerenciamento de arquivos**: uso em disco, reaproveitamento de VODs já baixados, limpeza de sobras e exclusão segura de artefatos.
- **Painel local**: roda em `http://127.0.0.1:8765`, sem depender de serviços externos além do download opcional via YouTube.

## Capturas

![Painel completo: fonte, trechos e exportação](docs/painel-full.png)

![Opções de exportação](docs/secao-exportar.png)

## Como funciona (pipeline)

1. **Fonte**: informe um link do YouTube ou um caminho de arquivo local.
2. **Download (opcional)**: baixa o VOD com `yt-dlp` (qualidade/codec selecionáveis).
3. **Áudio**: extrai WAV 16 kHz mono via FFmpeg.
4. **Transcrição**: gera segmentos/palavras com `faster-whisper` (cache em `.wav.json`).
5. **Detecção de picos**: calcula energia RMS por janela, normaliza pela mediana local e seleciona candidatos.
6. **Montagem dos cortes**: ajusta as janelas de corte com base na transcrição e na duração alvo.
7. **Edição**: você revisa/ajusta no painel (prévia, duração, nudge, seleção).
8. **Exportação**: renderiza os clipes finais com FFmpeg (enquadramento, legenda, marca d'água, CRF/preset).

## Requisitos

### Sistema

- **Windows** (testado; usa `explorer.exe` e caminhos padrão do projeto)
- **Python 3.10+** (recomendado 3.11/3.12)
- **FFmpeg + FFprobe** no `PATH` (ou configurados em `cortar.py`)
- **GPU NVIDIA + CUDA/cuDNN** (opcional, recomendado para transcrição mais rápida)

### Python (principais dependências)

- `flask`
- `yt-dlp`
- `faster-whisper`
- `numpy`

> O `faster-whisper` baixa os modelos na primeira execução. Para GPU, instale os pacotes CUDA/cuDNN compatíveis com o seu ambiente.

## Instalação manual

```bash
# 1) Clone o repositório
git clone https://github.com/vicemshorts/cortes-panel.git
cd cortes-panel

# 2) (Recomendado) crie um ambiente virtual
python -m venv .venv
# Windows (PowerShell)
.venv\Scripts\Activate.ps1

# 3) Instale as dependências
pip install -r requirements.txt
```

> Espelho do projeto: `https://github.com/JHONSMAR/cortes-panel`.

### FFmpeg

Garanta que `ffmpeg` e `ffprobe` estejam acessíveis no `PATH`. O projeto também aceita caminho fixo configurado em `cortar.py`.

## Uso

### Painel web (recomendado)

```bash
python app.py
```

- Abre automaticamente em `http://127.0.0.1:8765`.
- Para iniciar sem abrir o navegador:

```bash
python app.py --no-browser
```

No Windows você também pode usar o launcher `Abrir Cortes.vbs`, que sobe o servidor em segundo plano (sem janela de console) e abre o painel. Se o painel já estiver rodando, ele apenas abre a página.

### CLI (pipeline direto)

O `cortar.py` também roda sozinho, sem o painel:

```bash
# A partir de uma URL do YouTube
python cortar.py "https://www.youtube.com/watch?v=..." --clips 10 --formato both --modo blur

# A partir de um arquivo local
python cortar.py "E:\CORTES\vods\minha-live.mp4" --clips 5 --sem-legenda
```

> Rode `python cortar.py --help` para ver todas as opções (modelo, idioma, qualidade, codec, duração, CRF, preset etc.).

## Estrutura do projeto

```text
.
├─ app.py                  # Backend Flask + UI web (HTML/CSS/JS embutido)
├─ cortar.py               # Download, áudio, transcrição, detecção, legendas, render, WARP/bgutil
├─ INSTALAR.bat            # Instalador/launcher Windows (venv + dependências + painel)
├─ Abrir Cortes.vbs        # Launcher Windows (segundo plano + abre navegador)
├─ docs/painel.png         # Screenshot usado no README
├─ README.md
├─ requirements.txt
├─ LICENSE
├─ .gitignore
└─ (runtime/local, ignorados)
   ├─ vods/ audio/ clips/ preview/ thumbs/ temp/
   ├─ tools/               # ferramentas locais opcionais (ex.: bgutil provider)
   └─ *.log / estado.json / historico.json / cam.json / presets.json
```

## Configuração e dados locais

- **Config de câmera/layout**: `cam.json` (posição/tamanho da cam, marca d'água, texto) — gerado/atualizado pelo painel.
- **Estado do último projeto**: `estado.json`
- **Histórico de downloads**: `historico.json`
- **Presets de análise/exportação**: `presets.json`
- **Cache de transcrição**: `audio/<arquivo>.wav.json`
- **Cache de prévias/thumbs**: pastas `preview/` e `thumbs/`

> Esses arquivos/pastas são específicos do seu ambiente e ficam fora do versionamento para manter o repositório limpo.

## API local (resumo)

- `GET /api/status` — progresso/estado
- `POST /api/analisar` — inicia análise
- `GET /api/candidatos` — candidatos do projeto
- `POST /api/ajustar` / `POST /api/exportar` — edição/exportação
- `POST /api/baixar` — download/rebaixar VOD (inclui modo só-áudio)
- `GET /api/audio-tracks` — faixas de áudio do vídeo atual
- `GET/POST /api/presets`, `DELETE /api/presets/<nome>` — presets locais
- `GET/POST /api/fila`, `POST /api/fila/limpar` — fila sequencial
- `GET /api/network-status` — status WARP + bgutil
- `POST /api/warp/connect` / `POST /api/warp/disconnect` — controle opcional do Cloudflare WARP
- `POST /api/sair` — encerra o painel
- `GET /api/arquivos` + endpoints de limpeza — gerenciamento de disco
- `GET/POST /api/cam`, `POST /api/detectar-cam` — layout de cam

> API local, usada pelo próprio painel.

## YouTube / anti-bot / IP

- **"Sign in to confirm you're not a bot"**: normalmente é verificação de PO Token/reputação de IP/sessão do YouTube, não bug do app. O Cortes usa yt-dlp com Node/EJS e fallback de client.
- **Cloudflare WARP (opcional)**: se `warp-cli` estiver instalado, o painel mostra um botão **WARP ON/OFF** e expõe `/api/network-status`, `/api/warp/connect`, `/api/warp/disconnect`. Conectar troca o IP de saída e pode destravar downloads; **não é garantido**.
- **bgutil PO Token (opcional, avançado)**: o Cortes detecta `bgutil-ytdlp-pot-provider` no mesmo Python e um provider HTTP em `BGUTIL_POT_PROVIDER_URL` (padrão `http://127.0.0.1:4416`). Ajuda, mas **não garante** bypass se o IP estiver flagged. `BGUTIL_POT_DISABLE=1` desabilita.
- **Fallback garantido**: baixe o vídeo por outro método e cole o **caminho do arquivo local** no campo de fonte. Análise, detecção, legendas e exportação funcionam normalmente.
- **Sem cookies no app**: o fluxo/UI de cookies foi removido por decisão do projeto.

## Notas de execução

- **Sem janelas de CMD**: FFmpeg/FFprobe/WARP são chamados sem abrir console no Windows.
- **Idioma da transcrição**: PT-BR, EN, FR, ES, Auto.
- **Áudio**: download só-áudio (MP3/M4A/Opus/WAV + qualidade), escolha de faixa no export e modo de áudio do clipe (original, normalizar, ganho em dB, sem áudio).
- **Presets**: salve/carregue presets de análise/exportação no painel (`presets.json` local).
- **Fila**: enfileire análises/exportações para rodar em sequência (`/api/fila`).
- **Retomar projeto**: o último projeto com candidatos é salvo em `estado.json` e pode ser reaberto sem reanalisar.
- **Legendas separadas**: ao exportar, o Cortes também gera `.srt` e `.ass` por trecho (além do MP4 com legenda queimada, se habilitada).

## O que não vai para o repositório

Mídia e estado local são ignorados pelo `.gitignore` (e não cabem no GitHub):

- `vods/`, `audio/`, `clips/`, `preview/`, `thumbs/`, `temp/`, `tools/`
- `*.mp4`, `*.mkv`, `*.wav`, `*.mp3`, `*.ass`, `*.srt`
- `presets.json`, `cam.json`, `estado.json`, `historico.json`, `*.log`

O ZIP da release contém apenas o código e os scripts — os vídeos ficam na sua máquina.

## Troubleshooting

- **yt-dlp desatualizado**: `python -m pip install -U yt-dlp`.
- **FFmpeg não encontrado**: verifique `ffmpeg`/`ffprobe` no `PATH` ou ajuste `_FFMPEG_DIR` em `cortar.py`.
- **Transcrição lenta na CPU**: use um modelo menor (`tiny`/`base`) ou configure CUDA/cuDNN.
- **Sem candidatos encontrados**: ajuste a sensibilidade ou os parâmetros de detecção/corte.
- **Arquivos grandes**: use a aba/modal **Arquivos** para limpar VODs/clipes/previews.

## Roadmap (ideias)

- [ ] Separar frontend (`templates`/`static`) para facilitar manutenção
- [ ] Configuração centralizada (`.env` / arquivo de config)
- [ ] Testes automatizados para partes do pipeline
- [ ] Suporte multiplataforma mais completo (Linux/macOS)
- [ ] Empacotamento/distribuição simplificada

## Licença

MIT. Veja `LICENSE`.

## Aviso

Use este projeto apenas com conteúdo que você tem direito de baixar, processar e publicar, respeitando os Termos de Serviço das plataformas e os direitos autorais aplicáveis.
