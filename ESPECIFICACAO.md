# Manutenção MBC — Especificação do projeto (decisões do Marcos)

## Regra de ouro (vale para TODO o projeto — Marcos, 26/12/2026)
- **Perguntar UM POR UM antes de aplicar qualquer coisa**: instalar, atualizar, instalar driver.
  Aparece o nome → Marcos responde S/N → só então executa e passa ao próximo.
- Downloads: **mostrar a lista primeiro**, ele escolhe; nada de instalar/atualizar tudo automático.
- Antes de aplicar qualquer novidade no script: **falar antes** (ele aprova a ideia primeiro).

## Excluído de propósito (causa logoff/quebra)
- Ferramentas de "debloat" da internet (ex.: script do christitus via irm|iex)
- Limpar cookies de navegador (desloga tudo)
- Apagar Prefetch (atrapalha), "recent" (não acelera nada)
- Caçadores automáticos de driver e "driver boosters", otimizadores milagrosos, CCleaner e similares

## Base (v1/v2 .bat → PowerShell é a versão oficial)
Menu numerado, aceita números, faixas ("1 a 14"), T (principais) e O (opcionais).
Itens 1–15 principais, 20–26 opcionais: temporários, lixeira, DNS, cache do Windows Update,
DISM RestoreHealth → SFC, chkdsk /scan, busca forçada do Windows Update, EKB (guia + catálogo;
Win11 24H2 build 26100 não precisa), winget, TRIM, inicialização, antivírus rápido,
ponto de restauração no início (frequência liberada via registro).

## Para a v3 (ideias aprovadas, ainda NÃO montadas — Marcos está trazendo mais)
1. **Painel de reconhecimento na abertura**: Windows/build, CPU, RAM, discos (saúde/espaço),
   GPU, tempo ligado, **temperatura do SSD/NVMe** (nativa) e **CPU/GPU via LibreHardwareMonitor**
   (GitHub) quando instalado.
2. **Diagnósticos novos**: rede (Get-NetIPConfiguration + ping), Top 10 processos por RAM,
   saúde dos discos (Get-PhysicalDisk/Get-Volume), especificações (Get-ComputerInfo).
3. **Extras avaliados**: maiores arquivos do disco (opcional, demora), spooler de impressão,
   organizar Downloads (opcional, com confirmação e lista antes), relatórios A–E, limpezas F–I,
   antivírus completo J, updates opcionais/drivers K, pontos de restauração L, mensal automático M.
4. **Fluxo pós-formatação** (ordem do Marcos):
   rede primeiro (banco de drivers dele) → testar conexão → Windows Update/drivers → Kit.
5. **Drivers**: detectar faltantes (dispositivos desconhecidos + código de hardware),
   tentar Windows Update e a **pasta-banco de drivers dele** (pnputil nos .inf);
   o que não resolver, listar na tela. Sem caçador automático externo.
6. **Kit de programas** (lista primeiro, pergunta um por um), categorias:
   - Navegadores: Chrome, Edge, Opera, Opera GX, Opera IA (One/Aria), Brave, Firefox
   - Essencial recém-formatado: 7-Zip, VLC, Acrobat Reader, LibreOffice, WhatsApp, PowerToys
   - Manutenção/diagnóstico: LibreHardwareMonitor, CrystalDiskInfo/Mark, CPU-Z, GPU-Z, HWiNFO,
     Everything, WizTree, Windows Terminal
   - Reparo/utilidades: Rufus, Ventoy, ShareX, Notepad++, NanaZip, SumatraPDF, RustDesk
   - Editores de vídeo: CapCut, Kdenlive, Shotcut, OBS (DaVinci/Premiere/Filmora = manual)
   - Edição de imagem: GIMP, Krita, Paint.NET, Inkscape (CorelDRAW = manual)
   - Games: Steam, Epic, Discord, Opera GX, MSI Afterburner (lista a aprovar)
   - Advogado: PJe Office, Java, assinadores e drivers de certificado digital/token
     (vários fora do winget → página de links oficiais no GitHub)
   - Mídia/extras: Spotify, Telegram, Zoom, HandBrake
7. **GitHub**: repositório "manutencao-mbc" na conta mbc130884-ctrl — criação automática
   esbarrou na instalação do app do Muse (link enviado 26/12); subir script + esta especificação
   + README com links oficiais quando o acesso for liberado.
