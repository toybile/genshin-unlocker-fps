# Genshin Unlocker FPS

Um app para jogar Genshin Impact acima de 120 FPS com o
[genshin-fps-unlock](https://github.com/34736384/genshin-fps-unlock) sem
precisar mexer na proteção do Windows na mão a cada partida.

O app fica em inglês. Ao clicar em **Play**, ele:

1. desliga o **Controle Inteligente de Aplicativos** (Smart App Control) do Windows;
2. abre o FPS Unlocker, que abre o Genshin com o FPS escolhido;
3. espera o jogo fechar (ou o botão **Close the game**);
4. fecha o Unlocker e **religa a proteção**, confirmando na tela se ela voltou mesmo.

## Telas

| Pronto para jogar | Durante a partida | Partida encerrada |
|---|---|---|
| <img src="docs/1-inicio.png" width="260"> | <img src="docs/2-jogando.png" width="260"> | <img src="docs/3-fim.png" width="260"> |

| Proteção ficou desligada | Confirmação ao fechar o jogo | Confirmação ao sair do app |
|---|---|---|
| <img src="docs/4-religar.png" width="260"> | <img src="docs/5-confirmar-fechar.png" width="260"> | <img src="docs/6-confirmar-sair.png" width="260"> |

### Quando há atualização do Genshin

| Procurando | Atualização disponível | Atualizando no launcher | Atualizado |
|---|---|---|---|
| <img src="docs/7-procurando.png" width="200"> | <img src="docs/8-atualizacao.png" width="200"> | <img src="docs/9-atualizando.png" width="200"> | <img src="docs/10-atualizado.png" width="200"> |

Enquanto o launcher baixa, o app confere a versão instalada a cada 3 segundos (pode ficar
na bandeja). Quando a atualização termina, ele avisa de vários jeitos ao mesmo tempo: a
janela volta sozinha para a frente, toca um som, o botão na barra de tarefas pisca, o ícone
ganha uma bolinha verde (na barra e na bandeja) e aparece um balão do Windows.

O app tem ícone próprio (raio dourado em fundo roxo), para não confundir com o FPS Unlocker,
que usa a Paimon. Para gerar de novo os ícones: `tools/gerar-icone.ps1`.

- **Durante a partida**, o botão vira **Close the game**: fecha o Genshin e religa a proteção.
- **Turn protection on** aparece se o app foi fechado à força no meio de uma partida.

## Por que isso existe

O Genshin limita o jogo a 120 FPS. O FPS Unlocker passa desse limite escrevendo
na memória do jogo, e por isso o Windows o trata como software suspeito. Há
duas proteções diferentes envolvidas, e cada uma pede uma solução diferente.

### Microsoft Defender (antivírus)

O Defender detecta o Unlocker como `HackTool` e pode apagar o arquivo sem
avisar. Para evitar isso, crie uma **exclusão só para a pasta do Unlocker**:

Segurança do Windows → Proteção contra vírus e ameaças → Gerenciar
configurações → Exclusões → Adicionar uma exclusão → **Pasta** → escolha a
pasta `src` deste projeto.

O Defender continua protegendo o resto do PC; só deixa de verificar essa
pasta. Por isso, mantenha nela apenas os arquivos do projeto. Para desfazer,
remova a exclusão na mesma tela.

### Controle Inteligente de Aplicativos (Smart App Control)

É a proteção que mostra o erro:

> Failed to load stub module … An Application Control policy has blocked this file. Malicious binary reputation.

Ela bloqueia programas com má reputação e **não aceita exceções por arquivo
ou pasta**: ou está ligada para tudo, ou desligada. A exclusão do Defender
não vale para ela.

Este app a desliga só durante a partida e a religa quando o jogo fecha,
alterando `HKLM\SYSTEM\CurrentControlSet\Control\CI\Policy\VerifiedAndReputablePolicyState`
(0 = desligada, 1 = ligada) e aplicando a mudança com `CiTool.exe -r`.
Por isso o app pede permissão de administrador ao abrir.

**Cuidados:**

- Enquanto o jogo está aberto, o PC fica sem essa proteção. Não instale nem
  abra outros programas desconhecidos durante a partida.
- Se o app for fechado à força (ou o PC desligar) no meio da partida, a
  proteção pode ficar desligada. Ao abrir de novo, o app avisa e o botão vira
  **Turn protection on**. Também dá para religar em Segurança do Windows →
  Controle de aplicativos e navegador.
- Em algumas versões do Windows 11, o Controle Inteligente desligado não pode
  ser religado sem reinstalar o sistema. Este app foi testado no Windows 11
  26H2, em que religar funciona.

### Conta do jogo

Usar o FPS Unlocker viola os termos de uso da HoYoverse. Não há relatos
conhecidos de banimento por ele, mas o risco é de quem usa.

## Instalação

1. Baixe a última release do
   [genshin-fps-unlock](https://github.com/34736384/genshin-fps-unlock/releases)
   e coloque `unlockfps_nc.exe` e `UnlockerStub.dll` na pasta `src`. Esses
   arquivos não estão no repositório.
2. Crie a exclusão do Defender para a pasta `src` (veja acima).
3. Em `src/fps_config.json`, ajuste `GamePath` para o `GenshinImpact.exe` da
   sua instalação.
4. Crie o atalho de abertura (rode uma vez no PowerShell, dentro da pasta do projeto):

   ```powershell
   .\criar-atalho.ps1
   ```

5. Abra pelo atalho **Genshin Unlocker FPS** e aceite o aviso de administrador.

## Uso

- Escolha o FPS nos atalhos (60, 144, 240, 300, 500, 1000) ou no controle
  deslizante (de 60 a 1000, de 1 em 1). O valor é gravado em `src/fps_config.json`.
- Clique em **Play**. Antes de tudo, o app compara a versão instalada (`config.ini`
  da pasta do jogo) com a versão atual no servidor público da HoYoverse. Se houver
  atualização, a tela mostra as duas versões e pergunta se você quer baixar:
  - **Update** abre o launcher da HoYoverse pela Epic, onde fica o botão de
    atualizar, e passa para a tela de espera. A proteção do Windows continua ligada
    durante o download. Nela, **Notify me when done** esconde o app na bandeja e **Cancel** para
    de esperar. Quando termina, **Play now** abre o jogo e **Later** volta ao início.
  - **Not now** cancela a partida, porque o Genshin não abre desatualizado.
  - Sem internet, a checagem é pulada e o jogo abre normalmente.
- As etapas Abrir → Jogando → Fechar acendem conforme a partida.
- O botão **—** esconde o app na bandeja do sistema (setinha **^** da barra de
  tarefas). Ele continua acompanhando o jogo e avisa num balão quando religa a
  proteção. Clique no ícone para reabrir; com o botão direito há **Open** e **Exit**.
  O **×** encerra o app.
- Para sair, feche o jogo normalmente ou clique em **Close the game**.
- Passe o mouse nos selos do topo para ver o que cada um significa: o de proteção
  explica que é o **Smart App Control**, se está ligado ou desligado, onde fica no
  Windows e o valor no registro; o do jogo diz se o `GenshinImpact.exe` está aberto.
- **Recent sessions** é recolhível: clique na barra para abrir ou fechar. Dentro há um
  gráfico com as horas jogadas nos últimos 7 dias (passe o mouse numa barra para ver o
  total do dia). O histórico fica salvo em `src/historico.log` (fora do repositório).
- **Temas de elemento:** as bolinhas à direita dos selos trocam a cor de destaque
  (Geo, Anemo, Pyro, Hydro, Electro, Dendro).
- **Claro / escuro:** o botão de sol/lua no topo troca o modo. Até você escolher, o app
  segue o tema do Windows.
- O app lembra o tema, o modo e se Recent sessions estava aberto (em `src/ui_estado.txt`).

## Arquivos

| Arquivo | Para quê |
|---|---|
| `src/GenshinUnlockerFPS.ps1` | O app (PowerShell + WPF) |
| `src/fps_config.json` | Configuração do FPS Unlocker |
| `src/icone.png` | Ícone e arte do cabeçalho, extraídos do Unlocker |
| `src/Genshin 300 FPS.bat` | Versão antiga em linha de comando, mesma lógica |
| `criar-atalho.ps1` | Cria o atalho com ícone e "executar como administrador" |

O app é um script, não um `.exe`, de propósito: um executável novo e sem
assinatura seria bloqueado pelo próprio Controle Inteligente de Aplicativos.
