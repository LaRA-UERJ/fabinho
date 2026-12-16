# Protocolo SoC ↔ GD32

Resumo de `sangam-io/src/devices/crl200s/COMMANDS.md` e `SENSORSTATUS.md` do
[oangelo/VacuumTiger](https://github.com/oangelo/VacuumTiger) (Apache-2.0).
A fonte é a referência; aqui ficam as notas do grupo e o que for confirmado na nossa placa.

- Porta: `/dev/ttyS3`, 115200 baud.
- Pacote: `FA FB | LEN | CMD | PAYLOAD | CRC_H CRC_L`
  - `LEN` = tamanho de CMD + PAYLOAD + CRC (mínimo 3).
  - CRC: soma de palavras de 16 bits big-endian (o último byte ímpar entra com XOR).
    O comando `0x08` não tem CRC.
- Heartbeat `0x06` a cada 20–50 ms. Fora disso o watchdog do GD32 para os motores.

## Comandos (SoC → GD32)

| CMD | Nome | Payload |
|---|---|---|
| `0x06` | heartbeat | — |
| `0x07` | pede versão | — |
| `0x08` | init / zera IMU | — (sem CRC) |
| `0x0C` | sincronização | 1 byte (`0x01` no boot) |
| `0x65` | modo dos motores | 1 byte (`0x00` parado, `0x02` navegação) |
| `0x66` | velocidade das rodas | 8 bytes |
| `0x68` | aspiração | 2 bytes |
| `0x69` | escova lateral | 1 byte |
| `0x6A` | escova principal | 1 byte |
| `0x6B` | bomba d'água / init motores | 1 byte (0–100 %) |
| `0x71` | PWM do lidar | 4 bytes |
| `0x78` / `0x79` | IR de desnível: liga / direção | 1 byte |
| `0x8D` | LED do botão | 1 byte (modos 0–18) |
| `0x97` | alimentação do lidar | 1 byte |

## Status (GD32 → SoC), `CMD 0x15`

96 bytes de payload, ~110 Hz, campos multibyte little-endian.

| Offset | Campo |
|---|---|
| `0x01` | para-choque: bit `0x02` direito, `0x04` esquerdo |
| `0x03` | desnível: `0x01` esq. lateral, `0x02` esq. frente, `0x04` dir. frente, `0x08` dir. lateral |
| `0x04` | `0x04` = reservatório de pó encaixado |
| `0x07` | `0x01` na base, `0x02` carregando |
| `0x08` | bateria, volts = valor / 10 |
| `0x10–0x11` | encoder roda esquerda (u16) |
| `0x18–0x19` | encoder roda direita (u16) |
| `0x28–0x33` | giroscópio e acelerômetro X/Y/Z (i16) |
| `0x34–0x39` | inclinação X/Y/Z (i16) |
| `0x3A–0x3B` | botão iniciar |
| `0x3E–0x3F` | botão base |
| `0x46` | nível do tanque d'água (0–100) |

Ainda desconhecidos: `0x00`, `0x02`, `0x05–0x06`, `0x09–0x0F`, `0x12–0x17`, `0x1A–0x27`.

## Confirmado na nossa placa

_(nada testado por nós ainda)_

O `MANIFEST` da bancada registra achados do professor, listados em
[firmware.md](firmware.md#achados-registrados-no-manifest). Entre eles, a ordem de
ligar o lidar (`65 02`, `97 01`, `9D 01`, `A2`) e o comando `0x86` ligado ao IR da
base e ao soprador, que não está na tabela acima.
