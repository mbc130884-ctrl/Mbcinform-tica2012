# ============================================================
#  MANUTENCAO MBC v3 - PowerShell
#  Para o Marcos (MBC Informatica) - Windows 10/11
#  Abrir pelo "Abrir_Manutencao_MBC.bat" (mesma pasta).
#
#  REGRA DE OURO DO PROJETO (vale para tudo):
#  - Mostrar a LISTA primeiro; o Marcos escolhe.
#  - Perguntar UM POR UM antes de instalar/atualizar/aplicar.
#  - Nada de debloat da internet, limpar cookies, apagar
#    Prefetch ou cacador automatico de driver (quebram tudo).
# ============================================================

# --- Auto-elevacao: se nao for admin, reabre como admin ---
$admin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) {
    Start-Process powershell -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}
$Host.UI.RawUI.WindowTitle = "Manutencao MBC v3"

# ---------------- Painel de reconhecimento ----------------
function Mostrar-Reconhecimento {
    Write-Host ""
    Write-Host " ============================================================" -ForegroundColor Cyan
    Write-Host "    RECONHECIMENTO DA MAQUINA" -ForegroundColor Cyan
    Write-Host " ============================================================" -ForegroundColor Cyan
    try {
        $os  = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion"
        $cpu = (Get-CimInstance Win32_Processor | Select-Object -First 1).Name
        $ram = Get-CimInstance Win32_ComputerSystem
        $gpu = (Get-CimInstance Win32_VideoController | Select-Object -First 1).Name
        $up  = (Get-Date) - (Get-CimInstance Win32_OperatingSystem).LastBootUpTime
        Write-Host (" Windows : {0} {1} (build {2})" -f $os.ProductName, $os.DisplayVersion, $os.CurrentBuild)
        Write-Host (" CPU     : {0}" -f $cpu)
        Write-Host (" RAM     : {0} GB" -f [math]::Round($ram.TotalPhysicalMemory/1GB,1))
        Write-Host (" Video   : {0}" -f $gpu)
        Write-Host (" Ligado ha: {0} dia(s), {1} hora(s)" -f $up.Days, $up.Hours)
    } catch { Write-Host " (nao foi possivel ler todos os dados do sistema)" }
    Write-Host ""
    Write-Host " Discos:" -ForegroundColor Yellow
    try {
        Get-Volume | Where-Object DriveLetter | ForEach-Object {
            Write-Host ("  {0}:  livre {1} GB de {2} GB" -f $_.DriveLetter, [math]::Round($_.SizeRemaining/1GB,1), [math]::Round($_.Size/1GB,1))
        }
        Get-PhysicalDisk | ForEach-Object {
            $linha = "  {0} - {1} - Saude: {2}" -f $_.FriendlyName, $_.MediaType, $_.HealthStatus
            try {
                $rel = $_ | Get-StorageReliabilityCounter -ErrorAction Stop
                if ($rel.Temperature) { $linha += (" - Temperatura: {0} C" -f $rel.Temperature) }
                if ($rel.Wear)        { $linha += (" - Desgaste: {0}%" -f $rel.Wear) }
            } catch {}
            Write-Host $linha
        }
    } catch {}
    # Temperaturas CPU/GPU via LibreHardwareMonitor (se estiver instalado/rodando)
    $temps = $null
    try { $temps = Get-CimInstance -Namespace "root\LibreHardwareMonitor" -ClassName Sensor -ErrorAction Stop | Where-Object { $_.SensorType -eq 'Temperature' } } catch {}
    if ($temps) {
        Write-Host ""
        Write-Host " Temperaturas (LibreHardwareMonitor):" -ForegroundColor Yellow
        $temps | ForEach-Object { Write-Host ("  {0}: {1} C" -f $_.Name, [math]::Round($_.Value,0)) }
    } else {
        Write-Host ""
        Write-Host " Temperaturas de CPU/video: instale o LibreHardwareMonitor" -ForegroundColor DarkYellow
        Write-Host " pelo Kit de Programas (item 31) para liberar esta leitura."
    }
    Write-Host " ============================================================" -ForegroundColor Cyan
}

function Expandir-Escolha($texto) {
    $t = $texto.Trim()
    if ($t -match '^[Tt]$') { return @(1..19) + @(30,31,32) }
    if ($t -match '^[Oo]$') { return 20..29 }
    $t = $t -replace '\s+a\s+', '-'
    $lista = @()
    foreach ($parte in ($t -split '[\s,]+')) {
        if ($parte -match '^(\d+)-(\d+)$') { $lista += [int]$Matches[1]..[int]$Matches[2] }
        elseif ($parte -match '^\d+$') { $lista += [int]$parte }
    }
    return $lista
}

function Confirmar($pergunta) {
    $r = Read-Host " $pergunta (S/N)"
    return ($r -match '^[Ss]')
}

# ---------------- Drivers ----------------
function Mostrar-DriversFaltando {
    $falt = Get-PnpDevice -ErrorAction SilentlyContinue | Where-Object { $_.Status -ne 'OK' }
    if (-not $falt) { Write-Host " Nenhum dispositivo com problema - todos os drivers OK." -ForegroundColor Green; return @() }
    Write-Host " Dispositivos com problema/sem driver:" -ForegroundColor Yellow
    foreach ($d in $falt) {
        $hw = (Get-PnpDeviceProperty -InstanceId $d.InstanceId -KeyName 'DEVPKEY_Device_HardwareIds' -ErrorAction SilentlyContinue).Data | Select-Object -First 1
        Write-Host ("  - {0} [{1}]" -f $d.FriendlyName, $d.Class)
        if ($hw) { Write-Host ("    Hardware ID: {0}" -f $hw) }
    }
    return $falt
}

function Item-Drivers {
    $null = Mostrar-DriversFaltando
    Write-Host ""
    Write-Host " Como tentar resolver (um passo por vez, com sua confirmacao):"
    if (Confirmar "1) Instalar drivers da sua PASTA-BANCO (pendrive/OneDrive)?") {
        $pasta = Read-Host " Cole o caminho da pasta-banco de drivers"
        if (Test-Path $pasta) {
            pnputil /add-driver "$pasta\*.inf" /subdirs /install
            Write-Host " Instalacao da pasta-banco concluida."
        } else { Write-Host " Pasta nao encontrada - passo pulado." -ForegroundColor DarkYellow }
    }
    if (Confirmar "2) Buscar drivers pelo Windows Update (abre Atualizacoes Opcionais)?") {
        UsoClient StartScan
        Start-Process "ms-settings:windowsupdate-optionalupdates"
        Write-Host " Na tela que abriu, marque os drivers que quiser (um por um la tambem)."
        Pause
    }
    Write-Host ""
    $null = Mostrar-DriversFaltando
}

# ---------------- Kit de programas ----------------
$KIT = [ordered]@{
    "Navegadores" = @(
        @("Google Chrome","Google.Chrome"), @("Microsoft Edge (ja vem no Windows)","Microsoft.Edge"),
        @("Opera","Opera.Opera"), @("Opera GX (games)","Opera.OperaGX"),
        @("Opera One com IA (Aria)","Opera.Opera"), @("Brave","Brave.Brave"), @("Mozilla Firefox","Mozilla.Firefox"))
    "Essencial pos-formatacao" = @(
        @("7-Zip","7zip.7zip"), @("VLC","VideoLAN.VLC"), @("Adobe Acrobat Reader","Adobe.Acrobat.Reader.64-bit"),
        @("LibreOffice","TheDocumentFoundation.LibreOffice"), @("PowerToys","Microsoft.PowerToys"),
        @("SumatraPDF (PDF leve)","SumatraPDF.SumatraPDF"), @("Notepad++","Notepad++.Notepad++"))
    "Manutencao e diagnostico (bancada MBC)" = @(
        @("LibreHardwareMonitor (temperaturas)","LibreHardwareMonitor.LibreHardwareMonitor"),
        @("CrystalDiskInfo (saude do disco)","CrystalDewWorld.CrystalDiskInfo"),
        @("CrystalDiskMark (velocidade do disco)","CrystalDewWorld.CrystalDiskMark"),
        @("CPU-Z","CPUID.CPU-Z"), @("GPU-Z","TechPowerUp.GPU-Z"), @("HWiNFO","REALiX.HWiNFO"),
        @("Everything (busca instantanea)","voidtools.Everything"), @("WizTree (quem ocupa o disco)","AntibodySoftware.WizTree"),
        @("Windows Terminal","Microsoft.WindowsTerminal"))
    "Reparo e utilidades" = @(
        @("Rufus (pendrive bootavel)","Rufus.Rufus"), @("Ventoy (pendrive multi-boot)","Ventoy.Ventoy"),
        @("ShareX (prints)","ShareX.ShareX"), @("NanaZip","M2Team.NanaZip"), @("RustDesk (suporte remoto)","RustDesk.RustDesk"))
    "Editores de video" = @(
        @("CapCut","ByteDance.CapCut"), @("Kdenlive","KDE.Kdenlive"), @("Shotcut","Meltytech.Shotcut"), @("OBS Studio","OBSProject.OBSStudio"))
    "Edicao de imagem" = @(
        @("GIMP","GIMP.GIMP"), @("Krita","KDE.Krita"), @("Paint.NET","dotPDN.PaintDotNet"), @("Inkscape","Inkscape.Inkscape"))
    "Games" = @(
        @("Steam","Valve.Steam"), @("Epic Games Launcher","EpicGames.EpicGamesLauncher"),
        @("Discord","Discord.Discord"), @("MSI Afterburner","MSI.Afterburner"))
    "Midia e extras" = @(
        @("Spotify","Spotify.Spotify"), @("Telegram","Telegram.TelegramDesktop"),
        @("Zoom","Zoom.Zoom"), @("HandBrake (converter video)","HandBrake.HandBrake"))
}
$KIT_MANUAL = @(
    "DaVinci Resolve, Premiere e Filmora (licencas/editores fora do winget)",
    "CorelDRAW (o seu e licenciado - instalar pela sua midia)",
    "ADVOGADO: PJe Office, Java, assinadores e drivers de certificado digital/token",
    "  -> baixar SOMENTE dos sites oficiais (tribunais/ITR) - lista no README do GitHub"
)

function Item-Kit {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { Write-Host " Winget nao encontrado neste PC."; return }
    Write-Host ""
    Write-Host " KIT DE PROGRAMAS - categorias:" -ForegroundColor Yellow
    $cats = @($KIT.Keys)
    for ($i=0; $i -lt $cats.Count; $i++) { Write-Host ("  {0} - {1}" -f ($i+1), $cats[$i]) }
    Write-Host "  M - Ver itens de instalacao MANUAL (fora do winget)"
    $esc = Read-Host " Escolha a categoria (numero), T para todas ou S para sair"
    if ($esc -match '^[Ss]$') { return }
    if ($esc -match '^[Mm]$') { $KIT_MANUAL | ForEach-Object { Write-Host "  - $_" }; Pause; return }
    $selCats = @()
    if ($esc -match '^[Tt]$') { $selCats = $cats } else {
        $idx = 0
        if ([int]::TryParse($esc, [ref]$idx) -and $idx -ge 1 -and $idx -le $cats.Count) { $selCats = @($cats[$idx-1]) }
        else { Write-Host " Categoria invalida."; return }
    }
    foreach ($cat in $selCats) {
        Write-Host ""
        Write-Host " == $cat ==" -ForegroundColor Cyan
        Write-Host " Lista: " ($KIT[$cat] | ForEach-Object { $_[0] }) -join ", "
        foreach ($prog in $KIT[$cat]) {
            if (Confirmar ("Instalar {0}?" -f $prog[0])) {
                winget install --id $prog[1] -e --accept-source-agreements --accept-package-agreements
            } else { Write-Host ("  Pulado: {0}" -f $prog[0]) }
        }
    }
    Write-Host " Kit concluido."
}

# ---------------- Atualizar programas (lista e escolhe) ----------------
function Item-AtualizarProgramas {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { Write-Host " Winget nao encontrado neste PC."; return }
    Write-Host " Buscando atualizacoes disponiveis..."
    $linhas = winget upgrade --accept-source-agreements | Out-String -Stream
    $apps = @()
    $depois = $false
    foreach ($l in $linhas) {
        if ($l -match '^-{5,}') { $depois = $true; continue }
        if (-not $depois) { continue }
        if ($l -match '^\s*(\d+) atualiza') { break }
        $tok = $l.Trim() -split '\s{2,}'
        if ($tok.Count -ge 4) {
            $resto = $tok[0..($tok.Count-4)]
            $apps += [pscustomobject]@{ Nome = ($resto -join ' '); Id = $tok[$tok.Count-3] }
        } elseif ($l.Trim() -match '\S+\s+\S+\s+\S+\s+\S+') {
            $p = $l.Trim() -split '\s+'
            if ($p.Count -ge 4) { $apps += [pscustomobject]@{ Nome = ($p[0..($p.Count-4)] -join ' '); Id = $p[$p.Count-3] } }
        }
    }
    if ($apps.Count -eq 0) { Write-Host " Nao consegui listar pelo winget agora (ou esta tudo atualizado)."; winget upgrade; return }
    Write-Host ""
    Write-Host " Programas com atualizacao disponivel:" -ForegroundColor Yellow
    for ($i=0; $i -lt $apps.Count; $i++) { Write-Host ("  {0} - {1}" -f ($i+1), $apps[$i].Nome) }
    $esc = Read-Host " Quais atualizar? (numeros, faixa, T = todos, S = sair)"
    if ($esc -match '^[Ss]$') { return }
    $idxs = Expandir-Escolha $esc
    foreach ($ix in $idxs) {
        if ($ix -ge 1 -and $ix -le $apps.Count) {
            $a = $apps[$ix-1]
            if (Confirmar ("Atualizar {0}?" -f $a.Nome)) {
                winget upgrade --id $a.Id -e --accept-source-agreements --accept-package-agreements
            } else { Write-Host ("  Pulado: {0}" -f $a.Nome) }
        }
    }
}

# ---------------- Fluxo pos-formatacao ----------------
function Item-PosFormatacao {
    Write-Host ""
    Write-Host " FLUXO POS-FORMATACAO (ordem do Marcos):" -ForegroundColor Yellow
    Write-Host " 1) Rede primeiro (banco de drivers)  2) Testar conexao"
    Write-Host " 3) Windows Update e drivers  4) Kit essencial"
    if (Confirmar "Passo 1: instalar drivers da sua pasta-banco agora?") {
        $pasta = Read-Host " Cole o caminho da pasta-banco de drivers"
        if (Test-Path $pasta) { pnputil /add-driver "$pasta\*.inf" /subdirs /install } else { Write-Host " Pasta nao encontrada." }
    }
    Write-Host " Passo 2: testando a conexao..."
    if (Test-Connection 8.8.8.8 -Count 4 -Quiet) { Write-Host " ONLINE - da pra prosseguir." -ForegroundColor Green }
    else { Write-Host " SEM INTERNET ainda - resolva a rede antes de continuar." -ForegroundColor Red; return }
    if (Confirmar "Passo 3: abrir o Windows Update e forcar a busca?") { Executar-Item 10 }
    if (Confirmar "Passo 3b: conferir drivers que faltam?") { Item-Drivers }
    if (Confirmar "Passo 4: abrir o Kit de Programas?") { Item-Kit }
    Write-Host " Fluxo pos-formatacao concluido."
}

# ---------------- Itens do menu ----------------
function Executar-Item([int]$n) {
    Write-Host ""
    Write-Host " ----- Executando item $n -----" -ForegroundColor Cyan
    switch ($n) {
        1  { Get-ChildItem "$env:TEMP" -Recurse -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue; Write-Host " Temporarios do usuario limpos (o que esta em uso fica)." }
        2  { Get-ChildItem "C:\Windows\Temp" -Recurse -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue; Write-Host " Temporarios do Windows limpos." }
        3  { cleanmgr /sageset:1; cleanmgr /sagerun:1 }
        4  { Clear-RecycleBin -Force -ErrorAction SilentlyContinue; Write-Host " Lixeira esvaziada." }
        5  { Clear-DnsClientCache; Write-Host " Cache DNS limpo." }
        6  { Stop-Service wuauserv, bits -Force -ErrorAction SilentlyContinue; Get-ChildItem "C:\Windows\SoftwareDistribution\Download" -Recurse -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue; Start-Service bits, wuauserv -ErrorAction SilentlyContinue; Write-Host " Cache do Windows Update limpo." }
        7  { DISM /Online /Cleanup-Image /RestoreHealth }
        8  { sfc /scannow }
        9  { chkdsk C: /scan }
        10 { Write-Host " Abrindo o Windows Update e forcando a busca..."; UsoClient StartInteractiveScan; Start-Process "ms-settings:windowsupdate" }
        11 {
            Write-Host " ATUALIZACAO POR EKB:" -ForegroundColor Yellow
            Write-Host "   Win10 21H1=KB4562830 | 21H2=KB5003791 | 22H2=KB5015684 | Win11 23H2=KB5027397"
            Write-Host "   Win11 24H2 (build 26100) ja e a atual: sem EKB."
            $os = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion"
            Write-Host (" Sua versao: {0} (build {1})" -f $os.DisplayVersion, $os.CurrentBuild)
            Start-Process "https://www.catalog.update.microsoft.com/Search.aspx?q=enablement+package"
            Pause
        }
        12 { Item-AtualizarProgramas }
        13 { Optimize-Volume -DriveLetter C -ReTrim -Verbose }
        14 { Write-Host " Programas que abrem com o Windows:"; Get-CimInstance Win32_StartupCommand | Select-Object -ExpandProperty Name; Start-Process taskmgr }
        15 { Start-MpScan -ScanType QuickScan; Write-Host " Verificacao rapida do antivirus concluida." }
        16 {
            Get-NetIPConfiguration | Where-Object IPv4Address | Select-Object InterfaceAlias, @{N='IPv4';E={$_.IPv4Address.IPAddress}}, @{N='Gateway';E={$_.IPv4DefaultGateway.NextHop}}, @{N='DNS';E={$_.DNSServer.ServerAddresses -join ', '}} | Format-List
            Write-Host " Teste de conexao (ping 8.8.8.8):"
            Test-Connection 8.8.8.8 -Count 4
        }
        17 { Write-Host " Top 10 processos por memoria RAM:"; Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 10 Name, Id, @{N='RAM(MB)';E={[math]::Round($_.WorkingSet64/1MB,1)}} | Format-Table -AutoSize }
        18 { Write-Host " Saude dos discos:"; Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus, OperationalStatus | Format-Table -AutoSize; Get-Volume | Where-Object DriveLetter | Select-Object DriveLetter, FileSystemLabel, @{N='Livre(GB)';E={[math]::Round($_.SizeRemaining/1GB,2)}}, @{N='Total(GB)';E={[math]::Round($_.Size/1GB,2)}} | Format-Table -AutoSize }
        19 {
            $arq = "$env:USERPROFILE\Desktop\Relatorio_MBC.txt"
            Get-ComputerInfo | Out-File $arq
            Write-Host " Relatorio completo salvo em: $arq"
        }
        20 { DISM /Online /Cleanup-Image /StartComponentCleanup }
        21 { netsh winsock reset; Write-Host " Rede resetada. REINICIE o PC." }
        22 { Start-Process mdsched.exe; Write-Host " Teste de memoria agendado para a reinicializacao." }
        23 { "S" | chkdsk C: /f /r; Write-Host " Exame completo agendado. REINICIE (demora)." }
        24 { powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61; Write-Host " Plano Desempenho Maximo criado." }
        25 { powercfg /hibernate off; Write-Host " Hibernacao desligada." }
        26 { Get-WinEvent -ListLog * -ErrorAction SilentlyContinue | ForEach-Object { try { Clear-WinEvent -LogName $_.LogName -ErrorAction Stop } catch {} }; Write-Host " Logs de eventos limpos." }
        27 { Write-Host " Procurando os 15 maiores arquivos do C: (pode demorar)..."; Get-ChildItem C:\ -Recurse -File -ErrorAction SilentlyContinue | Sort-Object Length -Descending | Select-Object -First 15 FullName, @{N='Tamanho(GB)';E={[math]::Round($_.Length/1GB,2)}} | Format-Table -AutoSize }
        28 {
            $pasta = "$env:USERPROFILE\Downloads"
            $arq = Get-ChildItem $pasta -File -ErrorAction SilentlyContinue
            Write-Host (" Arquivos soltos em Downloads: {0}" -f $arq.Count)
            $arq | Select-Object -First 30 -ExpandProperty Name | ForEach-Object { Write-Host "  - $_" }
            if ($arq.Count -gt 0 -and (Confirmar "Organizar esses arquivos em pastas por extensao?")) {
                $arq | ForEach-Object {
                    $dest = Join-Path $pasta ($_.Extension.TrimStart('.').ToUpper())
                    if (-not (Test-Path $dest)) { New-Item -ItemType Directory -Path $dest | Out-Null }
                    Move-Item $_.FullName -Destination $dest
                }
                Write-Host " Downloads organizado."
            }
        }
        29 { Restart-Service Spooler -Force; Write-Host " Fila de impressao reiniciada." }
        30 { Item-PosFormatacao }
        31 { Item-Kit }
        32 { Item-Drivers }
        default { Write-Host " Item $n nao existe - pulando." -ForegroundColor DarkYellow }
    }
}

# ---------------- Inicio ----------------
Write-Host ""
Write-Host " ============================================================" -ForegroundColor Cyan
Write-Host "    MANUTENCAO MBC v3 - limpeza, reparo, atualizacao, kit" -ForegroundColor Cyan
Write-Host " ============================================================" -ForegroundColor Cyan
Mostrar-Reconhecimento
Write-Host ""
if (Confirmar "Criar um PONTO DE RESTAURACAO antes de comecar?") {
    reg add "HKLM\Software\Microsoft\Windows NT\CurrentVersion\SystemRestore" /v SystemRestorePointCreationFrequency /t REG_DWORD /d 0 /f | Out-Null
    Enable-ComputerRestore -Drive "C:\" -ErrorAction SilentlyContinue
    Checkpoint-Computer -Description "Antes da Manutencao MBC" -RestorePointType "MODIFY_SETTINGS" -ErrorAction SilentlyContinue
    Write-Host " Ponto de restauracao OK."
}

do {
    Write-Host ""
    Write-Host " ------------------------- MENU -------------------------" -ForegroundColor Cyan
    Write-Host "  LIMPEZA:  1 Temp usuario | 2 Temp Windows | 3 Limpeza de Disco"
    Write-Host "            4 Lixeira | 5 Cache DNS | 6 Cache Windows Update"
    Write-Host "  REPARO:   7 DISM | 8 SFC | 9 Disco rapido (chkdsk /scan)"
    Write-Host "  ATUALIZ.: 10 Windows Update forcado | 11 EKB | 12 Atualizar programas (lista)"
    Write-Host "  OTIMIZ.:  13 Otimizar unidade | 14 Inicializacao | 15 Antivirus rapido"
    Write-Host "  DIAGNOS.: 16 Rede (IP/DNS/ping) | 17 Top processos RAM | 18 Saude dos discos"
    Write-Host "            19 Relatorio completo (salva na Area de Trabalho)"
    Write-Host "  FLUXOS:   30 Pos-formatacao | 31 KIT DE PROGRAMAS | 32 DRIVERS"
    Write-Host "  OPCIONAIS:20 DISM profundo | 21 Reset rede | 22 Teste memoria"
    Write-Host "            23 Disco completo | 24 Desempenho maximo | 25 Hibernacao off"
    Write-Host "            26 Logs eventos | 27 Maiores arquivos | 28 Organizar Downloads"
    Write-Host "            29 Fila de impressao"
    Write-Host " ----------------------------------------------------------"
    Write-Host "  Numeros por ESPACO, FAIXA (1 a 19), T = principais+fluxos,"
    Write-Host "  O = opcionais, S = sair. Instalar/atualizar: sempre 1 por 1."
    $escolha = Read-Host " Sua escolha"
    if ($escolha -match '^[Ss]$') { break }
    foreach ($n in (Expandir-Escolha $escolha)) { Executar-Item $n }
    Write-Host ""
    Write-Host " Selecao concluida! Se algum item pediu, REINICIE o PC." -ForegroundColor Green
} while ($true)

Write-Host " Ate logo!"
Pause
