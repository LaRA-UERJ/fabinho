# Conexão pelo USB

Com a placa ligada no notebook, o Windows enumera:

| Campo | Valor |
|---|---|
| Nome | `Android` |
| Driver | `ADB Device` (WinUSB) |
| VID / PID | `18D1` / `D002` |
| Serial | `20080411` |

`18D1:D002` com serial `20080411` é o gadget ADB padrão do SDK da Allwinner.
O shell abre direto como **root, sem senha**.

## Instalação do adb

```powershell
winget install Google.PlatformTools
```

Abra um terminal novo (o winget mexe no `PATH`) e confira:

```powershell
adb devices
```

Deve aparecer `20080411    device`.

## Limitações do adbd da placa

O `adbd` é antigo:

- `adb exec-out` e `adb shell -T` não funcionam: o shell sempre abre com PTY, então a
  saída vem com `\r\n` e com as cores do `ls`. Para copiar saída sem estragar, grave
  num arquivo na placa e traga com `adb pull` (é o que o `coletar_info.ps1` faz).
- O `ps` só mostra os processos do próprio terminal. Para ver todos:
  `for p in /proc/[0-9]*; do echo ${p#/proc/} $(tr '\0' ' ' < $p/cmdline); done`
- O `busybox` ignora `sleep` fracionário e não tem `nohup` nem `setsid`.

## Comandos úteis

```powershell
adb shell                          # shell root na placa
adb shell sh /mnt/UDISK/rosie.sh status   # estado da bancada (só leitura)
adb pull /etc dumps/etc            # copia arquivos da placa para o PC
```

## Cuidados

- **Não rode `/mnt/UDISK/valetudo` à mão**: o binário não tem `--version`, ele sobe uma
  segunda instância do Valetudo e cria um `/tmp/valetudo_config.json`.
- `/etc/miio/device.conf` e `/mnt/UDISK/valetudo_config.json` têm chaves e
  credenciais. Não copie esses arquivos para o repositório.
- Não grave nada na NAND (`dd`, `flash_erase`) sem antes ter cópia de todas as
  partições em `dumps/`.
- `/mnt/UDISK` está 91 % cheio. Não deixe logs crescendo lá.
- Se o `AuxCtrl` for parado, os motores param de receber heartbeat e o GD32 os desliga.
