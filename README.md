# Manutenção MBC

Script em **PowerShell** de limpeza, reparo, atualização e otimização do Windows 10/11,
criado para a **MBC Informática** (Rio das Ostras - RJ) — para o PC da loja e para PCs de clientes.

## Como usar
1. Baixe `Manutencao_MBC_v3.ps1` e `Abrir_Manutencao_MBC.bat` **na mesma pasta**.
2. Abra pelo **`Abrir_Manutencao_MBC.bat`** (ele chama o PowerShell como administrador).
3. Ao abrir, o script mostra o **reconhecimento da máquina** (Windows, CPU, RAM, discos,
   saúde e temperatura do SSD; CPU/vídeo via LibreHardwareMonitor, se instalado).
4. No menu, digite números separados por espaço, uma **faixa** (`1 a 19`), **T** (principais
   + fluxos) ou **O** (opcionais).

## Regra de ouro do projeto
- **Lista primeiro, o usuário escolhe.**
- **Confirmação UM POR UM** antes de instalar, atualizar ou aplicar qualquer coisa.
- Nada de ferramentas de "debloat" da internet, limpeza de cookies (desloga tudo),
  apagar Prefetch ou caçadores automáticos de driver — são os que quebram o Windows.

## O que tem no menu
- **Limpeza**: temporários, lixeira, DNS, cache do Windows Update, Limpeza de Disco
- **Reparo**: DISM RestoreHealth, SFC, verificação de disco
- **Atualizações**: Windows Update forçado, guia de EKB, programas via winget (lista e escolhe)
- **Diagnóstico**: rede (IP/gateway/DNS/ping), top processos por RAM, saúde dos discos, relatório
- **Fluxo pós-formatação**: drivers da pasta-banco (rede primeiro) → teste de conexão →
  Windows Update → drivers faltantes → Kit de programas
- **Drivers**: detecta os que faltam (com Hardware ID) e instala da pasta-banco
  (`pnputil`) ou pelo Windows Update
- **Kit de programas** por categoria: Navegadores (Chrome, Edge, Opera, Opera GX,
  Opera IA, Brave, Firefox), Essencial, Manutenção/Bancada, Reparo, Editores de vídeo,
  Edição de imagem, Games e Mídia — sempre perguntando um por um

## Itens manuais (fora do winget) — baixar só das fontes oficiais
- **Editores**: DaVinci Resolve (blackmagicdesign.com), Premiere e Filmora (licenças)
- **Imagem**: CorelDRAW (mídia licenciada)
- **Advogado**: PJe Office e PJe-Calc (pje.jus.br / tribunal do seu estado), Java (java.com),
  assinadores e drivers de **certificado digital/token** (site da sua certificadora —
  ex.: SafeNet/Thales, Watchdata, GD Burti — conforme o modelo do token)

## Arquivos
- `Manutencao_MBC_v3.ps1` — script atual
- `Abrir_Manutencao_MBC.bat` — atalho de abertura
- `ESPECIFICACAO.md` — decisões e regras do projeto
- Versões anteriores (.bat v1/v2) ficaram no histórico
