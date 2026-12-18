# fabinho

Engenharia reversa e modificação do firmware de um robô aspirador Viomi/Xiaomi
(`viomi.vacuum.v6`) com a placa **3irobotix CRL-200S** (`CRL200S_01_V006`, revisão
`2018_11_30`).

![Ilustração do robô visto de cima, com a placa CRL-200S ampliada: o Allwinner A33 ligado ao lidar (ttyS1), ao GD32F103 (ttyS3), ao console de debug (ttyS2), ao Wi-Fi (SDIO) e ao notebook (USB/adb); a roda esquerda está marcada como quebrada](docs/capa.png)

*Ilustração do robô visto de cima e das ligações da placa. A roda esquerda está
marcada porque o motor dela está quebrado.*

## Situação atual

- O robô já tem root, SSH, o [Valetudo](https://valetudo.cloud) e as ferramentas de
  bancada do professor em `/mnt/UDISK`. Veja [docs/firmware.md](docs/firmware.md).
- A placa é acessada pelo USB com ADB como root. Veja [docs/conexao-usb.md](docs/conexao-usb.md).
- Próximo passo: o backup completo da NAND (fase 0 do [roteiro](docs/roteiro.md)).

> **Atenção:** o motor esquerdo está quebrado. Nada de testes com as rodas até ele
> ser consertado. Veja [as pendências](docs/hardware.md#pendências).

## Ponto de partida

O trabalho parte do repositório do professor,
[oangelo/VacuumTiger](https://github.com/oangelo/VacuumTiger) (fork de
[codetiger/VacuumTiger](https://github.com/codetiger/VacuumTiger)), que já tem um
driver para essa placa (`sangam-io/src/devices/crl200s/`). O resumo do protocolo
entre o SoC e o GD32 está em [docs/protocolo-gd32.md](docs/protocolo-gd32.md).

## Hardware

| Componente | Peça | Ligação |
|---|---|---|
| SoC (Linux) | Allwinner A33, 4× Cortex-A7, 512 MB | Tina Linux, kernel 3.4.39 |
| MCU de motores e sensores | GD32F103 | `/dev/ttyS3`, 115200 baud |
| Lidar | Delta-2D | `/dev/ttyS1`, 115200 baud |
| Console de debug | UART `ttyS2` | 115200 baud, só nos pads da placa |
| Wi-Fi | Realtek RTL8189ES | SDIO |
| PC | notebook | USB, ADB como root |

Partições da NAND, UARTs e o resto dos detalhes em [docs/hardware.md](docs/hardware.md).

## Começando

1. Instale o adb: `winget install Google.PlatformTools`.
2. Ligue a placa no USB e confira: `adb devices` deve listar `20080411`.
3. Rode `scripts/coletar_info.ps1` para salvar em `dumps/` as informações do sistema.

## Documentação

| Arquivo | Conteúdo |
|---|---|
| [docs/roteiro.md](docs/roteiro.md) | plano da engenharia reversa, fase por fase |
| [docs/hardware.md](docs/hardware.md) | componentes, UARTs, partições da NAND e pendências |
| [docs/firmware.md](docs/firmware.md) | sistema, processos de fábrica, root e bancada do professor |
| [docs/conexao-usb.md](docs/conexao-usb.md) | como acessar a placa pelo USB (ADB) e cuidados |
| [docs/protocolo-gd32.md](docs/protocolo-gd32.md) | protocolo serial SoC ↔ GD32 (resumo do VacuumTiger) |

## Estrutura do repositório

```
docs/                documentação (tabela acima)
  fotos/             fotos do robô desmontado e da placa
  capa.png           ilustração deste README
scripts/
  coletar_info.ps1   coleta informações do sistema da placa via ADB
dumps/               saídas dos scripts e cópias do firmware (não vão para o git)
```

## Licença

GPL-3.0, veja [LICENSE](LICENSE). O material resumido do VacuumTiger é Apache-2.0
e está citado com link para a fonte.
