# oma.jul

Spela [Julkanalen](https://www.viaplayradio.se/starfm/) från khz.se/Viaplay Radio
(`https://fm05-ice.stream.khz.se/fm05_mp3`) med ett klick i Omarchy-baren.

- **Klick** på granen: strömmen startar och ikonen blir **röd**.
- **Klick igen**: strömmen stoppas och ikonen blir **vit**.

## Installation

```bash
omarchy plugin add https://github.com/nmlit/oma.jul.git --enable
omarchy-restart-shell
```

Flytta vid behov widgeten:

```bash
omarchy bar move oma.jul --section right
```

Uppdatera:

```bash
omarchy plugin update oma.jul --yes
omarchy-restart-shell
```

## Krav

- `mpv` (används i första hand, med `--no-video`). Saknas den används `ffplay` eller `mpg123`.
- systemd-användarsession (`systemd-run --user`), som i en vanlig Omarchy-installation.
- `jq`, `curl` och `socat` för låttiteln (finns i en vanlig Omarchy-installation; utan
  `socat` används API:t).

## Så fungerar det

Spelaren startas av `jul.sh` som en egen systemd-användarenhet, `oma-jul.service`
(`systemd-run --user --collect -p KillMode=control-group`). Den lever alltså inte som
barnprocess till omarchy-shell:

- Vid `omarchy-restart-shell` fortsätter musiken, och ikonen synkas direkt till rött
  eftersom pluginet frågar enheten om läget (var tredje sekund och vid start).
- Det blir aldrig någon föräldralös spelare: stopp gör `systemctl --user stop oma-jul`,
  som avslutar hela enhetens processgrupp.
- Dör strömmen av sig själv (t.ex. nätverksfel) blir ikonen vit igen.

Pluginet skriver aldrig i sin egen mapp. Spelarens PID sparas i
`~/.local/state/oma.jul/pid` medan strömmen spelar och tas bort vid stopp.

## Låt och artist i tooltip

Håll muspekaren över ikonen medan strömmen spelar så visas låten som
`Artist - Låt`, t.ex. `Måns Zelmerlöw - Christmas, Christmas Everywhere`.
Är strömmen avstängd står det `Julkanalen`.

- Titeln hämtas i första hand från strömmens egen ICY-metadata via mpv:s
  IPC-socket (`$XDG_RUNTIME_DIR/oma.jul/mpv.sock`), alltså exakt det som hörs.
- Fungerar inte det används samma JSON-API som Viaplay Radios webbplats använder:
  `https://app.khz.se/api/v3/channels/94` (`current_song`).
- Titeln uppdateras var 15:e sekund, bara medan strömmen spelar, och direkt när
  pekaren förs över ikonen. Senast kända titel sparas i
  `~/.local/state/oma.jul/nowplaying`.

```bash
~/.config/omarchy/plugins/oma.jul/jul.sh nowplaying   # Artist - Låt
```

## Kommandon

```bash
omarchy-shell -q oma.jul toggle   # start/stopp
omarchy-shell -q oma.jul play
omarchy-shell -q oma.jul stop

~/.config/omarchy/plugins/oma.jul/jul.sh status   # playing | stopped
systemctl --user status oma-jul                   # spelarens enhet
```

En annan ström kan väljas med miljövariabeln `OMA_JUL_URL` i omarchy-shells miljö.

## Ikon

Granen är ikonen **christmas-tree** (filled) från [Tabler Icons](https://tabler.io/icons)
([källa](https://github.com/tabler/tabler-icons/blob/main/icons/filled/christmas-tree.svg)),
© 2020–2026 Paweł Kuna, MIT-licens. Original-SVG och licenstext finns i
[`assets/christmas-tree-filled.svg`](assets/christmas-tree-filled.svg) och
[`assets/TABLER-LICENSE`](assets/TABLER-LICENSE).

`icon-white.png` och `icon-red.png` (#E53935) skapas från en vit, transparent käll-PNG
(t.ex. SVG:n renderad till 768×768 px):

```bash
python3 tools/make-icons.py gran.png
```

## Licens

MIT – se [LICENSE](LICENSE). Copyright (c) 2026 nmlit.

## Fristående (1.2.0)

Från version 1.2.0 styr oma.jul bara sin egen ström (`oma-jul.service`) och känner
inte till några andra radioplugin. Att starta oma.jul stoppar ingen annan kanal, så
flera kan spela samtidigt – stäng av den som spelar innan du startar en annan.
Nya radioplugin kräver därför aldrig någon uppdatering av oma.jul.


## 1.2.1: https först, automatisk reserv på http

Strömmen spelas som förut över https (\`https://fm05-ice.stream.khz.se/fm05_mp3\`).
Om spelaren misslyckas direkt vid start (till exempel för att khz.se visar ett
utgånget TLS-certifikat) provar skriptet automatiskt samma ström över \`http://\`,
en enda gång och utan att stänga av certifikatkontrollen. Stopp fungerar likadant i
båda lägena. Miljövariabler: \`OMA_JUL_URL\` (ström), \`OMA_JUL_FALLBACK_URL\`
(reserv-URL, tom sträng stänger av reserven) och \`OMA_JUL_FALLBACK_WITHIN\`
(sekunder, standard 20).
