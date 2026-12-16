# Hardware

Dados lidos da própria placa pelo ADB em 2026-12-16 (veja `scripts/coletar_info.ps1`),
salvo onde indicado.

## Robô

| Campo | Valor | Fonte |
|---|---|---|
| Modelo miIO | `viomi.vacuum.v6` | `/etc/miio/device.conf` |
| Reconhecido pelo Valetudo como | `ViomiV6ValetudoRobot` | log do Valetudo |
| Hostname | `Rosie` (bancada do professor) | `uname -a` |

## Placa principal

- Serigrafia: `CRL200S_01_V006`, data `2018_11_30` (3irobotix CRL-200S).
- Dois botões tácteis no centro (início e base).
- Antena Wi-Fi impressa na borda superior direita.

| Foto | O que mostra |
|---|---|
| [01](fotos/01-robo-aberto-visao-geral.jpeg) | robô aberto, visão geral |
| [02](fotos/02-chassi-placa-crl200s-instalada.jpeg) | placa instalada no chassi, conectores |
| [03](fotos/03-chassi-roda-esquerda-e-ventoinha.jpeg) | roda esquerda, ventoinha, motor da escova lateral |
| [04](fotos/04-placa-crl200s-conectada-usb.jpeg) | placa fora do robô, ligada no notebook pelo USB |

## Componentes

| Função | Chip | Detalhe | Fonte |
|---|---|---|---|
| SoC | Allwinner A33 (`sun8i`) | 4× Cortex-A7, NEON, VFPv4 | `/proc/cpuinfo` |
| RAM | — | 512 MB | `/proc/meminfo` |
| Armazenamento | NAND | ~210 MB em 9 partições | `/proc/partitions` |
| PMIC | AXP (X-Powers) | `axp-pinctrl`, GPIOs 1024–1031 | `dmesg` |
| Wi-Fi | Realtek RTL8189ES (SDIO) | módulo `8189es`, `wlan0` | `dmesg`, `lsmod` |
| RTC | NXP PCF8563 | I2C1, endereço `0x51` (o kernel registra falhas de leitura) | `dmesg`, `/sys/bus/i2c` |
| MCU motores/sensores | GD32F103 | UART `/dev/ttyS3`, 115200 | VacuumTiger |
| Lidar | Delta-2D | UART `/dev/ttyS1`, 115200; trilho de energia no GPIO 233 | VacuumTiger, `rosie.sh` |

Há também em `/opt/8821cs/` um driver `8821cs_patched.ko` (Realtek RTL8821CS) que
não está carregado. Foi instalado junto com o root, em 2023.

## UARTs do A33

| Porta | Endereço | Uso |
|---|---|---|
| `ttyS0` | `0x1c28000` | sem uso conhecido |
| `ttyS1` | `0x1c28400` | lidar Delta-2D |
| `ttyS2` | — | **console de debug do kernel**, 115200 (`console=ttyS2,115200` no cmdline). Não aparece em `/dev`: só pelos pads físicos |
| `ttyS3` | `0x1c28c00` | GD32F103 |

## Partições da NAND

| Dispositivo | Nome | Tamanho | Montagem |
|---|---|---|---|
| `nanda` | boot-res | 1 MB | `/boot-res` (vfat, ro) |
| `nandb` | env | 1 MB | — (ambiente do U-Boot) |
| `nandc` | boot | 4 MB | `/boot` (vfat, ro) |
| `nandd` | rootfs | 48 MB | `/rom` (squashfs, ro) |
| `nande` | rootfs_data | 10 MB | `/overlay` (ext4) |
| `nandf` | private | 1 MB | `/mnt/SNN` (vfat) |
| `nandg` | recovery | 32 MB | — |
| `nandh` | misc | 1 MB | — |
| `nandi` | UDISK | 111 MB | `/mnt/UDISK` (ext4, **91 % cheio**) |

## Pendências

### Motor esquerdo quebrado (prioridade)

O motor esquerdo do robô está quebrado. Até ser consertado, nenhum teste que
movimente as rodas.

- [ ] Confirmar qual é o motor: o da roda esquerda ou outro do lado esquerdo
      (escova lateral).
- [ ] Descrever o defeito: não gira, gira fraco, faz barulho, trava.
- [ ] Com o robô desligado, medir com multímetro a resistência nos fios do motor
      (circuito aberto = bobina ou fio rompido).
- [ ] Conferir o conector e os fios entre o motor e a placa.
- [ ] Trocar os conectores da roda esquerda e da direita: se o defeito mudar de lado,
      o problema é na placa (driver do motor); se não mudar, é no motor.
- [ ] Ver no status `0x15` se o encoder esquerdo (bytes `0x10–0x11`) muda quando a
      roda é girada à mão.
- [ ] Se for o motor: identificar o modelo e achar peça de reposição.

### Outras

- [ ] Ler a serigrafia do chip do quadrado azul (o kernel diz RTL8189ES) e da IMU.
- [ ] Mapear os conectores da placa (rodas, escovas, ventoinha, lidar, para-choque).
- [ ] Achar na placa os pads TX/RX do `ttyS2` (console de debug).
- [ ] Investigar as falhas de I2C no PCF8563.
