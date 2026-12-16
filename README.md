# fabinho

Engenharia reversa e modificação do firmware de um robô aspirador Viomi/Xiaomi
(`viomi.vacuum.v6`) baseado na placa **3irobotix CRL-200S** (`CRL200S_01_V006`,
revisão `2018_11_30`).

O robô já tem root, SSH e o [Valetudo](https://valetudo.cloud) instalados, além das
ferramentas de bancada do professor em `/mnt/UDISK`. Veja [docs/firmware.md](docs/firmware.md).

O trabalho parte do repositório do professor,
[oangelo/VacuumTiger](https://github.com/oangelo/VacuumTiger) (fork de
[codetiger/VacuumTiger](https://github.com/codetiger/VacuumTiger)), que já tem um
driver para essa placa (`sangam-io/src/devices/crl200s/`).

![Placa CRL-200S conectada no notebook](docs/fotos/04-placa-crl200s-conectada-usb.jpeg)

## Hardware

| Componente | Peça | Observação |
|---|---|---|
| Placa principal | 3irobotix CRL-200S `CRL200S_01_V006` | serigrafia na placa |
| SoC (Linux) | Allwinner A33, 4× Cortex-A7, 512 MB | Tina Linux, kernel 3.4.39; ADB root pelo USB |
| Wi-Fi | Realtek RTL8189ES (SDIO) | |
| MCU de motores e sensores | GD32F103 | `/dev/ttyS3`, 115200 baud |
| Lidar | Delta-2D | `/dev/ttyS1`, 115200 baud |
| Console de debug | UART `ttyS2` | 115200 baud, só nos pads da placa |

Detalhes em [docs/hardware.md](docs/hardware.md).

## Estrutura do repositório

```
docs/
  roteiro.md         plano da engenharia reversa, fase por fase
  hardware.md        componentes, UARTs, partições da NAND e pendências
  firmware.md        sistema, processos de fábrica, root e bancada do professor
  conexao-usb.md     como acessar a placa pelo USB (ADB) e cuidados
  protocolo-gd32.md  protocolo serial SoC <-> GD32 (resumo do VacuumTiger)
  fotos/             fotos do robô desmontado e da placa
scripts/
  coletar_info.ps1   coleta informações do sistema da placa via ADB
dumps/               saídas dos scripts e cópias do firmware (não vão para o git)
```

## Começando

1. Instale o adb: `winget install Google.PlatformTools`.
2. Ligue a placa no USB e confira: `adb devices` deve listar `20080411`.
3. Rode `scripts/coletar_info.ps1` para salvar em `dumps/` as informações do sistema.

Veja [docs/conexao-usb.md](docs/conexao-usb.md). O plano de trabalho está em
[docs/roteiro.md](docs/roteiro.md).

> **Atenção:** o motor esquerdo está quebrado. Nada de testes com as rodas até ele
> ser consertado. Veja [as pendências](docs/hardware.md#pendências).

## Licença

GPL-3.0, veja [LICENSE](LICENSE). O material resumido do VacuumTiger é Apache-2.0
e está citado com link para a fonte.
