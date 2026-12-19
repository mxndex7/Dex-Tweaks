# Dex Tweaks

Painel administrativo em Batch para Windows 10 e Windows 11: diagnóstico, manutenção, privacidade, hardware e ajustes de desempenho em um único arquivo, `Dex-Tweaks.bat`.

[![Plataforma](https://img.shields.io/badge/Windows-10%20%7C%2011-0078d4)](https://www.microsoft.com/windows)
[![Interface](https://img.shields.io/badge/interface-Batch-4d4d4d)](Dex-Tweaks.bat)
[![Privilégios](https://img.shields.io/badge/requer-administrador-c62828)](#requisitos)

> Altera configurações sensíveis do Windows. Leia a prévia exibida pelo painel, crie um backup e aplique somente o que você entende.

## Requisitos

| Item | Requisito |
|---|---|
| Sistema | Windows 10 64 bits (qualquer build) ou Windows 11 64 bits (qualquer build) |
| Conta | Administrador |
| Shell | Prompt de Comando e PowerShell |

Windows 10 roda em modo de compatibilidade com o mesmo painel; recursos como Hyper-V, HAGS, BitLocker e System Guard seguem sujeitos à disponibilidade real do hardware/edição. Windows 10 fora do suporte regular precisa de ESU ou LTSC ativo.

## Uso

1. Baixe `Dex-Tweaks.bat` na página de [Releases](https://github.com/mxndex7/Dex-Tweaks/releases).
2. Clique com o botão direito e escolha **Executar como administrador**.
3. Aceite o termo inicial e crie o backup oferecido.
4. Comece por um perfil `Safe` ou `Balanced` na Central de Perfis.

Não requer instalação. Logs, relatórios, preferências e snapshots ficam em `%ProgramData%\DexTweaks`, criados apenas durante o uso.

## O que tem dentro

Dashboard, Perfis gerenciados (`Safe`, `Balanced`, `Competitive`, `Streaming`, `Laptop`, `Privacy`), otimizações de CPU/GPU/rede/memória/serviços, ferramentas de hardware e drivers, privacidade e navegadores, Dex Toolbox, backup/restauração, saúde do sistema, benchmark antes/depois, busca global, histórico e central de reinicialização.

Centrais que detectam o hardware e alteram um item por vez, com desfazer exato:

- **Serviços e inicialização:** Live Service Auditor e Startup Manager.
- **Rede:** Adapter Tuning, DNS por adaptador e bloqueio de domínios no hosts.
- **Vídeo, áudio e drivers:** Display and MPO Lab, Shader Cache Manager, Audio Center e Driver Center.
- **Latência:** DPC and Latency Center (somente leitura) e Interrupt and Scheduling Lab.
- **Jogos:** detecção de Valorant, CS2, Fortnite, Warzone, Minecraft e Roblox, sem tocar em anticheat.
- **Reparo:** Windows Repair Center.

Alterações gerenciadas seguem prévia → validação → snapshot → aplicação → verificação → registro. Se o backup falhar, nada é gravado. Cada alteração fica em **Backup / Restore > Undo a change**. Operações de maior risco (BCD, desativar o Defender) exigem Modo Especialista e confirmação extra; ajustes experimentais recebem o selo `EXP`.

Lista completa de telas e o que cada uma faz: [DOCUMENTACAO.md](DOCUMENTACAO.md).

## Testes internos

```bat
Dex-Tweaks.bat --self-test
Dex-Tweaks.bat --smoke-test
powershell -NoProfile -ExecutionPolicy Bypass -File tests\Test-Screens.ps1
```

`--self-test` valida a estrutura do script (labels, `goto`/`call`, codificação ASCII e quebras de linha CRLF) e roda os testes do motor em estado simulado; `--smoke-test` roda o fluxo gerenciado em dados temporários, sem aplicar tweaks reais; `Test-Screens.ps1` navega pelas telas em uma máquina simulada. Detalhes em [DOCUMENTACAO.md](DOCUMENTACAO.md#testes-internos).

## Avisos

- Resultados variam conforme hardware, drivers, edição e versão do Windows.
- Ajustes agressivos podem afetar compatibilidade, consumo ou segurança.
- O benchmark mostra indicadores indiretos do sistema. Ele não mede FPS, frametime nem latência.
- Para desfazer alterações gerenciadas, use **Backup / Restore** e reinicie; arquivos ou apps removidos só voltam pelo Ponto de Restauração do Windows.
- Revise scripts baixados da internet antes de executá-los como administrador.

## Estrutura do repositório

- `Dex-Tweaks.bat`: o painel, em arquivo único.
- `README.md`: visão geral do projeto.
- `DOCUMENTACAO.md`: referência funcional das telas.
- `tests/Test-Screens.ps1`: teste de navegação das telas.
- `.gitattributes` e `.editorconfig`: fixam CRLF no `.bat` e LF nos `.md`.

## Créditos

[Batlez Tweaks](https://github.com/Batlez/Batlez-Tweaks) (MIT, Copyright (c) 2025 Batlez) serviu de referência de ideias para as centrais novas; nenhum código foi copiado para elas. Detalhes em [DOCUMENTACAO.md](DOCUMENTACAO.md#creditos-e-licencas).

## Projeto

Autor: Guilherme Mendes — [github.com/mxndex7/Dex-Tweaks](https://github.com/mxndex7/Dex-Tweaks)

Problemas e sugestões: abra uma issue em [github.com/mxndex7/Dex-Tweaks/issues](https://github.com/mxndex7/Dex-Tweaks/issues)
