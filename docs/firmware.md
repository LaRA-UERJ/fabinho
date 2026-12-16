# Firmware e software da placa

Estado lido pelo ADB em 2026-12-16. O relógio da placa estava em 2026-10-05,
então as datas de arquivo dela não batem com o calendário real.

## Sistema

| Campo | Valor |
|---|---|
| Distribuição | Tina Linux (OpenWrt da Allwinner) `tina.robotics.20201125.083844 2.0.0`, release `Neptune` |
| Kernel | Linux 3.4.39, compilado em 16/11/2018 |
| Init | `procd`, scripts em `/etc/init.d` e `/etc/rc.d` |
| Raiz | squashfs somente leitura + overlay ext4 gravável (`rootfs_data`) |
| Dados | `/mnt/UDISK` (ext4), sobrevive a reboot e é onde fica tudo que foi adicionado |

## Processos de fábrica

| Processo | Papel |
|---|---|
| `AuxCtrl` | dono das UARTs `ttyS1` (lidar) e `ttyS3` (GD32): ponte entre hardware e software |
| `Monitor` | vigia os outros processos e os reinicia se morrerem |
| `RobotApp` | lógica do robô (SLAM, navegação, missões) |
| `everest-server`, `log-server` | serviços auxiliares de fábrica |
| `wifiManager`, `wpa_supplicant` | Wi-Fi |
| `miio_client`, `miio_recv_line` | conexão com a nuvem Xiaomi (miIO) |

Para outro programa usar as UARTs é preciso tirar o `AuxCtrl` do caminho, e o
`Monitor` tenta trazê-lo de volta. O `rosie.sh` (abaixo) cuida dessa troca.

## O que já foi modificado

O robô já tem root, feito antes deste repositório:

- **SSH**: `dropbear` na porta 22 (`/etc/init.d/dropbear`, de 2023).
- **Valetudo** (firmware web local, sem nuvem): `/mnt/UDISK/valetudo`, iniciado por
  `/mnt/UDISK/_root.sh`, que o `/etc/rc.local` chama no boot. Configuração em
  `/mnt/UDISK/valetudo_config.json`, log em `/tmp/valetudo.log`.
- **NTP** apontado para `a/b/c.st1.ntp.br`.

## Bancada "Rosie" do professor (`/mnt/UDISK`)

Ferramentas do trabalho com o [VacuumTiger](https://github.com/oangelo/VacuumTiger):

| Caminho | Conteúdo |
|---|---|
| `rosie.sh` | entrada única da bancada: `status`, `factory`, `ours`, `capture`, `log`, `manifest`, `status-json` |
| `MANIFEST` | histórico de cada binário do `sangam-io` instalado (data, md5, o que mudou) |
| `binary/sangam-io` | daemon do VacuumTiger (mais versões anteriores) |
| `binary/serial_mitm`, `mitm-*.sh` | interceptação do tráfego serial entre `AuxCtrl` e hardware |
| `sangamio.toml` (+ `.bak-*`) | configuração do daemon e variantes testadas |
| `captures/`, `mitm-sangam/` | capturas de tráfego serial |
| `dhruva/` | cliente e configurações do SLAM DhruvaSLAM |
| `uart-*.log`, `sample_ttyS*.bin` | amostras e diagnósticos das UARTs |

`rosie.sh status` só lê o estado e verifica o "contrato de fábrica" (F1–F7). Em
2026-12-16 deu tudo PASS: `AuxCtrl` com as duas UARTs, `Monitor` rodando, nenhum
daemon do grupo no ar, Valetudo respondendo.

**Atenção**: `rosie.sh ours` e `capture` param o software de fábrica e mexem nas
UARTs. Use só sabendo o que fazem, e com o robô em lugar seguro.

### Achados registrados no MANIFEST

- Lidar liga na ordem de fábrica: `65 02` (modo navegação), `97 01` (energia do lidar),
  `9D 01`, `A2`, com PWM de regime em 75 %.
- Mandar `65 02` periodicamente junto com o heartbeat derrubava o lidar.
- Ângulo do Delta-2D corrigido para passo de 22,5°/n.
- Comando `0x86` relacionado ao IR da base e ao PWM do soprador.
- Layout da IMU: heading integrado em `0x2A`, alternativo em `0x28`.
