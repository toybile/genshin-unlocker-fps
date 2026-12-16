# Genshin Unlocker FPS
# Desliga o Controle Inteligente de Aplicativos, abre o FPS Unlocker,
# espera o Genshin fechar e religa a protecao.

$ErrorActionPreference = 'SilentlyContinue'
$src      = Split-Path -Parent $MyInvocation.MyCommand.Path
$unlocker = Join-Path $src 'unlockfps_nc.exe'
$cfgPath  = Join-Path $src 'fps_config.json'
$logPath  = Join-Path $src 'historico.log'
$chave    = 'HKLM:\SYSTEM\CurrentControlSet\Control\CI\Policy'
$nomeVal  = 'VerifiedAndReputablePolicyState'

$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin -and -not $env:GUF_PREVIEW) {
    Start-Process powershell.exe -Verb RunAs -WindowStyle Hidden -ArgumentList "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$($MyInvocation.MyCommand.Path)`""
    exit
}

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Genshin Unlocker FPS" Width="440" Height="650" WindowStyle="None"
        AllowsTransparency="True" Background="Transparent" ResizeMode="NoResize"
        WindowStartupLocation="CenterScreen" FontFamily="Segoe UI" Foreground="#F2EEFF">
  <Window.Resources>
    <Style x:Key="Vidro" TargetType="Border">
      <Setter Property="Background" Value="#1AFFFFFF"/>
      <Setter Property="BorderBrush" Value="#33FFFFFF"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="CornerRadius" Value="16"/>
    </Style>
    <Style x:Key="BarraBtn" TargetType="Button">
      <Setter Property="Foreground" Value="#FFFFFF"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" Background="#55140F2E" Margin="4,0,0,0" CornerRadius="8" Width="32" Height="28">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#26FFFFFF"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style TargetType="Slider">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Slider">
            <Grid Height="22">
              <Border Height="6" CornerRadius="3" Background="#3A3360" VerticalAlignment="Center"/>
              <Track x:Name="PART_Track">
                <Track.DecreaseRepeatButton>
                  <RepeatButton Command="Slider.DecreaseLarge" Height="6">
                    <RepeatButton.Template><ControlTemplate><Border CornerRadius="3" Background="#E8C989"/></ControlTemplate></RepeatButton.Template>
                  </RepeatButton>
                </Track.DecreaseRepeatButton>
                <Track.IncreaseRepeatButton>
                  <RepeatButton Command="Slider.IncreaseLarge" Opacity="0">
                    <RepeatButton.Template><ControlTemplate><Border Background="Transparent"/></ControlTemplate></RepeatButton.Template>
                  </RepeatButton>
                </Track.IncreaseRepeatButton>
                <Track.Thumb>
                  <Thumb Width="20" Height="20">
                    <Thumb.Template><ControlTemplate><Ellipse Fill="#FFF6E4" Stroke="#E8C989" StrokeThickness="3"/></ControlTemplate></Thumb.Template>
                  </Thumb>
                </Track.Thumb>
              </Track>
            </Grid>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
  </Window.Resources>

  <Border CornerRadius="20">
    <Border.Background>
      <LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
        <GradientStop Color="#2A1E5C" Offset="0"/>
        <GradientStop Color="#140F2E" Offset="0.6"/>
        <GradientStop Color="#0D0A1F" Offset="1"/>
      </LinearGradientBrush>
    </Border.Background>
    <Grid>
      <Grid.Clip><RectangleGeometry Rect="0,0,440,650" RadiusX="20" RadiusY="20"/></Grid.Clip>
      <Canvas IsHitTestVisible="False">
        <Ellipse Width="260" Height="260" Canvas.Left="-80" Canvas.Top="200" Fill="#7A4CFF" Opacity="0.45">
          <Ellipse.Effect><BlurEffect Radius="120"/></Ellipse.Effect></Ellipse>
        <Ellipse Width="220" Height="220" Canvas.Left="260" Canvas.Top="420" Fill="#D6A85C" Opacity="0.25">
          <Ellipse.Effect><BlurEffect Radius="120"/></Ellipse.Effect></Ellipse>
      </Canvas>

      <Image x:Name="Arte" Width="230" Height="230" HorizontalAlignment="Right" VerticalAlignment="Top"
             Margin="0,0,-10,0" Stretch="UniformToFill" Opacity="0.95" IsHitTestVisible="False">
        <Image.OpacityMask>
          <RadialGradientBrush GradientOrigin="0.75,0.15" Center="0.75,0.15" RadiusX="0.74" RadiusY="0.78">
            <GradientStop Color="#FF000000" Offset="0.25"/>
            <GradientStop Color="#99000000" Offset="0.55"/>
            <GradientStop Color="#30000000" Offset="0.78"/>
            <GradientStop Color="#00000000" Offset="0.97"/>
          </RadialGradientBrush>
        </Image.OpacityMask>
      </Image>

      <DockPanel Margin="22,10,22,20">
        <Grid x:Name="Barra" DockPanel.Dock="Top" Height="34" Background="Transparent">
          <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
            <Image x:Name="IconeMini" Width="16" Height="16" Margin="0,0,8,0"/>
            <TextBlock Text="Genshin Unlocker FPS" FontSize="12" Foreground="#B8B0D8" VerticalAlignment="Center"/>
          </StackPanel>
          <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
            <Button x:Name="BtnMin" Style="{StaticResource BarraBtn}" FontFamily="Segoe MDL2 Assets" FontSize="10" Content="&#xE921;"/>
            <Button x:Name="BtnFechar" Style="{StaticResource BarraBtn}" FontFamily="Segoe MDL2 Assets" FontSize="10" Content="&#xE8BB;"/>
          </StackPanel>
        </Grid>

        <StackPanel DockPanel.Dock="Top" Margin="0,26,0,0">
          <TextBlock Text="Genshin" FontSize="30" FontWeight="SemiBold" Foreground="#E8C989"/>
          <TextBlock Text="Unlocker FPS" FontSize="30" FontWeight="Light" Margin="0,-8,0,0"/>
          <StackPanel Orientation="Horizontal" Margin="0,14,0,0">
            <Border x:Name="SeloSac" CornerRadius="11" Padding="10,3" Margin="0,0,8,0">
              <StackPanel Orientation="Horizontal">
                <TextBlock x:Name="IcoSac" FontFamily="Segoe MDL2 Assets" FontSize="11" VerticalAlignment="Center" Margin="0,0,6,0" Text="&#xEA18;"/>
                <TextBlock x:Name="TxtSac" FontSize="12" FontWeight="SemiBold"/>
              </StackPanel>
            </Border>
            <Border x:Name="SeloJogo" CornerRadius="11" Padding="10,3">
              <StackPanel Orientation="Horizontal">
                <TextBlock x:Name="IcoJogo" FontFamily="Segoe MDL2 Assets" FontSize="11" VerticalAlignment="Center" Margin="0,0,6,0" Text="&#xE7FC;"/>
                <TextBlock x:Name="TxtJogo" FontSize="12" FontWeight="SemiBold"/>
              </StackPanel>
            </Border>
          </StackPanel>
        </StackPanel>

        <Border DockPanel.Dock="Bottom" Style="{StaticResource Vidro}" Padding="16,10" Margin="0,14,0,0">
          <StackPanel>
            <TextBlock Text="Últimas sessões" FontSize="11" Foreground="#9A92C0" Margin="0,0,0,4"/>
            <TextBlock x:Name="TxtHist" FontFamily="Consolas" FontSize="11" Foreground="#C9C2E8" LineHeight="17"/>
          </StackPanel>
        </Border>

        <Button x:Name="BtnJogar" DockPanel.Dock="Bottom" Height="52" Margin="0,16,0,0" Cursor="Hand" Tag="&#xE768;">
          <Button.Template>
            <ControlTemplate TargetType="Button">
              <Border x:Name="b" CornerRadius="26" Background="#E8C989">
                <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" VerticalAlignment="Center">
                  <TextBlock x:Name="ico" FontFamily="Segoe MDL2 Assets" FontSize="14" Foreground="#1A1438" VerticalAlignment="Center" Margin="0,0,10,0" Text="{TemplateBinding Tag}"/>
                  <ContentPresenter VerticalAlignment="Center" TextElement.Foreground="#1A1438" TextElement.FontSize="16" TextElement.FontWeight="SemiBold"/>
                </StackPanel>
              </Border>
              <ControlTemplate.Triggers>
                <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#F3D9A4"/></Trigger>
                <Trigger Property="IsEnabled" Value="False"><Setter TargetName="b" Property="Background" Value="#4A4170"/>
                  <Setter TargetName="ico" Property="Foreground" Value="#B8B0D8"/></Trigger>
              </ControlTemplate.Triggers>
            </ControlTemplate>
          </Button.Template>
        </Button>

        <Border Style="{StaticResource Vidro}" Padding="20,14" Margin="0,22,0,0" VerticalAlignment="Center">
          <StackPanel>
            <StackPanel Orientation="Horizontal" HorizontalAlignment="Center">
              <TextBlock x:Name="TxtFps" FontSize="64" FontWeight="Bold" Foreground="#E8C989"/>
              <TextBlock Text=" FPS" FontSize="18" Foreground="#9A92C0" VerticalAlignment="Bottom" Margin="0,0,0,14"/>
            </StackPanel>
            <Slider x:Name="SlFps" Minimum="60" Maximum="360" TickFrequency="1" IsSnapToTickEnabled="True" SmallChange="1" LargeChange="10" Margin="0,2,0,14"/>
            <Grid Margin="6,0">
              <Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition/><ColumnDefinition/></Grid.ColumnDefinitions>
              <Rectangle Grid.ColumnSpan="3" Height="2" Fill="#3A3360" VerticalAlignment="Top" Margin="40,6,40,0"/>
              <Rectangle x:Name="Linha" Grid.ColumnSpan="3" Height="2" Fill="#E8C989" VerticalAlignment="Top" HorizontalAlignment="Left" Margin="40,6,0,0" Width="0"/>
              <StackPanel Grid.Column="0" HorizontalAlignment="Center">
                <Ellipse x:Name="P1" Width="14" Height="14"/><TextBlock Text="Abrir" FontSize="11" Foreground="#9A92C0" Margin="0,4,0,0" HorizontalAlignment="Center"/></StackPanel>
              <StackPanel Grid.Column="1" HorizontalAlignment="Center">
                <Ellipse x:Name="P2" Width="14" Height="14"/><TextBlock Text="Jogando" FontSize="11" Foreground="#9A92C0" Margin="0,4,0,0" HorizontalAlignment="Center"/></StackPanel>
              <StackPanel Grid.Column="2" HorizontalAlignment="Center">
                <Ellipse x:Name="P3" Width="14" Height="14"/><TextBlock Text="Fechar" FontSize="11" Foreground="#9A92C0" Margin="0,4,0,0" HorizontalAlignment="Center"/></StackPanel>
            </Grid>
            <TextBlock x:Name="TxtStatus" FontSize="12" Foreground="#B8B0D8" TextAlignment="Center" TextWrapping="Wrap" Margin="0,12,0,0"/>
          </StackPanel>
        </Border>
      </DockPanel>
    </Grid>
  </Border>
</Window>
'@

$win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$ui = @{}
$xaml.SelectNodes('//*[@*[local-name()="Name"]]') | ForEach-Object { $n = $_.GetAttribute('Name', 'http://schemas.microsoft.com/winfx/2006/xaml'); if ($n) { $ui[$n] = $win.FindName($n) } }

$conv = New-Object Windows.Media.BrushConverter
function B($c) { $conv.ConvertFromString($c) }

$png = Join-Path $src 'icone.png'
if (Test-Path $png) {
    $img = New-Object Windows.Media.Imaging.BitmapImage([Uri]$png)
    $ui.Arte.Source = New-Object Windows.Media.Imaging.CroppedBitmap($img, (New-Object Windows.Int32Rect(0, 0, 256, 205))); $ui.IconeMini.Source = $img; $win.Icon = $img
}

function Get-SAC { (Get-ItemProperty $chave).$nomeVal }
function Set-SAC([int]$v) {
    if ($env:GUF_PREVIEW) { return }
    Set-ItemProperty $chave $nomeVal $v -Type DWord
    cmd.exe /c "echo y| CiTool.exe -r >nul 2>&1" | Out-Null
}
function Jogo-Aberto { [bool](Get-Process GenshinImpact -ErrorAction SilentlyContinue) }
function Log($t) { Add-Content $logPath ("{0:dd/MM HH:mm}  {1}" -f (Get-Date), $t) -Encoding UTF8 }
function Mostrar-Hist {
    $l = @(Get-Content $logPath -Encoding UTF8 -Tail 4)
    $ui.TxtHist.Text = if ($l.Count) { $l -join "`n" } else { 'Nenhuma sessão ainda.' }
}
function Ler-Cfg { Get-Content $cfgPath -Raw | ConvertFrom-Json }
function Salvar-Fps([int]$v) {
    $t = Get-Content $cfgPath -Raw
    $t = $t -replace '"FPSTarget":\s*\d+', "`"FPSTarget`": $v"
    [IO.File]::WriteAllText($cfgPath, $t)
}

function Confirmar($titulo, $texto, $sim, $nao, [int]$icone = 0xE7FC) {
    [xml]$dx = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Width="340" SizeToContent="Height" WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        ResizeMode="NoResize" WindowStartupLocation="CenterOwner" ShowInTaskbar="False" FontFamily="Segoe UI">
  <Window.Resources>
    <ControlTemplate x:Key="Pilula" TargetType="Button">
      <Border x:Name="b" CornerRadius="20" Background="{TemplateBinding Background}" Height="40">
        <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
      </Border>
      <ControlTemplate.Triggers>
        <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Opacity" Value="0.85"/></Trigger>
      </ControlTemplate.Triggers>
    </ControlTemplate>
  </Window.Resources>
  <Border CornerRadius="18" Background="#1C1640" BorderBrush="#40FFFFFF" BorderThickness="1" Margin="12">
    <Border.Effect><DropShadowEffect BlurRadius="24" ShadowDepth="0" Opacity="0.6"/></Border.Effect>
    <StackPanel Margin="24,22,24,20">
      <StackPanel Orientation="Horizontal">
        <Border Width="34" Height="34" CornerRadius="17" Background="#3A3018" Margin="0,0,12,0">
          <TextBlock x:Name="Ico" FontFamily="Segoe MDL2 Assets" FontSize="15" Foreground="#E8C989" HorizontalAlignment="Center" VerticalAlignment="Center"/>
        </Border>
        <TextBlock x:Name="Tit" FontSize="17" FontWeight="SemiBold" Foreground="#E8C989" VerticalAlignment="Center"/>
      </StackPanel>
      <TextBlock x:Name="Txt" FontSize="13" Foreground="#C9C2E8" TextWrapping="Wrap" Margin="0,12,0,20" LineHeight="19"/>
      <Grid>
        <Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition Width="10"/><ColumnDefinition/></Grid.ColumnDefinitions>
        <Button x:Name="Nao" Template="{StaticResource Pilula}" Background="#26FFFFFF" Foreground="#E0DAF5" FontSize="13" Cursor="Hand" IsCancel="True"/>
        <Button x:Name="Sim" Grid.Column="2" Template="{StaticResource Pilula}" Background="#E8C989" Foreground="#1A1438" FontSize="13" FontWeight="SemiBold" Cursor="Hand" IsDefault="True"/>
      </Grid>
    </StackPanel>
  </Border>
</Window>
"@
    $d = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $dx))
    if ($win.IsVisible) { $d.Owner = $win } else { $d.WindowStartupLocation = 'CenterScreen'; $d.Topmost = $true }
    $d.FindName('Ico').Text = [string][char]$icone
    $d.FindName('Tit').Text = $titulo; $d.FindName('Txt').Text = $texto
    $d.FindName('Sim').Content = $sim; $d.FindName('Nao').Content = $nao
    $d.FindName('Sim').Add_Click({ $d.DialogResult = $true })
    $d.Add_MouseLeftButtonDown({ $d.DragMove() })
    [bool]$d.ShowDialog()
}

# ---------- Atualizacao do Genshin ----------
# Versao instalada: config.ini da pasta do jogo. Versao atual: API publica do launcher da HoYoverse.
$epicApp = '41869934302e4b8cafac2d3c0e7c293d'   # AppName do Genshin na Epic
function Versao-Local {
    $jogo = Split-Path -Parent (Ler-Cfg).GamePath
    $linha = Get-Content (Join-Path $jogo 'config.ini') | Where-Object { $_ -match '^game_version=' } | Select-Object -First 1
    if ($linha) { $linha.Split('=')[1].Trim() }
}
function Versao-Servidor {
    if ($env:GUF_REMOTA) { return $env:GUF_REMOTA }
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $url = 'https://sg-hyp-api.hoyoverse.com/hyp/hyp-connect/api/getGameBranches?launcher_id=VYTpXlbWo8&game_ids[]=gopR6Cufr3'
    $r = Invoke-RestMethod $url -TimeoutSec 6
    $r.data.game_branches[0].main.tag
}
# Devolve $true se pode seguir para o jogo.
function Checar-Atualizacao {
    $ui.TxtStatus.Foreground = B '#B8B0D8'; $ui.TxtStatus.Text = 'Verificando atualização...'
    $ui.BtnJogar.Content = 'Verificando...'
    $win.Dispatcher.Invoke([action]{}, 'Background')
    try { $local = Versao-Local; $nova = Versao-Servidor } catch { $nova = $null }
    if (-not $local -or -not $nova -or [version]$nova -le [version]$local) { return $true }
    $sim = Confirmar "Atualização $nova" "Você tem a $local. O Genshin só abre atualizado: a atualização é baixada no launcher da HoYoverse, pela Epic." 'Atualizar' 'Agora não' 0xE896
    $ui.BtnJogar.Content = "Jogar a $([int]$ui.SlFps.Value) FPS"
    if ($sim) {
        Start-Process "com.epicgames.launcher://apps/$($epicApp)?action=launch&silent=true"
        Log "Atualização $nova aberta no launcher"
        $ui.TxtStatus.Text = 'Termine a atualização no launcher e clique em Jogar.'; $ui.TxtStatus.Foreground = B '#E8C989'
        Mostrar-Hist
    } else {
        $ui.TxtStatus.Text = "Partida cancelada: o Genshin precisa da $nova."
    }
    return $false
}

# ---------- Bandeja do sistema ----------
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$tray = New-Object System.Windows.Forms.NotifyIcon
$tray.Text = 'Genshin Unlocker FPS'
$tray.Icon = if (Test-Path $unlocker) { [Drawing.Icon]::ExtractAssociatedIcon($unlocker) } else { [Drawing.SystemIcons]::Application }
$menu = New-Object System.Windows.Forms.ContextMenuStrip
$null = $menu.Items.Add('Abrir', $null, { Mostrar-Janela })
$null = $menu.Items.Add('Sair', $null, { $script:saindo = $true; $win.Close() })
$menu.Items[0].Font = New-Object Drawing.Font($menu.Items[0].Font, [Drawing.FontStyle]::Bold)
$tray.ContextMenuStrip = $menu
$tray.Add_MouseClick({ param($s, $e) if ($e.Button -eq 'Left') { Mostrar-Janela } })
$script:avisouBandeja = $false

function Mostrar-Janela {
    $tray.Visible = $false
    $win.Show(); $win.WindowState = 'Normal'; $win.Activate() | Out-Null
}
function Esconder-Janela {
    $win.Hide(); $tray.Visible = $true
    if (-not $script:avisouBandeja) {
        $tray.ShowBalloonTip(3000, 'Genshin Unlocker FPS', 'Continua rodando aqui na bandeja.', 'Info')
        $script:avisouBandeja = $true
    }
}
function Avisar($titulo, $texto, $tipo = 'Info') {
    if ($tray.Visible) { $tray.ShowBalloonTip(5000, $titulo, $texto, $tipo) }
}

$script:fase = 'parado'

function Etapas {
    $on = B '#E8C989'; $off = B '#3A3360'
    $n = switch ($script:fase) { 'esperando' {1} 'jogando' {2} 'fim' {3} default {0} }
    $ui.P1.Fill = if ($n -ge 1) { $on } else { $off }
    $ui.P2.Fill = if ($n -ge 2) { $on } else { $off }
    $ui.P3.Fill = if ($n -ge 3) { $on } else { $off }
    $ui.Linha.Width = @(0, 0, 130, 260)[$n]
}

function Atualizar {
    $sac = Get-SAC
    if ($sac -eq 0) {
        $ui.SeloSac.Background = B '#3D1F2B'; $ui.TxtSac.Text = 'Proteção desligada'
        $ui.TxtSac.Foreground = B '#FF8FA3'; $ui.IcoSac.Foreground = B '#FF8FA3'
    } else {
        $ui.SeloSac.Background = B '#1B3A2E'; $ui.TxtSac.Text = 'Proteção ligada'
        $ui.TxtSac.Foreground = B '#7FE0A8'; $ui.IcoSac.Foreground = B '#7FE0A8'
    }
    if (Jogo-Aberto) {
        $ui.SeloJogo.Background = B '#3A3018'; $ui.TxtJogo.Text = 'Genshin aberto'
        $ui.TxtJogo.Foreground = B '#E8C989'; $ui.IcoJogo.Foreground = B '#E8C989'
    } else {
        $ui.SeloJogo.Background = B '#26FFFFFF'; $ui.TxtJogo.Text = 'Genshin fechado'
        $ui.TxtJogo.Foreground = B '#C9C2E8'; $ui.IcoJogo.Foreground = B '#C9C2E8'
    }
    if ($script:fase -in 'parado', 'fim' -and $sac -eq 0) {
        $ui.BtnJogar.Content = 'Religar proteção'; $ui.BtnJogar.Tag = [string][char]0xEA18
        $ui.TxtStatus.Text = 'A proteção ficou desligada de uma vez anterior.'
    }
    Etapas
}

function Religar {
    Get-Process unlockfps_nc | Stop-Process -Force
    Set-SAC 1
    $script:fase = 'fim'
    $ui.BtnJogar.IsEnabled = $true; $ui.SlFps.IsEnabled = $true
    $ui.BtnJogar.Content = "Jogar a $([int]$ui.SlFps.Value) FPS"; $ui.BtnJogar.Tag = [string][char]0xE768
    if ((Get-SAC) -eq 1) {
        $ui.TxtStatus.Text = 'Jogo fechado. Proteção ligada de novo.'; $ui.TxtStatus.Foreground = B '#7FE0A8'
        Log "Sessão encerrada · proteção religada"
        Avisar 'Proteção religada' 'O Genshin fechou.'
    } else {
        $ui.TxtStatus.Text = 'A proteção não voltou! Religue em Segurança do Windows.'; $ui.TxtStatus.Foreground = B '#FF8FA3'
        Log "ATENÇÃO: proteção não religou"
        Avisar 'A proteção não voltou!' 'Religue em Segurança do Windows.' 'Error'
    }
    Mostrar-Hist; Atualizar
}

$ui.Barra.Add_MouseLeftButtonDown({ $win.DragMove() })
$ui.BtnMin.Add_Click({ Esconder-Janela })
$ui.BtnFechar.Add_Click({ $win.Close() })

$ui.SlFps.Add_ValueChanged({
    $v = [int]$ui.SlFps.Value
    $ui.TxtFps.Text = "$v"
    if ($ui.BtnJogar.Content -ne 'Religar proteção') { $ui.BtnJogar.Content = "Jogar a $v FPS" }
    if ($script:pronto) { Salvar-Fps $v }
})

$ui.BtnJogar.Add_Click({
    if ($ui.BtnJogar.Content -eq 'Religar proteção') { Religar; return }
    if ($script:fase -eq 'jogando') {
        if (-not (Confirmar 'Fechar o jogo?' 'O Genshin será fechado e a proteção do Windows volta a ficar ligada.' 'Fechar' 'Continuar jogando')) { return }
        $ui.BtnJogar.IsEnabled = $false; $ui.BtnJogar.Content = 'Fechando...'
        Get-Process GenshinImpact | Stop-Process -Force
        Start-Sleep -Milliseconds 800
        $ui.BtnJogar.Tag = [string][char]0xE768
        Religar; return
    }
    if (-not (Test-Path $unlocker)) {
        $ui.TxtStatus.Text = 'unlockfps_nc.exe não está na pasta src.'; $ui.TxtStatus.Foreground = B '#FF8FA3'; return
    }
    if (-not (Checar-Atualizacao)) { return }
    $ui.BtnJogar.IsEnabled = $false; $ui.SlFps.IsEnabled = $false
    $ui.BtnJogar.Content = 'Abrindo...'
    $ui.TxtStatus.Foreground = B '#B8B0D8'; $ui.TxtStatus.Text = 'Desligando a proteção...'
    Set-SAC 0
    Log "Sessão iniciada a $([int]$ui.SlFps.Value) FPS"
    Start-Process -FilePath $unlocker -WorkingDirectory $src
    $script:fase = 'esperando'
    $ui.TxtStatus.Text = 'Esperando o Genshin abrir...'
    Mostrar-Hist; Atualizar
})

$timer = New-Object Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromSeconds(3)
$timer.Add_Tick({
    $aberto = Jogo-Aberto
    if ($script:fase -eq 'esperando' -and $aberto) {
        $script:fase = 'jogando'
        $ui.BtnJogar.Content = 'Fechar o jogo'
        $ui.BtnJogar.Tag = [string][char]0xE8BB
        $ui.BtnJogar.IsEnabled = $true
        $ui.TxtStatus.Text = 'Bom jogo! A proteção volta quando o Genshin fechar.'
        $ui.TxtStatus.Foreground = B '#E8C989'
    }
    elseif ($script:fase -eq 'esperando' -and -not (Get-Process unlockfps_nc)) {
        Religar
        $ui.TxtStatus.Text = 'O Unlocker fechou antes do jogo. Proteção religada.'
    }
    elseif ($script:fase -eq 'jogando' -and -not $aberto) { $ui.BtnJogar.Tag = [string][char]0xE768; Religar }
    Atualizar
})

$win.Add_Closing({
    param($s, $e)
    if ($script:fase -in 'esperando', 'jogando') {
        if (-not (Confirmar 'Sair do app?' 'O jogo ainda está em uso. Se sair agora, a proteção é religada na hora.' 'Sair' 'Voltar')) { $e.Cancel = $true; $script:saindo = $false; return }
        Religar
    }
})
$win.Add_Closed({ $tray.Visible = $false; $tray.Dispose() })

$ui.SlFps.Value = [int](Ler-Cfg).FPSTarget
$ui.TxtFps.Text = "$([int]$ui.SlFps.Value)"
$ui.BtnJogar.Content = "Jogar a $([int]$ui.SlFps.Value) FPS"
$ui.TxtStatus.Text = 'Pronto para jogar.'
$script:pronto = $true
Mostrar-Hist; Atualizar
$timer.Start()
if ($env:GUF_SHOT) {
    $win.Add_ContentRendered({
        $rtb = New-Object Windows.Media.Imaging.RenderTargetBitmap(440, 650, 96, 96, ([Windows.Media.PixelFormats]::Pbgra32)); $rtb.Render($win)
        $enc = New-Object Windows.Media.Imaging.PngBitmapEncoder; $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($rtb))
        $fs = [IO.File]::Create($env:GUF_SHOT); $enc.Save($fs); $fs.Close(); $win.Close()
    })
}
# Application.Run em vez de ShowDialog: esconder a janela nao encerra o app.
$app = New-Object Windows.Application
$app.ShutdownMode = 'OnMainWindowClose'
[void]$app.Run($win)
