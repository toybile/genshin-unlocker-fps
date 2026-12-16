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
    <!-- Dica ao passar o mouse: cartao escuro que entra deslizando -->
    <Style TargetType="ToolTip">
      <Setter Property="HasDropShadow" Value="False"/>
      <Setter Property="Foreground" Value="#E6E0FA"/>
      <Setter Property="Placement" Value="Bottom"/>
      <Setter Property="VerticalOffset" Value="6"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ToolTip">
            <Border x:Name="c" CornerRadius="12" Background="#F21C1640" BorderBrush="#40FFFFFF" BorderThickness="1" Padding="14,11" Margin="8" MaxWidth="290" RenderTransformOrigin="0.2,0">
              <Border.RenderTransform><TranslateTransform/></Border.RenderTransform>
              <Border.Effect><DropShadowEffect BlurRadius="18" ShadowDepth="0" Opacity="0.55"/></Border.Effect>
              <ContentPresenter TextElement.Foreground="{TemplateBinding Foreground}" TextElement.FontSize="12" TextElement.FontFamily="Segoe UI"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsOpen" Value="True">
                <Trigger.EnterActions><BeginStoryboard><Storyboard>
                  <DoubleAnimation Storyboard.TargetName="c" Storyboard.TargetProperty="Opacity" From="0" To="1" Duration="0:0:0.18"/>
                  <DoubleAnimation Storyboard.TargetName="c" Storyboard.TargetProperty="(UIElement.RenderTransform).(TranslateTransform.Y)" From="-6" To="0" Duration="0:0:0.22">
                    <DoubleAnimation.EasingFunction><CubicEase EasingMode="EaseOut"/></DoubleAnimation.EasingFunction></DoubleAnimation>
                </Storyboard></BeginStoryboard></Trigger.EnterActions>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="BarraBtn" TargetType="Button">
      <Setter Property="Foreground" Value="#FFFFFF"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="ToolTipService.InitialShowDelay" Value="400"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" Background="#55140F2E" Margin="4,0,0,0" CornerRadius="8" Width="32" Height="28" RenderTransformOrigin="0.5,0.5">
              <Border.RenderTransform><ScaleTransform/></Border.RenderTransform>
              <Grid>
                <Border x:Name="luz" CornerRadius="8" Background="#33FFFFFF" Opacity="0"/>
                <Border x:Name="vermelho" CornerRadius="8" Background="#E0566B" Opacity="0"/>
                <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
              </Grid>
            </Border>
            <ControlTemplate.Triggers>
              <MultiTrigger>
                <MultiTrigger.Conditions><Condition Property="IsMouseOver" Value="True"/><Condition Property="Tag" Value="fechar"/></MultiTrigger.Conditions>
                <MultiTrigger.EnterActions><BeginStoryboard><Storyboard>
                  <DoubleAnimation Storyboard.TargetName="vermelho" Storyboard.TargetProperty="Opacity" To="1" Duration="0:0:0.15"/>
                </Storyboard></BeginStoryboard></MultiTrigger.EnterActions>
                <MultiTrigger.ExitActions><BeginStoryboard><Storyboard>
                  <DoubleAnimation Storyboard.TargetName="vermelho" Storyboard.TargetProperty="Opacity" To="0" Duration="0:0:0.25"/>
                </Storyboard></BeginStoryboard></MultiTrigger.ExitActions>
              </MultiTrigger>
              <Trigger Property="IsMouseOver" Value="True">
                <Trigger.EnterActions><BeginStoryboard><Storyboard>
                  <DoubleAnimation Storyboard.TargetName="luz" Storyboard.TargetProperty="Opacity" To="1" Duration="0:0:0.15"/>
                </Storyboard></BeginStoryboard></Trigger.EnterActions>
                <Trigger.ExitActions><BeginStoryboard><Storyboard>
                  <DoubleAnimation Storyboard.TargetName="luz" Storyboard.TargetProperty="Opacity" To="0" Duration="0:0:0.25"/>
                </Storyboard></BeginStoryboard></Trigger.ExitActions>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Trigger.EnterActions><BeginStoryboard><Storyboard>
                  <DoubleAnimation Storyboard.TargetName="b" Storyboard.TargetProperty="(UIElement.RenderTransform).(ScaleTransform.ScaleX)" To="0.86" Duration="0:0:0.07"/>
                  <DoubleAnimation Storyboard.TargetName="b" Storyboard.TargetProperty="(UIElement.RenderTransform).(ScaleTransform.ScaleY)" To="0.86" Duration="0:0:0.07"/>
                </Storyboard></BeginStoryboard></Trigger.EnterActions>
                <Trigger.ExitActions><BeginStoryboard><Storyboard>
                  <DoubleAnimation Storyboard.TargetName="b" Storyboard.TargetProperty="(UIElement.RenderTransform).(ScaleTransform.ScaleX)" To="1" Duration="0:0:0.2"/>
                  <DoubleAnimation Storyboard.TargetName="b" Storyboard.TargetProperty="(UIElement.RenderTransform).(ScaleTransform.ScaleY)" To="1" Duration="0:0:0.2"/>
                </Storyboard></BeginStoryboard></Trigger.ExitActions>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <!-- Botoes grandes (pilula): brilho e leve aumento no hover, afunda no clique -->
    <Style x:Key="Pilula" TargetType="Button">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Background" Value="#E8C989"/>
      <Setter Property="Foreground" Value="#1A1438"/>
      <Setter Property="BorderBrush" Value="Transparent"/>
      <Setter Property="FontSize" Value="16"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid>
              <Border x:Name="glow" CornerRadius="26" Background="{TemplateBinding Background}" Opacity="0" Margin="4">
                <Border.Effect><BlurEffect Radius="22"/></Border.Effect>
              </Border>
              <Border x:Name="b" CornerRadius="26" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="1" RenderTransformOrigin="0.5,0.5">
                <Border.RenderTransform><ScaleTransform/></Border.RenderTransform>
                <Grid>
                  <Border x:Name="luz" CornerRadius="26" Background="#FFFFFF" Opacity="0"/>
                  <Border x:Name="off" CornerRadius="26" Background="#4A4170" Opacity="0"/>
                  <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" VerticalAlignment="Center">
                    <TextBlock x:Name="ico" FontFamily="Segoe MDL2 Assets" FontSize="14" Foreground="{TemplateBinding Foreground}" VerticalAlignment="Center" Margin="0,0,10,0" Text="{TemplateBinding Tag}"/>
                    <ContentPresenter x:Name="cp" VerticalAlignment="Center"/>
                  </StackPanel>
                </Grid>
              </Border>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="Tag" Value="{x:Null}"><Setter TargetName="ico" Property="Visibility" Value="Collapsed"/></Trigger>
              <Trigger Property="IsMouseOver" Value="True">
                <Trigger.EnterActions><BeginStoryboard><Storyboard>
                  <DoubleAnimation Storyboard.TargetName="glow" Storyboard.TargetProperty="Opacity" To="0.6" Duration="0:0:0.2"/>
                  <DoubleAnimation Storyboard.TargetName="luz" Storyboard.TargetProperty="Opacity" To="0.14" Duration="0:0:0.2"/>
                  <DoubleAnimation Storyboard.TargetName="b" Storyboard.TargetProperty="(UIElement.RenderTransform).(ScaleTransform.ScaleX)" To="1.025" Duration="0:0:0.2"/>
                  <DoubleAnimation Storyboard.TargetName="b" Storyboard.TargetProperty="(UIElement.RenderTransform).(ScaleTransform.ScaleY)" To="1.025" Duration="0:0:0.2"/>
                </Storyboard></BeginStoryboard></Trigger.EnterActions>
                <Trigger.ExitActions><BeginStoryboard><Storyboard>
                  <DoubleAnimation Storyboard.TargetName="glow" Storyboard.TargetProperty="Opacity" To="0" Duration="0:0:0.3"/>
                  <DoubleAnimation Storyboard.TargetName="luz" Storyboard.TargetProperty="Opacity" To="0" Duration="0:0:0.3"/>
                  <DoubleAnimation Storyboard.TargetName="b" Storyboard.TargetProperty="(UIElement.RenderTransform).(ScaleTransform.ScaleX)" To="1" Duration="0:0:0.3"/>
                  <DoubleAnimation Storyboard.TargetName="b" Storyboard.TargetProperty="(UIElement.RenderTransform).(ScaleTransform.ScaleY)" To="1" Duration="0:0:0.3"/>
                </Storyboard></BeginStoryboard></Trigger.ExitActions>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Trigger.EnterActions><BeginStoryboard><Storyboard>
                  <DoubleAnimation Storyboard.TargetName="b" Storyboard.TargetProperty="(UIElement.RenderTransform).(ScaleTransform.ScaleX)" To="0.95" Duration="0:0:0.08"/>
                  <DoubleAnimation Storyboard.TargetName="b" Storyboard.TargetProperty="(UIElement.RenderTransform).(ScaleTransform.ScaleY)" To="0.95" Duration="0:0:0.08"/>
                  <DoubleAnimation Storyboard.TargetName="luz" Storyboard.TargetProperty="Opacity" To="0.3" Duration="0:0:0.08"/>
                </Storyboard></BeginStoryboard></Trigger.EnterActions>
                <Trigger.ExitActions><BeginStoryboard><Storyboard>
                  <DoubleAnimation Storyboard.TargetName="b" Storyboard.TargetProperty="(UIElement.RenderTransform).(ScaleTransform.ScaleX)" To="1.025" Duration="0:0:0.22">
                    <DoubleAnimation.EasingFunction><BackEase EasingMode="EaseOut" Amplitude="0.6"/></DoubleAnimation.EasingFunction></DoubleAnimation>
                  <DoubleAnimation Storyboard.TargetName="b" Storyboard.TargetProperty="(UIElement.RenderTransform).(ScaleTransform.ScaleY)" To="1.025" Duration="0:0:0.22">
                    <DoubleAnimation.EasingFunction><BackEase EasingMode="EaseOut" Amplitude="0.6"/></DoubleAnimation.EasingFunction></DoubleAnimation>
                  <DoubleAnimation Storyboard.TargetName="luz" Storyboard.TargetProperty="Opacity" To="0.14" Duration="0:0:0.2"/>
                </Storyboard></BeginStoryboard></Trigger.ExitActions>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="off" Property="Opacity" Value="1"/>
                <Setter TargetName="ico" Property="Foreground" Value="#B8B0D8"/>
                <Setter TargetName="cp" Property="TextElement.Foreground" Value="#B8B0D8"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <!-- Selos do topo: sobem um pouco e ganham borda no hover -->
    <Style x:Key="Selo" TargetType="Border">
      <Setter Property="CornerRadius" Value="11"/>
      <Setter Property="Padding" Value="10,3"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="BorderBrush" Value="Transparent"/>
      <Setter Property="Cursor" Value="Help"/>
      <Setter Property="RenderTransformOrigin" Value="0.5,0.5"/>
      <Setter Property="RenderTransform"><Setter.Value><TranslateTransform/></Setter.Value></Setter>
      <Setter Property="ToolTipService.InitialShowDelay" Value="150"/>
      <Setter Property="ToolTipService.ShowDuration" Value="20000"/>
      <Style.Triggers>
        <Trigger Property="IsMouseOver" Value="True">
          <Setter Property="BorderBrush" Value="#55FFFFFF"/>
          <Trigger.EnterActions><BeginStoryboard><Storyboard>
            <DoubleAnimation Storyboard.TargetProperty="(UIElement.RenderTransform).(TranslateTransform.Y)" To="-2" Duration="0:0:0.15"/>
          </Storyboard></BeginStoryboard></Trigger.EnterActions>
          <Trigger.ExitActions><BeginStoryboard><Storyboard>
            <DoubleAnimation Storyboard.TargetProperty="(UIElement.RenderTransform).(TranslateTransform.Y)" To="0" Duration="0:0:0.2"/>
          </Storyboard></BeginStoryboard></Trigger.ExitActions>
        </Trigger>
      </Style.Triggers>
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
                    <Thumb.Template><ControlTemplate TargetType="Thumb">
                      <Grid>
                        <Ellipse x:Name="aura" Fill="#E8C989" Opacity="0" Margin="-7" RenderTransformOrigin="0.5,0.5"/>
                        <Ellipse x:Name="bola" Fill="#FFF6E4" Stroke="#E8C989" StrokeThickness="3" RenderTransformOrigin="0.5,0.5">
                          <Ellipse.RenderTransform><ScaleTransform/></Ellipse.RenderTransform>
                        </Ellipse>
                      </Grid>
                      <ControlTemplate.Triggers>
                        <Trigger Property="IsMouseOver" Value="True">
                          <Trigger.EnterActions><BeginStoryboard><Storyboard>
                            <DoubleAnimation Storyboard.TargetName="bola" Storyboard.TargetProperty="(UIElement.RenderTransform).(ScaleTransform.ScaleX)" To="1.2" Duration="0:0:0.15"/>
                            <DoubleAnimation Storyboard.TargetName="bola" Storyboard.TargetProperty="(UIElement.RenderTransform).(ScaleTransform.ScaleY)" To="1.2" Duration="0:0:0.15"/>
                            <DoubleAnimation Storyboard.TargetName="aura" Storyboard.TargetProperty="Opacity" To="0.22" Duration="0:0:0.15"/>
                          </Storyboard></BeginStoryboard></Trigger.EnterActions>
                          <Trigger.ExitActions><BeginStoryboard><Storyboard>
                            <DoubleAnimation Storyboard.TargetName="bola" Storyboard.TargetProperty="(UIElement.RenderTransform).(ScaleTransform.ScaleX)" To="1" Duration="0:0:0.25"/>
                            <DoubleAnimation Storyboard.TargetName="bola" Storyboard.TargetProperty="(UIElement.RenderTransform).(ScaleTransform.ScaleY)" To="1" Duration="0:0:0.25"/>
                            <DoubleAnimation Storyboard.TargetName="aura" Storyboard.TargetProperty="Opacity" To="0" Duration="0:0:0.25"/>
                          </Storyboard></BeginStoryboard></Trigger.ExitActions>
                        </Trigger>
                        <Trigger Property="IsDragging" Value="True">
                          <Trigger.EnterActions><BeginStoryboard><Storyboard>
                            <DoubleAnimation Storyboard.TargetName="aura" Storyboard.TargetProperty="Opacity" To="0.4" Duration="0:0:0.1"/>
                          </Storyboard></BeginStoryboard></Trigger.EnterActions>
                          <Trigger.ExitActions><BeginStoryboard><Storyboard>
                            <DoubleAnimation Storyboard.TargetName="aura" Storyboard.TargetProperty="Opacity" To="0.22" Duration="0:0:0.2"/>
                          </Storyboard></BeginStoryboard></Trigger.ExitActions>
                        </Trigger>
                      </ControlTemplate.Triggers>
                    </ControlTemplate></Thumb.Template>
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
            <Button x:Name="BtnMin" Style="{StaticResource BarraBtn}" FontFamily="Segoe MDL2 Assets" FontSize="10" Content="&#xE921;" ToolTip="Hide to the system tray"/>
            <Button x:Name="BtnFechar" Style="{StaticResource BarraBtn}" FontFamily="Segoe MDL2 Assets" FontSize="10" Content="&#xE8BB;" Tag="fechar" ToolTip="Exit"/>
          </StackPanel>
        </Grid>

        <StackPanel DockPanel.Dock="Top" Margin="0,26,0,0">
          <TextBlock Text="Genshin" FontSize="30" FontWeight="SemiBold" Foreground="#E8C989"/>
          <TextBlock Text="Unlocker FPS" FontSize="30" FontWeight="Light" Margin="0,-8,0,0"/>
          <StackPanel Orientation="Horizontal" Margin="0,14,0,0">
            <Border x:Name="SeloSac" Style="{StaticResource Selo}" Margin="0,0,8,0">
              <Border.ToolTip>
                <ToolTip>
                  <StackPanel>
                    <StackPanel Orientation="Horizontal">
                      <TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xEA18;" FontSize="13" Foreground="#E8C989" VerticalAlignment="Center" Margin="0,0,8,0"/>
                      <TextBlock Text="Smart App Control" FontSize="14" FontWeight="SemiBold" Foreground="#FFF6E4"/>
                    </StackPanel>
                    <TextBlock x:Name="TipSacEstado" FontWeight="SemiBold" Margin="0,8,0,0"/>
                    <TextBlock x:Name="TipSacTxt" TextWrapping="Wrap" Margin="0,4,0,0" LineHeight="17"/>
                    <Border Height="1" Background="#26FFFFFF" Margin="0,10,0,8"/>
                    <TextBlock TextWrapping="Wrap" Foreground="#9A92C0" FontSize="11" LineHeight="16"
                               Text="Windows Security › App &amp; browser control › Smart App Control"/>
                    <TextBlock x:Name="TipSacReg" Foreground="#7A72A0" FontSize="11" FontFamily="Consolas" Margin="0,2,0,0"/>
                  </StackPanel>
                </ToolTip>
              </Border.ToolTip>
              <StackPanel Orientation="Horizontal">
                <TextBlock x:Name="IcoSac" FontFamily="Segoe MDL2 Assets" FontSize="11" VerticalAlignment="Center" Margin="0,0,6,0" Text="&#xEA18;"/>
                <TextBlock x:Name="TxtSac" FontSize="12" FontWeight="SemiBold"/>
              </StackPanel>
            </Border>
            <Border x:Name="SeloJogo" Style="{StaticResource Selo}">
              <Border.ToolTip>
                <ToolTip>
                  <StackPanel>
                    <StackPanel Orientation="Horizontal">
                      <TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xE7FC;" FontSize="13" Foreground="#E8C989" VerticalAlignment="Center" Margin="0,0,8,0"/>
                      <TextBlock Text="Genshin Impact" FontSize="14" FontWeight="SemiBold" Foreground="#FFF6E4"/>
                    </StackPanel>
                    <TextBlock x:Name="TipJogoEstado" FontWeight="SemiBold" Margin="0,8,0,0"/>
                    <TextBlock x:Name="TipJogoTxt" TextWrapping="Wrap" Margin="0,4,0,0" LineHeight="17"/>
                  </StackPanel>
                </ToolTip>
              </Border.ToolTip>
              <StackPanel Orientation="Horizontal">
                <TextBlock x:Name="IcoJogo" FontFamily="Segoe MDL2 Assets" FontSize="11" VerticalAlignment="Center" Margin="0,0,6,0" Text="&#xE7FC;"/>
                <TextBlock x:Name="TxtJogo" FontSize="12" FontWeight="SemiBold"/>
              </StackPanel>
            </Border>
          </StackPanel>
        </StackPanel>

        <Border DockPanel.Dock="Bottom" Style="{StaticResource Vidro}" Margin="0,14,0,0">
          <StackPanel>
            <Button x:Name="BtnHist" Cursor="Hand" ToolTip="Show or hide recent sessions" ToolTipService.InitialShowDelay="700">
              <Button.Template>
                <ControlTemplate TargetType="Button">
                  <Border x:Name="h" CornerRadius="16" Background="#00FFFFFF" Padding="16,10">
                    <Grid>
                      <StackPanel Orientation="Horizontal">
                        <TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xE81C;" FontSize="11" Foreground="#9A92C0" VerticalAlignment="Center" Margin="0,0,8,0"/>
                        <TextBlock Text="Recent sessions" FontSize="11" Foreground="#C9C2E8" VerticalAlignment="Center"/>
                        <TextBlock x:Name="TxtHistResumo" Text="{TemplateBinding Tag}" FontSize="11" Foreground="#7A72A0" VerticalAlignment="Center" Margin="10,0,0,0"/>
                      </StackPanel>
                      <TextBlock x:Name="seta" FontFamily="Segoe MDL2 Assets" Text="&#xE70D;" FontSize="10" Foreground="#C9C2E8" HorizontalAlignment="Right" VerticalAlignment="Center"
                                 RenderTransformOrigin="0.5,0.5"/>
                    </Grid>
                  </Border>
                  <ControlTemplate.Triggers>
                    <Trigger Property="IsMouseOver" Value="True">
                      <Trigger.EnterActions><BeginStoryboard><Storyboard>
                        <ColorAnimation Storyboard.TargetName="h" Storyboard.TargetProperty="(Border.Background).(SolidColorBrush.Color)" To="#14FFFFFF" Duration="0:0:0.15"/>
                      </Storyboard></BeginStoryboard></Trigger.EnterActions>
                      <Trigger.ExitActions><BeginStoryboard><Storyboard>
                        <ColorAnimation Storyboard.TargetName="h" Storyboard.TargetProperty="(Border.Background).(SolidColorBrush.Color)" To="#00FFFFFF" Duration="0:0:0.25"/>
                      </Storyboard></BeginStoryboard></Trigger.ExitActions>
                    </Trigger>
                  </ControlTemplate.Triggers>
                </ControlTemplate>
              </Button.Template>
            </Button>
            <Border x:Name="HistCorpo" Height="0" ClipToBounds="True" Opacity="0">
              <TextBlock x:Name="TxtHist" FontFamily="Consolas" FontSize="11" Foreground="#C9C2E8" LineHeight="17" Margin="16,0,16,10" VerticalAlignment="Top"/>
            </Border>
          </StackPanel>
        </Border>

        <Grid DockPanel.Dock="Bottom" Margin="0,16,0,0">
        <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition/></Grid.ColumnDefinitions>
        <Button x:Name="BtnSec" Style="{StaticResource Pilula}" Width="132" Height="52" Margin="0,0,10,0" Visibility="Collapsed"
                Background="#26FFFFFF" BorderBrush="#33FFFFFF" Foreground="#E0DAF5" FontSize="15" FontWeight="Normal"/>
        <Button x:Name="BtnJogar" Style="{StaticResource Pilula}" Grid.Column="1" Height="52" Tag="&#xE768;"/>
        </Grid>

        <Border Style="{StaticResource Vidro}" Padding="20,14" Margin="0,22,0,0" VerticalAlignment="Center">
          <Grid>
          <StackPanel x:Name="TelaChecando" Visibility="Hidden" VerticalAlignment="Center">
            <Grid Width="58" Height="58">
              <Ellipse Stroke="#3A3360" StrokeThickness="5"/>
              <Ellipse x:Name="Arco" Stroke="#E8C989" StrokeThickness="5" StrokeDashArray="8 26" StrokeDashCap="Round" RenderTransformOrigin="0.5,0.5"/>
            </Grid>
            <TextBlock Text="Checking for updates" FontSize="19" FontWeight="SemiBold" Foreground="#E8C989" HorizontalAlignment="Center" Margin="0,16,0,0"/>
            <TextBlock x:Name="TxtChecando" FontSize="12" Foreground="#9A92C0" HorizontalAlignment="Center" Margin="0,4,0,0"/>
          </StackPanel>

          <StackPanel x:Name="TelaAtualizar" Visibility="Hidden" VerticalAlignment="Center">
            <Border Width="46" Height="46" CornerRadius="23" Background="#3A3018">
              <TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xE896;" FontSize="19" Foreground="#E8C989" HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <TextBlock Text="Update available" FontSize="19" FontWeight="SemiBold" Foreground="#E8C989" HorizontalAlignment="Center" Margin="0,10,0,0"/>
            <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,6,0,0">
              <TextBlock x:Name="TxtVerAtual" FontSize="30" FontWeight="SemiBold" Foreground="#9A92C0"/>
              <TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xE72A;" FontSize="16" Foreground="#9A92C0" VerticalAlignment="Center" Margin="14,4,14,0"/>
              <TextBlock x:Name="TxtVerNova" FontSize="30" FontWeight="Bold" Foreground="#FFF6E4"/>
            </StackPanel>
            <TextBlock FontSize="12" Foreground="#B8B0D8" TextWrapping="Wrap" TextAlignment="Center" Margin="0,8,0,0" LineHeight="17"
                       Text="Genshin only launches when it is up to date. The download runs in the HoYoverse launcher, with protection kept on."/>
          </StackPanel>

          <StackPanel x:Name="TelaBaixando" Visibility="Hidden" VerticalAlignment="Center">
            <Border Width="46" Height="46" CornerRadius="23" Background="#2A2350">
              <TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xE896;" FontSize="19" Foreground="#C9C2E8" HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <TextBlock Text="Updating in the launcher" FontSize="19" FontWeight="SemiBold" Foreground="#E8C989" HorizontalAlignment="Center" Margin="0,10,0,0"/>
            <Grid Height="6" Margin="10,16,10,0" ClipToBounds="True">
              <Border CornerRadius="3" Background="#3A3360"/>
              <Border x:Name="Faixa" Width="110" CornerRadius="3" Background="#E8C989" HorizontalAlignment="Left"/>
            </Grid>
            <TextBlock x:Name="TxtBaixando" FontSize="12" Foreground="#B8B0D8" TextWrapping="Wrap" TextAlignment="Center" Margin="0,14,0,0" LineHeight="17"/>
            <TextBlock x:Name="TxtConferido" FontSize="11" Foreground="#7A72A0" HorizontalAlignment="Center" Margin="0,6,0,0"/>
          </StackPanel>

          <StackPanel x:Name="TelaPronto" Visibility="Hidden" VerticalAlignment="Center">
            <Grid Width="76" Height="76">
              <Ellipse x:Name="Halo" Fill="#7FE0A8" Opacity="0.22" RenderTransformOrigin="0.5,0.5"/>
              <Border Width="54" Height="54" CornerRadius="27" Background="#1B3A2E">
                <TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xE73E;" FontSize="22" Foreground="#7FE0A8" HorizontalAlignment="Center" VerticalAlignment="Center"/>
              </Border>
            </Grid>
            <TextBlock Text="Genshin updated!" FontSize="21" FontWeight="SemiBold" Foreground="#7FE0A8" HorizontalAlignment="Center" Margin="0,10,0,0"/>
            <TextBlock x:Name="TxtPronto" FontSize="13" Foreground="#C9C2E8" HorizontalAlignment="Center" Margin="0,4,0,0"/>
          </StackPanel>

          <StackPanel x:Name="TelaFps">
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
                <Ellipse x:Name="P1" Width="14" Height="14"/><TextBlock Text="Launch" FontSize="11" Foreground="#9A92C0" Margin="0,4,0,0" HorizontalAlignment="Center"/></StackPanel>
              <StackPanel Grid.Column="1" HorizontalAlignment="Center">
                <Ellipse x:Name="P2" Width="14" Height="14"/><TextBlock Text="Playing" FontSize="11" Foreground="#9A92C0" Margin="0,4,0,0" HorizontalAlignment="Center"/></StackPanel>
              <StackPanel Grid.Column="2" HorizontalAlignment="Center">
                <Ellipse x:Name="P3" Width="14" Height="14"/><TextBlock Text="Close" FontSize="11" Foreground="#9A92C0" Margin="0,4,0,0" HorizontalAlignment="Center"/></StackPanel>
            </Grid>
            <TextBlock x:Name="TxtStatus" FontSize="12" Foreground="#B8B0D8" TextAlignment="Center" TextWrapping="Wrap" Margin="0,12,0,0"/>
          </StackPanel>
          </Grid>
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
    $ui.Arte.Source = New-Object Windows.Media.Imaging.CroppedBitmap($img, (New-Object Windows.Int32Rect(0, 0, 256, 205)))
}
# Icone proprio do app (raio dourado), diferente do da Paimon usado pelo Unlocker
$appPng = Join-Path $src 'app.png'
if (Test-Path $appPng) { $logo = New-Object Windows.Media.Imaging.BitmapImage([Uri]$appPng); $ui.IconeMini.Source = $logo; $win.Icon = $logo }
$win.TaskbarItemInfo = New-Object Windows.Shell.TaskbarItemInfo
$bolinha = New-Object Windows.Media.DrawingImage (New-Object Windows.Media.GeometryDrawing((B '#6EDC96'), (New-Object Windows.Media.Pen((B '#1C1440'), 2)), (New-Object Windows.Media.EllipseGeometry((New-Object Windows.Point(8, 8)), 7, 7))))

function Get-SAC { if ($env:GUF_SAC) { return [int]$env:GUF_SAC }; (Get-ItemProperty $chave).$nomeVal }   # GUF_SAC / GUF_JOGO: fotos do README
function Set-SAC([int]$v) {
    if ($env:GUF_PREVIEW) { return }
    Set-ItemProperty $chave $nomeVal $v -Type DWord
    cmd.exe /c "echo y| CiTool.exe -r >nul 2>&1" | Out-Null
}
function Jogo-Aberto { if ($env:GUF_JOGO) { return $env:GUF_JOGO -eq '1' }; [bool](Get-Process GenshinImpact -ErrorAction SilentlyContinue) }
function Log($t) { Add-Content $logPath ("{0:dd/MM HH:mm}  {1}" -f (Get-Date), $t) -Encoding UTF8 }
function Mostrar-Hist {
    # entradas antigas foram gravadas em portugues
    $l = @(Get-Content $logPath -Encoding UTF8 -Tail 4 | ForEach-Object {
        $_ -replace 'Sessão iniciada a', 'Session started at' -replace 'Sessão encerrada · proteção religada', 'Session ended · protection back on' `
           -replace 'ATENÇÃO: proteção não religou', 'WARNING: protection did not turn back on' `
           -replace 'Atualização (\S+) aberta no launcher', 'Update $1 opened in the launcher' -replace 'Genshin atualizado para', 'Genshin updated to' })
    $ui.TxtHist.Text = if ($l.Count) { $l -join "`n" } else { 'No sessions yet.' }
    $ui.BtnHist.Tag = if ($l.Count) { '· last ' + $l[-1].Substring(0, 11) } else { '' }
    if ($script:histPronto -and $script:histAberto) { Alternar-Hist $true }
}

# ---------- Ultimas sessoes (recolhivel) ----------
$estadoPath = Join-Path $src 'ui_estado.txt'       # lembra se o historico estava aberto
$script:histAberto = (Get-Content $estadoPath -ErrorAction SilentlyContinue) -eq 'hist=aberto'
if ($env:GUF_HIST) { $script:histAberto = $env:GUF_HIST -eq '1' }   # fotos do README
function Seta-Hist { $ui.BtnHist.ApplyTemplate() | Out-Null; $ui.BtnHist.Template.FindName('seta', $ui.BtnHist) }
function Alternar-Hist([bool]$aberto, [bool]$animar = $true) {
    $script:histAberto = $aberto
    $ui.TxtHist.Measure([Windows.Size]::new(396, [double]::PositiveInfinity))
    $alvo = if ($aberto) { $ui.TxtHist.DesiredSize.Height } else { 0 }
    $seg = if ($animar) { 0.3 } else { 0.001 }
    if ($env:GUF_SHOT) { $ui.HistCorpo.Height = $alvo; $ui.HistCorpo.Opacity = [double]$aberto; (Seta-Hist).RenderTransform = New-Object Windows.Media.RotateTransform($(if ($aberto) { 180 } else { 0 })); return }
    Animar $ui.HistCorpo ([Windows.FrameworkElement]::HeightProperty) $ui.HistCorpo.ActualHeight $alvo $seg
    Animar $ui.HistCorpo ([Windows.UIElement]::OpacityProperty) $ui.HistCorpo.Opacity ([double]$aberto) $seg
    $seta = Seta-Hist
    if (-not ($seta.RenderTransform -is [Windows.Media.RotateTransform])) { $seta.RenderTransform = New-Object Windows.Media.RotateTransform }
    Animar $seta.RenderTransform ([Windows.Media.RotateTransform]::AngleProperty) $seta.RenderTransform.Angle $(if ($aberto) { 180 } else { 0 }) $seg
    Set-Content $estadoPath ('hist=' + $(if ($aberto) { 'aberto' } else { 'fechado' }))
}

# Pulo rapido de um elemento (feedback quando algo muda)
function Pulsar($el, [double]$de = 1.12) {
    if (-not $el -or $env:GUF_SHOT) { return }
    $el.RenderTransformOrigin = New-Object Windows.Point(0.5, 0.5)
    if (-not ($el.RenderTransform -is [Windows.Media.ScaleTransform])) { $el.RenderTransform = New-Object Windows.Media.ScaleTransform }
    foreach ($eixo in [Windows.Media.ScaleTransform]::ScaleXProperty, [Windows.Media.ScaleTransform]::ScaleYProperty) {
        $an = New-Object Windows.Media.Animation.DoubleAnimation($de, 1, (New-Object Windows.Duration([TimeSpan]::FromSeconds(0.35))))
        $an.EasingFunction = New-Object Windows.Media.Animation.ElasticEase -Property @{ Oscillations = 1; Springiness = 5 }
        $el.RenderTransform.BeginAnimation($eixo, $an)
    }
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
    if ($env:GUF_DLG_SHOT) {
        $d.Add_ContentRendered({
            $r = New-Object Windows.Media.Imaging.RenderTargetBitmap([int]$d.ActualWidth, [int]$d.ActualHeight, 96, 96, ([Windows.Media.PixelFormats]::Pbgra32)); $r.Render($d)
            $en = New-Object Windows.Media.Imaging.PngBitmapEncoder; $en.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($r))
            $s = [IO.File]::Create($env:GUF_DLG_SHOT); $en.Save($s); $s.Close(); $d.Close()
        })
    }
    # entra com zoom suave
    $d.Content.RenderTransformOrigin = New-Object Windows.Point(0.5, 0.5)
    $d.Content.RenderTransform = New-Object Windows.Media.ScaleTransform(0.92, 0.92)
    if (-not $env:GUF_DLG_SHOT) { $d.Add_Loaded({
        $e = New-Object Windows.Media.Animation.BackEase -Property @{ EasingMode = 'EaseOut'; Amplitude = 0.4 }
        foreach ($eixo in [Windows.Media.ScaleTransform]::ScaleXProperty, [Windows.Media.ScaleTransform]::ScaleYProperty) {
            $an = New-Object Windows.Media.Animation.DoubleAnimation(0.92, 1, (New-Object Windows.Duration([TimeSpan]::FromSeconds(0.25)))); $an.EasingFunction = $e
            $d.Content.RenderTransform.BeginAnimation($eixo, $an)
        }
        $f = New-Object Windows.Media.Animation.DoubleAnimation(0, 1, (New-Object Windows.Duration([TimeSpan]::FromSeconds(0.18))))
        $d.BeginAnimation([Windows.UIElement]::OpacityProperty, $f)
    }) } else { $d.Content.RenderTransform = $null }
    [bool]$d.ShowDialog()
}

# ---------- Atualizacao do Genshin ----------
# Versao instalada: config.ini da pasta do jogo. Versao atual: API publica do launcher da HoYoverse.
$epicApp = '41869934302e4b8cafac2d3c0e7c293d'   # AppName do Genshin na Epic
$urlVersao = 'https://sg-hyp-api.hoyoverse.com/hyp/hyp-connect/api/getGameBranches?launcher_id=VYTpXlbWo8&game_ids[]=gopR6Cufr3'
function Versao-Local {
    if ($env:GUF_LOCAL_ARQ) { return (Get-Content $env:GUF_LOCAL_ARQ -Raw).Trim() }   # testes
    $jogo = Split-Path -Parent (Ler-Cfg).GamePath
    $linha = Get-Content (Join-Path $jogo 'config.ini') | Where-Object { $_ -match '^game_version=' } | Select-Object -First 1
    if ($linha) { $linha.Split('=')[1].Trim() }
}
function Mais-Nova($a, $b) { try { [version]$a -gt [version]$b } catch { $false } }

# ---------- Telas ----------
# inicio (FPS e etapas do jogo) > checando > atualizar > baixando > pronto
$script:tela = 'inicio'
$telas = @{ inicio = 'TelaFps'; checando = 'TelaChecando'; atualizar = 'TelaAtualizar'; baixando = 'TelaBaixando'; pronto = 'TelaPronto' }
function Animar($alvo, $prop, $de, $ate, [double]$seg, [bool]$sempre = $false, [bool]$volta = $false) {
    $an = New-Object Windows.Media.Animation.DoubleAnimation($de, $ate, (New-Object Windows.Duration([TimeSpan]::FromSeconds($seg))))
    if ($sempre) { $an.RepeatBehavior = [Windows.Media.Animation.RepeatBehavior]::Forever } else { $an.EasingFunction = New-Object Windows.Media.Animation.CubicEase }
    $an.AutoReverse = $volta
    $alvo.BeginAnimation($prop, $an)
}
$ui.Arco.RenderTransform = New-Object Windows.Media.RotateTransform
$ui.Faixa.RenderTransform = New-Object Windows.Media.TranslateTransform
$ui.Halo.RenderTransform = New-Object Windows.Media.ScaleTransform
foreach ($n in $telas.Values) { $ui[$n].RenderTransform = New-Object Windows.Media.TranslateTransform }

function Ir($t) {
    $script:tela = $t
    foreach ($n in $telas.Values) { $ui[$n].Visibility = 'Hidden' }
    $p = $ui[$telas[$t]]; $p.Visibility = 'Visible'
    if (-not $env:GUF_SHOT) {
        Animar $p ([Windows.UIElement]::OpacityProperty) 0 1 0.25
        Animar $p.RenderTransform ([Windows.Media.TranslateTransform]::YProperty) 12 0 0.3
    }
    $ui.SlFps.IsEnabled = ($t -eq 'inicio')
    $ui.BtnJogar.IsEnabled = ($t -ne 'checando')
    $sec = @{ atualizar = 'Not now'; baixando = 'Cancel'; pronto = 'Later' }[$t]
    if ($sec) { $ui.BtnSec.Content = $sec; $ui.BtnSec.Visibility = 'Visible' } else { $ui.BtnSec.Visibility = 'Collapsed' }
    switch ($t) {
        'inicio'    { $ui.BtnJogar.Content = "Play at $([int]$ui.SlFps.Value) FPS"; $ui.BtnJogar.Tag = [string][char]0xE768 }
        'checando'  { $ui.BtnJogar.Content = 'Checking...'; $ui.BtnJogar.Tag = [string][char]0xE721 }
        'atualizar' { $ui.BtnJogar.Content = 'Update'; $ui.BtnJogar.Tag = [string][char]0xE896 }
        'baixando'  { $ui.BtnJogar.Content = 'Notify me when done'; $ui.BtnJogar.Tag = [string][char]0xEA8F }
        'pronto'    { $ui.BtnJogar.Content = 'Play now'; $ui.BtnJogar.Tag = [string][char]0xE768 }
    }
    # animacoes que so rodam na tela delas
    if ($t -eq 'checando') { Animar $ui.Arco.RenderTransform ([Windows.Media.RotateTransform]::AngleProperty) 0 360 0.9 $true }
    else { $ui.Arco.RenderTransform.BeginAnimation([Windows.Media.RotateTransform]::AngleProperty, $null) }
    if ($t -eq 'baixando') { Animar $ui.Faixa.RenderTransform ([Windows.Media.TranslateTransform]::XProperty) -110 360 1.6 $true }
    else { $ui.Faixa.RenderTransform.BeginAnimation([Windows.Media.TranslateTransform]::XProperty, $null) }
    if ($t -eq 'pronto') {
        foreach ($eixo in [Windows.Media.ScaleTransform]::ScaleXProperty, [Windows.Media.ScaleTransform]::ScaleYProperty) { Animar $ui.Halo.RenderTransform $eixo 0.75 1.15 0.9 $true $true }
    } else { foreach ($eixo in [Windows.Media.ScaleTransform]::ScaleXProperty, [Windows.Media.ScaleTransform]::ScaleYProperty) { $ui.Halo.RenderTransform.BeginAnimation($eixo, $null) } }
    $win.TaskbarItemInfo.ProgressState = if ($t -eq 'baixando') { 'Indeterminate' } else { 'None' }
    # os botoes de baixo "respiram" quando mudam de funcao
    Pulsar $ui.BtnJogar 0.92
    if ($sec) { Pulsar $ui.BtnSec 0.85 }
}

# Checagem em segundo plano, para o anel girar enquanto a HoYoverse responde.
$chkTimer = New-Object Windows.Threading.DispatcherTimer
$chkTimer.Interval = [TimeSpan]::FromMilliseconds(150)
function Iniciar-Checagem {
    $script:chkLocal = Versao-Local
    $ui.TxtChecando.Text = if ($script:chkLocal) { "Installed version: $($script:chkLocal)" } else { 'Reading the game version...' }
    Ir 'checando'
    $script:chkInicio = Get-Date; $script:chkTask = $null
    if (-not $env:GUF_REMOTA) {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $wc = New-Object Net.WebClient; $wc.Encoding = [Text.Encoding]::UTF8
        $script:chkTask = $wc.DownloadStringTaskAsync($urlVersao)
    }
    $chkTimer.Start()
}
$chkTimer.Add_Tick({
    $ms = ((Get-Date) - $script:chkInicio).TotalMilliseconds
    if ($ms -lt $(if ($env:GUF_ESPERA) { [int]$env:GUF_ESPERA } else { 1100 })) { return }                                            # tempo minimo para a tela nao piscar
    if ($script:chkTask -and -not $script:chkTask.IsCompleted -and $ms -lt 8000) { return }
    $chkTimer.Stop()
    $nova = $env:GUF_REMOTA
    if ($script:chkTask -and $script:chkTask.Status -eq 'RanToCompletion') {
        try { $nova = ($script:chkTask.Result | ConvertFrom-Json).data.game_branches[0].main.tag } catch { }
    }
    if (Mais-Nova $nova $script:chkLocal) {
        $script:nova = $nova
        $ui.TxtVerAtual.Text = $script:chkLocal; $ui.TxtVerNova.Text = $nova
        Ir 'atualizar'
    } else {
        Ir 'inicio'; Comecar-Jogo                                           # sem atualizacao (ou sem internet)
    }
})

function Iniciar-Download {
    if (-not $env:GUF_PREVIEW) { Start-Process "com.epicgames.launcher://apps/$($epicApp)?action=launch&silent=true" }
    Log "Update $($script:nova) opened in the launcher"; Mostrar-Hist
    $ui.TxtBaixando.Text = "Download $($script:nova) in the HoYoverse launcher. You can leave this app in the tray: it lets you know when it is done."
    $ui.TxtConferido.Text = ''
    Ir 'baixando'
}
function Conferir-Download {
    $v = Versao-Local
    $ui.TxtConferido.Text = "Installed now: $v · checked at $(Get-Date -Format 'HH:mm:ss')"
    if (-not (Mais-Nova $script:nova $v)) { Atualizacao-Pronta }
}

# Quando a atualizacao termina: tela de pronto, janela na frente, som, barra piscando,
# bolinha verde no icone (barra de tarefas e bandeja) e balao do Windows.
function Atualizacao-Pronta {
    Log "Genshin updated to $($script:nova)"; Mostrar-Hist
    $ui.TxtPronto.Text = "Version $($script:nova) is installed."
    Ir 'pronto'
    $tray.Icon = $icoPronto; $tray.Text = 'Genshin updated!'; $tray.Visible = $true
    $tray.ShowBalloonTip(8000, 'Genshin updated!', "Version $($script:nova) is ready. Click Play now.", 'Info')
    Mostrar-Janela
    $win.Topmost = $true; $win.Topmost = $false
    $win.TaskbarItemInfo.Overlay = $bolinha
    Tocar-Som; Piscar-Barra
}
function Sair-Pronto {
    $tray.Icon = $icoApp; $tray.Text = 'Genshin Unlocker FPS'
    $tray.Visible = -not $win.IsVisible
    $win.TaskbarItemInfo.Overlay = $null
}
function Tocar-Som {
    $wav = "$env:windir\Media\Windows Notify System Generic.wav"
    if (Test-Path $wav) { (New-Object Media.SoundPlayer $wav).Play() } else { [Media.SystemSounds]::Asterisk.Play() }
}
function Piscar-Barra {
    if (-not ('GUF.Barra' -as [type])) {
        Add-Type -Namespace GUF -Name Barra -MemberDefinition @'
[StructLayout(LayoutKind.Sequential)] public struct FLASHWINFO { public uint cbSize; public IntPtr hwnd; public uint dwFlags; public uint uCount; public uint dwTimeout; }
[DllImport("user32.dll")] public static extern bool FlashWindowEx(ref FLASHWINFO pwfi);
'@
    }
    $fw = New-Object 'GUF.Barra+FLASHWINFO'
    $fw.cbSize = [Runtime.InteropServices.Marshal]::SizeOf($fw); $fw.hwnd = (New-Object Windows.Interop.WindowInteropHelper $win).Handle
    $fw.dwFlags = 15; $fw.uCount = 0; $fw.dwTimeout = 0                     # pisca ate a janela ganhar foco
    [void][GUF.Barra]::FlashWindowEx([ref]$fw)
}

# ---------- Bandeja do sistema ----------
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$tamIco = [Windows.Forms.SystemInformation]::SmallIconSize
$icoApp    = New-Object Drawing.Icon((Join-Path $src 'app.ico'), $tamIco)
$icoPronto = New-Object Drawing.Icon((Join-Path $src 'app-pronto.ico'), $tamIco)
$tray = New-Object System.Windows.Forms.NotifyIcon
$tray.Text = 'Genshin Unlocker FPS'
$tray.Icon = $icoApp
$menu = New-Object System.Windows.Forms.ContextMenuStrip
$null = $menu.Items.Add('Open', $null, { Mostrar-Janela })
$null = $menu.Items.Add('Exit', $null, { $script:saindo = $true; $win.Close() })
$menu.Items[0].Font = New-Object Drawing.Font($menu.Items[0].Font, [Drawing.FontStyle]::Bold)
$tray.ContextMenuStrip = $menu
$tray.Add_MouseClick({ param($s, $e) if ($e.Button -eq 'Left') { Mostrar-Janela } })
$tray.Add_BalloonTipClicked({ Mostrar-Janela })
$script:avisouBandeja = $false

function Entrar-Janela {
    if ($env:GUF_SHOT) { return }
    Animar $win ([Windows.UIElement]::OpacityProperty) 0 1 0.25
    $raiz = $win.Content
    if (-not ($raiz.RenderTransform -is [Windows.Media.TranslateTransform])) { $raiz.RenderTransform = New-Object Windows.Media.TranslateTransform }
    Animar $raiz.RenderTransform ([Windows.Media.TranslateTransform]::YProperty) 14 0 0.35
}
function Mostrar-Janela {
    $tray.Visible = ($script:tela -eq 'pronto')     # com a atualizacao pronta, a bolinha verde fica na bandeja
    $win.Show(); $win.WindowState = 'Normal'; $win.Activate() | Out-Null
    Entrar-Janela
}
function Esconder-Janela {
    # some com fade e so depois vai para a bandeja
    $an = New-Object Windows.Media.Animation.DoubleAnimation(1, 0, (New-Object Windows.Duration([TimeSpan]::FromSeconds(0.16))))
    $an.Add_Completed({ Ir-Bandeja })
    $win.BeginAnimation([Windows.UIElement]::OpacityProperty, $an)
}
function Ir-Bandeja {
    $win.Hide(); $tray.Visible = $true
    if (-not $script:avisouBandeja) {
        $tray.ShowBalloonTip(3000, 'Genshin Unlocker FPS', 'Still running here in the tray.', 'Info')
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
    if ($n -ne $script:etapaAnt) {
        # a linha corre ate a etapa nova e o ponto dela da um pulo
        $w = @(0, 0, 130, 260)[$n]
        if ($env:GUF_SHOT) { $ui.Linha.Width = $w } else { Animar $ui.Linha ([Windows.FrameworkElement]::WidthProperty) $ui.Linha.ActualWidth $w 0.5 }
        if ($n -ge 1 -and $null -ne $script:etapaAnt) { Pulsar $ui["P$n"] 1.6 }
        $script:etapaAnt = $n
    }
}

function Atualizar {
    $sac = Get-SAC
    if ($sac -eq 0) {
        $ui.SeloSac.Background = B '#3D1F2B'; $ui.TxtSac.Text = 'Protection off'
        $ui.TxtSac.Foreground = B '#FF8FA3'; $ui.IcoSac.Foreground = B '#FF8FA3'
    } else {
        $ui.SeloSac.Background = B '#1B3A2E'; $ui.TxtSac.Text = 'Protection on'
        $ui.TxtSac.Foreground = B '#7FE0A8'; $ui.IcoSac.Foreground = B '#7FE0A8'
    }
    if (Jogo-Aberto) {
        $ui.SeloJogo.Background = B '#3A3018'; $ui.TxtJogo.Text = 'Genshin running'
        $ui.TxtJogo.Foreground = B '#E8C989'; $ui.IcoJogo.Foreground = B '#E8C989'
    } else {
        $ui.SeloJogo.Background = B '#26FFFFFF'; $ui.TxtJogo.Text = 'Genshin closed'
        $ui.TxtJogo.Foreground = B '#C9C2E8'; $ui.IcoJogo.Foreground = B '#C9C2E8'
    }
    # dicas dos selos
    if ($sac -eq 0) {
        $ui.TipSacEstado.Text = 'Off'; $ui.TipSacEstado.Foreground = B '#FF8FA3'
        $ui.TipSacTxt.Text = 'Turned off so the FPS Unlocker can run. This app turns it back on as soon as Genshin closes.'
    } else {
        $ui.TipSacEstado.Text = 'On'; $ui.TipSacEstado.Foreground = B '#7FE0A8'
        $ui.TipSacTxt.Text = 'Windows blocks apps without a known signature, including the FPS Unlocker. This app turns it off only while you play.'
    }
    $ui.TipSacReg.Text = "VerifiedAndReputablePolicyState = $sac"
    if (Jogo-Aberto) {
        $ui.TipJogoEstado.Text = 'Running'; $ui.TipJogoEstado.Foreground = B '#E8C989'
        $ui.TipJogoTxt.Text = "GenshinImpact.exe is open, capped at $([int]$ui.SlFps.Value) FPS by the Unlocker."
    } else {
        $ui.TipJogoEstado.Text = 'Closed'; $ui.TipJogoEstado.Foreground = B '#C9C2E8'
        $ui.TipJogoTxt.Text = 'GenshinImpact.exe is not running. Click Play to launch it through the FPS Unlocker.'
    }
    # selo pula quando o estado muda
    if ($script:selosAnt -and $script:selosAnt[0] -ne $ui.TxtSac.Text) { Pulsar $ui.SeloSac }
    if ($script:selosAnt -and $script:selosAnt[1] -ne $ui.TxtJogo.Text) { Pulsar $ui.SeloJogo }
    $script:selosAnt = @($ui.TxtSac.Text, $ui.TxtJogo.Text)
    if ($script:tela -eq 'inicio' -and $script:fase -in 'parado', 'fim' -and $sac -eq 0) {
        $ui.BtnJogar.Content = 'Turn protection on'; $ui.BtnJogar.Tag = [string][char]0xEA18
        $ui.TxtStatus.Text = 'Protection was left off by an earlier session.'
    }
    Etapas
}

function Religar {
    if (-not $env:GUF_PREVIEW) { Get-Process unlockfps_nc | Stop-Process -Force }   # modo de teste nunca mexe no jogo de verdade
    Set-SAC 1
    $script:fase = 'fim'
    $ui.BtnJogar.IsEnabled = $true; $ui.SlFps.IsEnabled = $true
    $ui.BtnJogar.Content = "Play at $([int]$ui.SlFps.Value) FPS"; $ui.BtnJogar.Tag = [string][char]0xE768
    if ((Get-SAC) -eq 1) {
        $ui.TxtStatus.Text = 'Game closed. Protection is back on.'; $ui.TxtStatus.Foreground = B '#7FE0A8'
        Log "Session ended · protection back on"
        Avisar 'Protection back on' 'Genshin was closed.'
    } else {
        $ui.TxtStatus.Text = 'Protection did not come back! Turn it on in Windows Security.'; $ui.TxtStatus.Foreground = B '#FF8FA3'
        Log "WARNING: protection did not turn back on"
        Avisar 'Protection did not come back!' 'Turn it on in Windows Security.' 'Error'
    }
    Mostrar-Hist; Atualizar
}

$ui.Barra.Add_MouseLeftButtonDown({ $win.DragMove() })
$ui.BtnMin.Add_Click({ Esconder-Janela })
$ui.BtnFechar.Add_Click({ $win.Close() })
$ui.BtnHist.Add_Click({ Alternar-Hist (-not $script:histAberto) })

$ui.SlFps.Add_ValueChanged({
    $v = [int]$ui.SlFps.Value
    if ($script:pronto -and $ui.TxtFps.Text -ne "$v") { Pulsar $ui.TxtFps 1.06 }
    $ui.TxtFps.Text = "$v"
    if ($script:tela -eq 'inicio' -and $ui.BtnJogar.Content -ne 'Turn protection on') { $ui.BtnJogar.Content = "Play at $v FPS" }
    if ($script:pronto) { Salvar-Fps $v }
})

$ui.BtnJogar.Add_Click({
    switch ($script:tela) {
        'atualizar' { Iniciar-Download; return }
        'baixando'  { Esconder-Janela; return }
        'pronto'    { Sair-Pronto; Ir 'inicio'; Comecar-Jogo; return }
        'checando'  { return }
    }
    if ($ui.BtnJogar.Content -eq 'Turn protection on') { Religar; return }
    if ($script:fase -eq 'jogando') {
        if (-not (Confirmar 'Close the game?' 'Genshin will be closed and Windows protection turns back on.' 'Close' 'Keep playing')) { return }
        $ui.BtnJogar.IsEnabled = $false; $ui.BtnJogar.Content = 'Closing...'
        if (-not $env:GUF_PREVIEW) { Get-Process GenshinImpact | Stop-Process -Force }
        Start-Sleep -Milliseconds 800
        $ui.BtnJogar.Tag = [string][char]0xE768
        Religar; return
    }
    if (-not (Test-Path $unlocker)) {
        $ui.TxtStatus.Text = 'unlockfps_nc.exe is not in the src folder.'; $ui.TxtStatus.Foreground = B '#FF8FA3'; return
    }
    Iniciar-Checagem
})

# Botao da esquerda: Agora nao / Cancelar / Depois
$ui.BtnSec.Add_Click({
    switch ($script:tela) {
        'atualizar' { Ir 'inicio'; $ui.TxtStatus.Foreground = B '#B8B0D8'; $ui.TxtStatus.Text = "Launch canceled: Genshin needs $($script:nova)." }
        'baixando'  { Ir 'inicio'; $ui.TxtStatus.Foreground = B '#B8B0D8'; $ui.TxtStatus.Text = 'Stopped waiting for the update. Click Play to check again.' }
        'pronto'    { Sair-Pronto; Ir 'inicio'; $ui.TxtStatus.Foreground = B '#7FE0A8'; $ui.TxtStatus.Text = "Genshin $($script:nova) is ready to play." }
    }
    Atualizar
})

function Comecar-Jogo {
    $ui.BtnJogar.IsEnabled = $false; $ui.SlFps.IsEnabled = $false
    $ui.BtnJogar.Content = 'Launching...'
    $ui.TxtStatus.Foreground = B '#B8B0D8'; $ui.TxtStatus.Text = 'Turning protection off...'
    Set-SAC 0
    Log "Session started at $([int]$ui.SlFps.Value) FPS"
    if (-not $env:GUF_PREVIEW) { Start-Process -FilePath $unlocker -WorkingDirectory $src }
    $script:fase = 'esperando'
    $ui.TxtStatus.Text = 'Waiting for Genshin to open...'
    Mostrar-Hist; Atualizar
}

$timer = New-Object Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromSeconds(3)
$timer.Add_Tick({
    if ($script:tela -eq 'baixando') { Conferir-Download }
    $aberto = Jogo-Aberto
    if ($script:fase -eq 'esperando' -and $aberto) {
        $script:fase = 'jogando'
        $ui.BtnJogar.Content = 'Close the game'
        $ui.BtnJogar.Tag = [string][char]0xE8BB
        $ui.BtnJogar.IsEnabled = $true
        $ui.TxtStatus.Text = 'Have fun! Protection comes back when Genshin closes.'
        $ui.TxtStatus.Foreground = B '#E8C989'
    }
    elseif ($script:fase -eq 'esperando' -and -not (Get-Process unlockfps_nc)) {
        Religar
        $ui.TxtStatus.Text = 'The Unlocker closed before the game. Protection is back on.'
    }
    elseif ($script:fase -eq 'jogando' -and -not $aberto) { $ui.BtnJogar.Tag = [string][char]0xE768; Religar }
    Atualizar
})

$win.Add_Closing({
    param($s, $e)
    if ($script:fase -in 'esperando', 'jogando') {
        if (-not (Confirmar 'Exit the app?' 'The game is still running. If you exit now, protection turns back on right away.' 'Exit' 'Go back')) { $e.Cancel = $true; $script:saindo = $false; return }
        Religar
    }
})
$win.Add_Closed({ $tray.Visible = $false; $tray.Dispose() })

$ui.SlFps.Value = [int](Ler-Cfg).FPSTarget
$ui.TxtFps.Text = "$([int]$ui.SlFps.Value)"
$ui.BtnJogar.Content = "Play at $([int]$ui.SlFps.Value) FPS"
$ui.TxtStatus.Text = 'Ready to play.'
$script:pronto = $true
Mostrar-Hist; Atualizar
$timer.Start()
$win.Add_Loaded({
    Alternar-Hist $script:histAberto $false; $script:histPronto = $true
    Entrar-Janela
    if ($env:GUF_DICA) {     # testes: abre a dica de um selo (SeloSac ou SeloJogo) como se o mouse estivesse em cima
        $tip = $ui[$env:GUF_DICA].ToolTip; $tip.PlacementTarget = $ui[$env:GUF_DICA]; $tip.StaysOpen = $true; $tip.IsOpen = $true
    }
})
if ($env:GUF_SHOT) {
    $win.Add_ContentRendered({
        if ($env:GUF_TELA) {     # foto de uma tela especifica: inicio, checando, atualizar, baixando, pronto
            $script:nova = '7.3.0'; $ui.TxtVerAtual.Text = '7.2.0'; $ui.TxtVerNova.Text = '7.3.0'
            $ui.TxtChecando.Text = 'Installed version: 7.2.0'
            $ui.TxtBaixando.Text = 'Download 7.3.0 in the HoYoverse launcher. You can leave this app in the tray: it lets you know when it is done.'
            $ui.TxtConferido.Text = 'Installed now: 7.2.0 · checked at 14:02:31'
            $ui.TxtPronto.Text = 'Version 7.3.0 is installed.'
            switch -Wildcard ($env:GUF_TELA) {
                'jogando' { Ir 'inicio'; $script:fase = 'jogando'; $ui.SlFps.IsEnabled = $false
                            $ui.BtnJogar.Content = 'Close the game'; $ui.BtnJogar.Tag = [string][char]0xE8BB
                            $ui.TxtStatus.Text = 'Have fun! Protection comes back when Genshin closes.'; $ui.TxtStatus.Foreground = B '#E8C989' }
                'fim'     { Ir 'inicio'; $script:fase = 'fim'; $ui.TxtStatus.Text = 'Game closed. Protection is back on.'; $ui.TxtStatus.Foreground = B '#7FE0A8' }
                'confirmar-*' { Ir 'inicio'; $script:fase = 'jogando'; $ui.SlFps.IsEnabled = $false
                            $ui.BtnJogar.Content = 'Close the game'; $ui.BtnJogar.Tag = [string][char]0xE8BB
                            $ui.TxtStatus.Text = 'Have fun! Protection comes back when Genshin closes.'; $ui.TxtStatus.Foreground = B '#E8C989' }
                'religar' { Ir 'inicio' }
                default   { Ir $env:GUF_TELA }
            }
            Atualizar; $win.UpdateLayout()
        }
        $rtb = New-Object Windows.Media.Imaging.RenderTargetBitmap(440, 650, 96, 96, ([Windows.Media.PixelFormats]::Pbgra32)); $rtb.Render($win)
        $enc = New-Object Windows.Media.Imaging.PngBitmapEncoder; $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($rtb))
        $fs = [IO.File]::Create($env:GUF_SHOT); $enc.Save($fs); $fs.Close()
        if ($env:GUF_TELA -like 'confirmar-*') {   # foto do dialogo, salva a parte
            $env:GUF_DLG_SHOT = $env:GUF_SHOT -replace '\.png$', '-dlg.png'
            if ($env:GUF_TELA -eq 'confirmar-fechar') { [void](Confirmar 'Close the game?' 'Genshin will be closed and Windows protection turns back on.' 'Close' 'Keep playing') }
            else { [void](Confirmar 'Exit the app?' 'The game is still running. If you exit now, protection turns back on right away.' 'Exit' 'Go back') }
        }
        $script:fase = 'parado'; $win.Close()
    })
}
# Application.Run em vez de ShowDialog: esconder a janela nao encerra o app.
$app = New-Object Windows.Application
$app.ShutdownMode = 'OnMainWindowClose'
[void]$app.Run($win)
