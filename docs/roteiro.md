# Roteiro de engenharia reversa

Ordem sugerida, da mais segura para a mais arriscada. Cada fase usa o que a anterior
descobriu. As pendências de hardware estão em [hardware.md](hardware.md#pendências).

O robô já tem root, SSH, Valetudo e as ferramentas do professor (veja
[firmware.md](firmware.md)). Então não precisamos "invadir" a placa: o trabalho é
entender o que ela faz.

## Fase 0: backup completo (antes de tudo)

Nenhuma mudança na placa antes de ter cópia de todas as partições da NAND.

- [ ] Copiar cada partição (`/dev/nanda` … `/dev/nandi`) para `dumps/` com `dd` + `adb pull`,
      uma de cada vez (`/tmp` tem ~250 MB e a maior partição, `UDISK`, tem 111 MB).
- [ ] Guardar o md5 de cada imagem.
- [ ] Guardar os backups também fora deste computador (não vão para o git).

## Fase 1: software de fábrica (só no PC, sem risco para o robô)

Os binários da Viomi/3irobotix são a "documentação" que o fabricante não publicou.

- [ ] Copiar para `dumps/` os binários `AuxCtrl`, `RobotApp` e `Monitor`, além de `/etc/sysconf/`.
- [ ] Rodar `strings` neles: nomes de comandos, mensagens de erro e caminhos de arquivo
      já mostram muito.
- [ ] Abrir o `AuxCtrl` no [Ghidra](https://ghidra-sre.org) (ARM 32 bits, little-endian).
      Ele é a ponte com o GD32, então é onde estão as funções que montam os pacotes `FA FB`.
- [ ] Ler os `.lua` de `/etc/sysconf/` (`map_builder.lua`, `trajectory_builder_2d.lua`).
      Indicam que o `RobotApp` usa o Google Cartographer para o SLAM.
- [ ] Ler `specail_hwdrivers.ini` (com o erro de grafia original): configuração de hardware de fábrica.

## Fase 2: tráfego serial (robô parado, só escuta)

A bancada já tem as ferramentas: `rosie.sh capture` e `binary/serial_mitm`.

- [ ] Aprender com o professor como usar o `rosie.sh capture` com segurança.
- [ ] Capturar o tráfego `AuxCtrl` ↔ GD32 enquanto se faz **uma ação por vez** pelo
      Valetudo: ligar a aspiração, a escova lateral, a escova principal, apertar os
      botões, encostar no para-choque, tirar o reservatório.
- [ ] Comparar cada captura com o mapa do status `0x15` e preencher os bytes ainda
      desconhecidos em [protocolo-gd32.md](protocolo-gd32.md).
- [ ] Confirmar os comandos de baixa confiança do VacuumTiger (`0x7C`, `0x86`, `0x9D`).

## Fase 3: hardware da placa (com a placa desligada)

- [ ] Mapear cada conector: o que liga onde, quantos fios, tensão.
- [ ] Achar os pads TX/RX/GND da `ttyS2` e ligar um adaptador USB-serial **de 3,3 V**.
      Isso dá o log de boot do U-Boot e do kernel, e acesso mesmo se o ADB parar.
- [ ] Achar os pads SWD do GD32F103 (SWDIO, SWCLK). Com um ST-Link dá para tentar ler o
      firmware dele, se não estiver protegido contra leitura.
- [ ] Ler a serigrafia dos chips que faltam (IMU, drivers de motor).

## Fase 4: rodar o nosso código (robô suspenso, rodas sem tocar no chão)

- [ ] Passar a controlar o robô com o `sangam-io` pelo `rosie.sh ours`, e voltar ao
      modo de fábrica com `rosie.sh factory`.
- [ ] Testar um atuador de cada vez, em potência baixa, com alguém pronto para
      desligar a bateria.
- [ ] Só depois do motor esquerdo consertado: testar as rodas.

## Regras de segurança

- Sempre conferir `rosie.sh status` antes e depois de mexer.
- Nada de gravar na NAND sem a Fase 0 completa.
- Testes com motores: robô suspenso e alguém com a mão na bateria.
- Anotar tudo o que for confirmado nos `docs/`, com data.
