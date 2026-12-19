# Dex Tweaks - Documentacao funcional

Referencia rapida das telas do `Dex-Tweaks.bat`: o que cada uma faz e o nivel de risco. Nao participa da execucao do painel.

## Sumario

1. [Requisitos e inicializacao](#requisitos-e-inicializacao)
2. [Niveis de risco](#niveis-de-risco)
3. [Painel principal](#painel-principal)
4. [Perfis](#perfis)
5. [Otimizacoes](#otimizacoes)
6. [Hardware](#hardware)
7. [Windows](#windows)
8. [Privacidade](#privacidade)
9. [Ferramentas avancadas](#ferramentas-avancadas)
10. [Central de alteracoes](#central-de-alteracoes)
11. [Backup e restauracao](#backup-e-restauracao)
12. [Saude do sistema](#saude-do-sistema)
13. [Benchmark](#benchmark)
14. [Pesquisa, historico e reinicializacao](#pesquisa-historico-e-reinicializacao)
15. [Dados gerados](#dados-gerados)
16. [Fluxo recomendado](#fluxo-recomendado)
17. [Testes internos](#testes-internos)
18. [Creditos e licencas](#creditos-e-licencas)

## Requisitos e inicializacao

| Item | Comportamento |
|---|---|
| Windows 10 | Qualquer build (10240+), roda em modo de compatibilidade com o mesmo catalogo do Windows 11 |
| Windows 11 | Build 22000+, modo nativo |
| Administrador | Verificado via `net session` no inicio |
| Termo inicial | `I agree` na primeira execucao; termo e cor ficam salvos |
| Backup inicial | Registro e Ponto de Restauracao oferecidos antes da primeira alteracao |

Recursos dependentes de edicao/hardware (HAGS, Hyper-V, Sandbox, BitLocker, System Guard) seguem sujeitos a disponibilidade real da maquina, independente da build. O painel nao forca migracao de Windows 10 para 11 nem fixa o Windows 11 em uma release especifica.

## Niveis de risco

| Nivel | Significado |
|---|---|
| Baixo | Reversivel, impacto limitado |
| Moderado | Pode mudar comportamento, consumo ou compatibilidade |
| Alto | Pode remover recursos/apps/servicos usados por outros componentes |
| Critico | Pode reduzir seguranca ou afetar a inicializacao do Windows |
| Experimental (`EXP`) | Aparece junto do nivel, nunca no lugar dele: o efeito depende de hardware, driver ou build, ou ha pouca evidencia |

Toda alteracao feita pelas centrais novas mostra antes de gravar: estado atual, valor pretendido, beneficio, efeitos colaterais, compatibilidade detectada, necessidade de reinicio e limites para desfazer. Itens `HIGH`, `CRIT` ou `EXP` pedem uma confirmacao a mais. Nenhum deles faz parte dos perfis.

### Resultados

| Resultado | Significado |
|---|---|
| Applied and verified | O valor foi gravado e lido de volta |
| Applied, waiting for restart | Gravado; so vale depois de reiniciar |
| Already configured | Nada a fazer |
| Not compatible | O hardware, driver ou build nao oferece, ou o item e protegido |
| Skipped | Cancelado pelo usuario |
| Failed, nothing was changed | Nenhum valor mudou |
| Partially applied | Parte falhou; a lista mostra qual |
| Blocked, backup failed | O estado anterior nao pode ser salvo, entao nada foi gravado |
| Restored / Partially restored / Restore failed | Resultado de desfazer |

Funcoes de Perfis e Central de Alteracoes seguem sempre: fila -> previa -> checagem de compatibilidade -> snapshot -> aplicacao -> verificacao -> registro. BCD e desativar o Defender exigem Modo Especialista (confirmacao dupla + snapshot + backup do BCD + Ponto de Restauracao).

Nos menus (Optimizations, Hardware, Windows, Privacy, Advanced) e nas telas internas com lista de acoes (Profiles, Change Center, Backup / Restore, submenus de energia, GPU, rede, CPU, servicos, recursos do Windows, Defender, Performance Toolkit, Interrupt Lab, Program Debloat) cada item mostra um selo colorido com o risco: `LOW` (verde), `MOD` (amarelo), `HIGH` (laranja) e `CRIT` (vermelho). O selo mostra o pior caso do item; itens sem alteracao de risco (inventarios, diagnosticos, instaladores) mostram `-`. Na tela de previa de perfis o selo aparece em cada mudanca da fila, com o aviso `restart` quando ela pede reinicializacao. Toda tela que mostra selos tem a legenda de risco logo acima do rodape.

## Painel principal

| Opcao | Area | Intencao |
|---|---|---|
| `1` | Dashboard | Estado geral do computador |
| `2` | Profiles | Aplicar conjuntos coerentes de configuracoes |
| `3` | Optimizations | Otimizacoes tradicionais (CPU, GPU, rede, memoria, servicos...) |
| `4` | Hardware | Componentes fisicos e drivers |
| `5` | Windows | Explorer, Registro, recursos, Search, Defender, SFC/DISM |
| `6` | Privacy | Telemetria, permissoes, localizacao, publicidade |
| `7` | Advanced | Toolbox, jogos, tarefas, MSI Mode, afinidade, DirectX, OBS |
| `8` | Change Center | Aplicar e reverter mudancas gerenciadas |
| `9` | Backup / Restore | Criar e restaurar estados do sistema |
| `A` | System Health | Diagnostico e reparo do Windows |
| `B` | Benchmark | Comparar metricas antes/depois |
| `C` | Global Search | Localizar uma area do painel por palavra |
| `D` | History | Consultar e exportar logs |
| `E` | Restart Center | Administrar reinicializacoes pendentes |
| `R` | Refresh status | Recalcular a linha de estado do menu |
| `X` | Exit | Encerrar o painel |

Todas as telas usam o mesmo cabecalho: secao atual, Windows/build e uma linha de estado (Defender, rede, reinicializacao pendente e ultimo perfil, com indicador verde/amarelo/vermelho). Depois vem o corpo (lista `KEY / ... / WHAT IT DOES / RISK`), a legenda de risco quando ha selos e o rodape, tudo na mesma largura do menu principal.

Todas as telas internas tem o mesmo rodape: `0` volta (a tela anterior ou o menu principal), `H` menu principal, `C` busca global, `X` sai. Teclas proprias da tela aparecem numa linha acima do rodape. Quando a tela ja usava uma dessas quatro teclas para outra coisa, a funcao original foi mantida e a tecla aparece so na linha de teclas proprias:

| Tela | Tecla | Funcao mantida |
|---|---|---|
| Dashboard | `H` | System Health |
| Revisao de perfil / fila | `C` | Cancelar (volta a Profiles) |
| Dex Toolbox | `X` | Sai do Toolbox para o menu principal |
| Paginas do Toolbox | `X` | Volta ao Toolbox |
| Hardware Security Center | `0` | Automated Security Setup |

Uma opcao invalida redesenha a tela com um aviso curto, sem pausa. A linha de estado do menu principal e recalculada na primeira entrada, ao voltar de uma tela que pode alterar o sistema e com `R`; voltar de Benchmark ou History nao recalcula. A cor da interface fica em Dashboard > Settings > Change interface color.

## Perfis

Combinacoes predefinidas de acoes gerenciadas; nenhuma desativa protecoes do Windows.

| Perfil | Intencao | Risco |
|---|---|---|
| Safe | Base compativel: Defender, Update, Search ativos, energia balanceada, efeitos automaticos | Baixo |
| Balanced | Melhora jogos sem abrir mao de seguranca: Game Mode, HAGS, energia balanceada | Baixo/Moderado |
| Competitive | Prioriza resposta: Game Mode, HAGS, Alto Desempenho, menos efeitos visuais | Moderado |
| Streaming | Equilibra jogo e captura: Game Mode, HAGS, Alto Desempenho, restringe segundo plano | Moderado |
| Laptop | Melhora jogos sem energia agressiva: Game Mode, energia balanceada | Baixo |
| Privacy | Reduz identificadores e historico de atividade sem remover protecoes | Baixo |

O ultimo perfil aplicado pode ser exportado/importado via `DexTweaks_Profile.queue` na Area de Trabalho; codigos desconhecidos bloqueiam a importacao inteira.

## Otimizacoes

Rotinas tradicionais do projeto - em geral mais agressivas que os Perfis gerenciados.

| Item | Intencao | Risco |
|---|---|---|
| Windows Cleaner | Limpa temporarios, caches de navegador/app, MRU, cache de driver/shader | Moderado |
| BCDEdit Tweaks | Timer, interrupcoes, boot, virtualizacao, integridade de codigo | Critico |
| GPU Optimizations | Ajustes por fabricante (Intel, NVIDIA, AMD) | Moderado/Alto |
| GPU Optimizations > Display and MPO Lab | HAGS, Game Mode, otimizacao de jogos em janela, MPO, tela cheia exclusiva e ULPS (AMD), um por vez | Baixo/Moderado, varios `EXP` |
| GPU Optimizations > Shader Cache Manager | Tamanho do cache NVIDIA, AMD, Intel, DirectX e Steam; limpeza individual | Baixo (causa recompilacao) |
| Network Tweaks | TCP/IP e firewall; especifico para Wi-Fi/Ethernet | Moderado |
| Network Tweaks > Adapter Tuning | Propriedades que o driver do adaptador escolhido publica, com conjuntos de menor latencia, maior vazao e padrao do driver | Moderado, Alto em velocidade/duplex e jumbo |
| CPU Optimizations | Energia e agendamento por fabricante (Intel, AMD Ryzen) | Moderado |
| Memory Optimizer | Paginacao, cache e prioridades de memoria | Moderado |
| Mouse/Keyboard Tweaks | Remove aceleracao, ajusta repeticao e resposta de entrada | Baixo/Moderado |
| Internet Refresher | Limpa DNS/ARP, renova IP, reinicia pilha de rede | Moderado (interrompe a conexao) |
| Service Tweaks | Desativa servicos opcionais por categoria (telemetria, OEM, Store, Bluetooth...) | Alto |
| Service Tweaks > Live Service Auditor | Servicos e programas em execucao: descricao, fabricante, categoria, inicio, consumo e dependencias; altera um por vez | Conforme a categoria |
| Service Tweaks > Optional Devices | Desativa dispositivos opcionais de uma lista revisada, um por vez | Baixo/Moderado, `EXP` |
| Debloater | Remove apps e componentes por categoria (Store, Xbox, Edge, OneDrive, Copilot...) | Alto |
| Custom Power Plan | Plano de energia coerente por tipo de equipamento | Moderado |
| Browser Config | Reduz rastreamento preservando updates de seguranca, Safe Browsing e SSL | Moderado |

### Notas das centrais

- **Live Service Auditor**: servicos protegidos e servicos do Windows nao revisados aparecem so para consulta. Um servico em execucao nao e, por si, desperdicio. O consumo so e mostrado quando o processo nao e compartilhado. Encerrar um programa e temporario e nao tem desfazer.
- **Adapter Tuning**: nomes e valores vem do driver instalado; o que ele nao oferece nao aparece. Os conjuntos usam apenas palavras-chave padronizadas do NDIS. A conexao cai por alguns segundos. Menor latencia custa CPU e vazao; o conjunto nao e oferecido para Wi-Fi.
- **MPO**: `OverlayTestMode` nao e documentado pela Microsoft. Serve para cintilacao e flashes pretos, nao para FPS, e o Windows 11 24H2 ou mais novo pode ignora-lo.
- **NVIDIA Maximum Performance DWORDs**: valores nao documentados, `CRIT` e `EXP`, recusados em notebooks. O driver atual pode ignorar muitos deles.
- **Internet Refresher**: a redefinicao de IP apaga um endereco fixo configurado manualmente.

## Hardware

| Item | Intencao | Risco |
|---|---|---|
| Hardware Information | Inventario de CPU/GPU/RAM/placa-mae/BIOS/armazenamento; nao altera nada | - |
| Storage Acceleration | TRIM, cache por tipo de unidade, desfrag, write caching | Moderado |
| NVIDIA Driver Optimizer | Reduz telemetria/servicos/overlay opcionais da NVIDIA | Moderado/Alto |
| Tweaked NVIDIA Driver | Instala pacote modificado (download controlado, assinatura Authenticode verificada) | Alto |
| AMD Driver Optimization | Reduz telemetria e processos opcionais do AMD Software | Moderado/Alto |
| Hardware Security Center | Windows Hello, BitLocker, Credential/Device Guard, Core Isolation, System Guard, HVCI, Smart Card, relatorio de conformidade | Depende de TPM/Secure Boot/virtualizacao |
| Audio Center | Dispositivos e drivers, temporizador de energia, efeitos por dispositivo, volume em chamadas, servicos de fabricante (Realtek, Nahimic, Waves) | Baixo/Moderado, `EXP` nos efeitos |
| USB Optimization | Desliga a suspensao de entrada, audio e camera USB, so nos valores que o driver ja tem | Moderado |
| Driver Center | Versao, fabricante, data, assinatura e problemas; relatorio JSON/CSV; atalhos para fontes oficiais. Nao baixa nem instala drivers | - |
| Monitor / Display Optimization | Resposta visual, energia e parametros de exibicao | Moderado |

## Windows

| Item | Intencao | Risco |
|---|---|---|
| Search Index Optimizer | Reduz indexacao; modo completo desativa a Busca inteira | Alto |
| Windows Defender Optimizer | Gaming (mantem protecao ativa) / Performance (desativa tempo real) / Remocao completa (bloqueada por seguranca) | Moderado / Critico / - |
| Windows Explorer Fixes | Menos animacao, thumbnails, historico de recentes | Moderado |
| System File Checker | SFC, DISM, limpeza do Component Store, reset da Store | - (15-30+ min) |
| Registry Fixes | Reduz sugestoes, anuncios e efeitos via politicas de Registro | Moderado |
| Windows Features Manager | Ativa/desativa recursos opcionais (Hyper-V, WSL, .NET, IE, containers...) por modo | Depende do modo |

## Privacidade

| Item | Intencao | Risco |
|---|---|---|
| Telemetry & Data Blocker | Reduz telemetria, diagnostico, tarefas de coleta | Alto |
| Cortana & Search Privacy | Remove Cortana, historicos e integracao web da busca | Alto |
| Account & Cloud Sync | Limita Conta Microsoft e sincronizacao na nuvem | Moderado/Alto |
| Location & Sensor Privacy | Limita localizacao, mapas, sensores | Moderado |
| App Permissions | Restringe camera, microfone, contatos, notificacoes, segundo plano | Moderado |
| Advertising & Style | Desativa ID de publicidade e sugestoes | Baixo |
| Privacy Data Cleanup | Apaga caches, historicos e rastros locais | Moderado |
| DNS and Hosts Protection | DNS por adaptador (Cloudflare, Google, Quad9, AdGuard, proprio ou automatico) e bloqueio de dominios digitados pelo usuario | Baixo/Moderado; Alto em PC de dominio |
| Advanced Security, Complete Privacy Audit | Ainda nao implementados; ficam ocultos do menu | - |

No arquivo hosts o Dex so cria e remove linhas dentro do proprio bloco (`DexTweaks`). Dominios do Windows, de login, certificados, seguranca e jogos sao recusados, e nenhuma lista pronta e importada.

## Ferramentas avancadas

| Item | Intencao | Risco |
|---|---|---|
| Dex Toolbox | Instala/consulta/atualiza software via Chocolatey (~200 itens no catalogo, checksum obrigatorio) | - |
| Game Boosters | Detecta Valorant, CS2, Minecraft, Fortnite, Warzone e Roblox instalados, ou qualquer `.exe`: GPU, tela cheia, prioridade, preset grafico (Fortnite e Minecraft) e limpeza de valores antigos do Dex | Baixo/Moderado, `EXP` |
| Scheduled Tasks | Desativa tarefas de segundo plano consideradas dispensaveis | Alto |
| Interrupt and Scheduling Lab | MSI, prioridade e nucleo de um dispositivo por vez, com a topologia da CPU (SMT e hibrida) | Alto, `EXP` |
| DPC and Latency Center | Amostras de DPC e interrupcao, antes/depois e exportacao | - |
| Startup Manager (Performance Toolkit) | Liga e desliga programas que abrem com o Windows, com historico | Baixo |
| Program Debloat | Reduz inicializacao/telemetria/cache de Chrome, Firefox, Spotify, Steam, Discord | Moderado |
| DirectX Optimization | Renderizacao e latencia grafica | Moderado |
| OBS Optimizer | Configuracao de encoder (NVENC/AMF/x264) e qualidade | - |
| Stream Optimizer | Prioriza o jogo e reduz custo de ferramentas de streaming | Alto |

### Notas

- **Jogos**: o Dex nao altera pastas, arquivos protegidos, processos nem servicos de anticheat. Prioridade de CPU e recusada para jogos com anticheat. Nada promete FPS.
- **Interrupt Lab**: controladores de armazenamento sao somente leitura, porque um valor errado pode impedir a inicializacao. Nao existe mais mascara universal. `R` restaura um snapshot feito por versoes antigas.
- **DPC and Latency Center**: mostra parcela de tempo de CPU, nao microssegundos, e nao aponta o driver culpado. Para isso use LatencyMon ou Windows Performance Analyzer.
- **Startup Manager**: usa o mesmo registro liga/desliga do Gerenciador de Tarefas; a entrada nunca e apagada. O item do Windows Security e protegido.

## Central de alteracoes

Mostra o estado atual de Game Mode, HAGS, Windows Search, plano de energia e Defender, com acoes individuais ou em fila.

| Acao | Reinicializacao |
|---|---|
| Game Mode on | Normalmente nao |
| HAGS on/off | Sim |
| Balanced / High Performance power | Nao |
| Search on/off | Pode ser recomendada |
| Defender protection | Pode ser recomendada |
| Restore snapshot | Sim |

Fila personalizada aplica varias acoes em lote (snapshot antes). Codigos aceitos: `DEFENDER_ON`, `UPDATES_ON`, `SEARCH_ON`, `SEARCH_OFF`, `GM_ON`, `HAGS_ON`, `HAGS_OFF`, `PWR_BAL`, `PWR_HIGH`, `VFX_AUTO`, `VFX_PERF`, `TELEMETRY_SAFE`, `ADS_OFF`, `ACTIVITY_OFF`, `DELIVERY_OFF`, `BGAPPS_OFF`.

## Backup e restauracao

| Recurso | Cobre |
|---|---|
| Snapshot gerenciado | Game Mode/DVR, HAGS, efeitos visuais, politicas usadas pelo Dex, Advertising ID, energia, startup de Update/BITS/Search, Defender, BCD |
| Restauracao | Snapshot inteiro, por modulo (Registro, servicos, energia, Defender, BCD), ou um snapshot mais antigo |
| Windows Restore Point | Restauracao nativa do Windows (exige System Protection habilitado) |
| Full Registry Backup | Hives `SOFTWARE`, `SYSTEM`, `DEFAULT`, `SECURITY`, `SAM`, `NTUSER` - recuperacao avancada via Ambiente de Recuperacao, nao para importar em sessao normal |
| Windows System Restore | Abre `rstrui.exe` |

### Como o desfazer funciona

1. O Dex le o estado atual de cada item e grava em `snapshot.json`, incluindo tipo do valor e o fato de ele nao existir.
2. O arquivo e relido e conferido por SHA-256. Se a leitura ou a gravacao falhar, a operacao e bloqueada.
3. O valor e gravado, lido de volta e classificado.
4. **Undo a change** lista cada alteracao, da mais nova para a mais antiga. A restauracao devolve o valor exato ou remove o que nao existia.
5. Se outro programa mudou o valor depois, o item e mantido e informado; forcar exige confirmacao.

Rotinas tradicionais passam pelo mesmo registro: o estado e capturado antes e comparado no fim. Nao ha desfazer para arquivos apagados (limpeza, Debloater, cache de shader), programas encerrados, redefinicao de Winsock/IP, reparos diretos do Windows Repair Center e regras de firewall.

Recuperacao manual: snapshot pelo menu; se o Windows nao iniciar, Modo de Seguranca e depois `Backup / Restore`; em ultimo caso, Ponto de Restauracao ou os hives do Full Registry Backup.

A pasta de dados remove heranca de permissoes e concede acesso apenas a Administradores e SYSTEM.

## Saude do sistema

| Item | Faz |
|---|---|
| Quick health check | `DISM /CheckHealth` + `sfc /verifyonly`, sem reparo |
| Full Windows repair | `DISM /RestoreHealth` + `sfc /scannow`, marca reinicializacao |
| Storage health report | Discos e volumes: tipo, saude, espaco |
| Critical event report | Ate 100 eventos criticos/erro do log System (7 dias) |
| Windows Repair Center | Diagnostico e reparo separados de Windows Update, relogio, Explorer, notificacoes, Store, efeitos visuais e arquivos do sistema. Nada roda sozinho; so o que esta desativado ou bloqueado e alterado |
| Security status audit | Defender, protecao em tempo real, comportamento, firewall, Secure Boot, TPM |

## Benchmark

| Tipo | Onde | O que prova |
|---|---|---|
| Diagnostico administrativo | Settings of this PC | Como a maquina esta configurada |
| Indicadores indiretos | Capture / Compare / Export | CPU, DPC, interrupcoes, trocas de contexto, memoria e disco |
| Desempenho real do jogo | Ferramenta externa | FPS, frametime, 1% low e latencia |

Cada captura usa 60 amostras com um segundo de intervalo. A comparacao usa a mediana e so marca a mudanca como `outside` quando ela passa da variacao de uma mesma captura; avisa se o plano de energia, a build ou a quantidade de programas mudou e recusa capturas com tamanhos diferentes. O Dex nunca mostra FPS ou latencia: use CapFrameX, PresentMon ou NVIDIA FrameView, com tres execucoes antes e tres depois.

## Pesquisa, historico e reinicializacao

- Codigos novos da busca: `SVC`, `NET`, `GPU`, `SHADER`, `AUDIO`, `DRV`, `DPC`, `IRQ`, `GAME`, `START`, `DNS`, `REPAIR` e `UNDO`.
- **Global Search**: termos como `GPU`, `restore`, `Defender`, `streaming` retornam a area correspondente do painel (nao busca comandos internos). Enter vazio volta ao menu; na tela de resultados digite o codigo do inicio da linha, ou `0`/`H`/`C`/`X`.
- **History**: log da sessao atual, logs anteriores, exportacao, limpeza (preservando a sessao atual).
- **Restart Center**: mostra reinicializacao pendente, reinicia agora, agenda em 60s, cancela agendamento, ou limpa so o lembrete interno (nao elimina uma reinicializacao exigida pelo Windows).

## Dados gerados

```text
%ProgramData%\DexTweaks\
|-- Backups\   (Managed_* e FullRegistry_*)
|-- Logs\      (Session_YYYYMMDD_HHMMSS.log)
|-- Reports\   (dashboard, health, storage, eventos, seguranca, drivers, latencia, benchmark)
`-- State\     (aceite inicial, cor, ultimo perfil/snapshot, fila, catalogo de busca, history.jsonl)
```

## Fluxo recomendado

**Primeiro uso:** administrador -> Ponto de Restauracao -> `System Health` (diagnostico rapido) -> baseline no Benchmark -> perfil `Safe` ou `Balanced` -> reiniciar -> capturar resultado e comparar -> so depois avaliar otimizacoes tradicionais individualmente.

**Para desfazer:** `Backup / Restore` (integral ou por modulo) -> reiniciar. Arquivos/drivers removidos: Windows System Restore. Corrupcao do Windows: DISM + SFC.

## Testes internos

```bat
Dex-Tweaks.bat --self-test
Dex-Tweaks.bat --smoke-test
powershell -NoProfile -ExecutionPolicy Bypass -File tests\Test-Screens.ps1
```

`--self-test` valida labels duplicados, destinos de `goto`/`call` (com e sem dois-pontos), modulos obrigatorios, navegacao, codificacao do arquivo (ASCII puro), quebras de linha CRLF e disciplina de code page. Tambem roda os testes do motor PowerShell embutido, com estado simulado e um arquivo de Registro privado. `--smoke-test` roda o fluxo gerenciado completo (deteccao de SO, dashboard, perfil, snapshot, aplicar e desfazer) em dados temporarios, sem aplicar tweaks reais. `Test-Screens.ps1` abre as telas com uma maquina simulada, pressiona as teclas e confere as respostas, inclusive cancelamento e entrada invalida; leva alguns minutos.

`--screen-test Label` abre uma unica tela e so funciona com `DEX_TEST_ROOT` e `DEX_MOCK_FILE` definidos; nesse modo o motor recusa gravacoes reais. Rotinas tradicionais nao usam o motor para gravar, por isso o teste nunca as executa.

## Observacoes finais

- Nenhum tweak garante aumento de FPS; meça na mesma carga e condicoes.
- Remover arquivos/apps nao e o mesmo que alterar uma configuracao - backups gerenciados restauram o que foi capturado, nao dados apagados.
- Em maquinas corporativas, politicas de dominio podem sobrescrever o Dex ou serem sobrescritas por ele.
- Perfis gerenciados sao a opcao recomendada para uso comum; BCDEdit, Defender Removal, MSI Mode e remocao de componentes sao operacoes especializadas.

## Creditos e licencas

O projeto [Batlez Tweaks](https://github.com/Batlez/Batlez-Tweaks) (licenca MIT, Copyright (c) 2025 Batlez, commit `ea2c439`) foi usado como referencia de ideias: auditor de servicos, central de latencia, controle de MPO, locais de cache de shader, ferramentas de reparo, inicializacao e deteccao do Roblox. As centrais listadas foram escritas do zero para o Dex; nenhum trecho de codigo, perfil `.nip` ou lista de hosts foi copiado para elas. Se algum trecho vier a ser reutilizado, o aviso de copyright e o texto da licenca MIT precisam acompanha-lo.

Nomes de produtos pertencem aos seus donos. LatencyMon, CapFrameX, PresentMon e NVIDIA FrameView sao apenas indicados, nao distribuidos.
