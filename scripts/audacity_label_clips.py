#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
audacity_label_clips.py

Si collega ad Audacity tramite mod-script-pipe, legge tutti i clip presenti
sulle tracce audio del progetto aperto e crea, su una nuova traccia di
etichette (label track), una label per ciascun clip (stesso inizio/fine
del clip). Cosi' poi puoi usare "File > Esporta > Esporta multiplo..." in
Audacity scegliendo "Dividi in base a: Etichette" per ottenere un file
audio separato per ogni clip, con il nome preso dal testo della label.

In alternativa lo script puo' anche esportare direttamente ogni clip come
file audio separato (vedi opzione --export-dir), senza passare da
"Esporta multiplo".

REQUISITI
---------
1. Audacity 3.x aperto, con il progetto che contiene i clip da etichettare.
2. mod-script-pipe abilitato:
     Modifica > Preferenze > Moduli > mod-script-pipe = Abilitato
     (poi riavvia Audacity e ricontrolla che dica "Abilitato")
3. Python 3 (nessuna libreria esterna richiesta).

USO
---
   # Crea solo le label (poi userai "Esporta multiplo" a mano)
   python3 audacity_label_clips.py

   # Crea le label E in piu' esporta subito ogni clip in una cartella
   python3 audacity_label_clips.py --export-dir ./clip_esportati

   # Formato dei file esportati (default wav)
   python3 audacity_label_clips.py --export-dir ./clip_esportati --ext wav

NOTA sui nomi dei clip
-----------------------
Alcune versioni di Audacity non restituiscono ancora, via scripting, il
nome che hai eventualmente assegnato manualmente al singolo clip (bug
storico #3723, corretto nelle versioni piu' recenti). Se il nome del clip
non e' disponibile, lo script usa un nome generato automaticamente del
tipo "NomeTraccia_01".
"""

import argparse
import json
import os
import re
import sys
import time

# ---------------------------------------------------------------------------
# Comunicazione con Audacity via mod-script-pipe
# ---------------------------------------------------------------------------

if sys.platform == "win32":
    TONAME = "\\\\.\\pipe\\ToSrvPipe"
    FROMNAME = "\\\\.\\pipe\\FromSrvPipe"
    EOL = "\r\n\0"
else:
    TONAME = "/tmp/audacity_script_pipe.to." + str(os.getuid())
    FROMNAME = "/tmp/audacity_script_pipe.from." + str(os.getuid())
    EOL = "\n"


class AudacityPipe:
    """Piccolo wrapper per parlare con Audacity via mod-script-pipe."""

    def __init__(self, wait_seconds=10):
        deadline = time.time() + wait_seconds
        while not os.path.exists(TONAME):
            if time.time() > deadline:
                sys.exit(
                    "Non trovo la pipe di Audacity ({}).\n"
                    "Controlla che Audacity sia aperto e che mod-script-pipe\n"
                    "sia abilitato in Modifica > Preferenze > Moduli.".format(TONAME)
                )
            time.sleep(0.2)

        self.to_file = open(TONAME, "w")
        # Su Linux la pipe 'from' va aperta DOPO quella 'to'
        self.from_file = open(FROMNAME, "rt")

    def close(self):
        self.to_file.close()
        self.from_file.close()

    def _send(self, command):
        self.to_file.write(command + EOL)
        self.to_file.flush()

    def _receive(self):
        result = ""
        line = ""
        while True:
            result += line
            line = self.from_file.readline()
            if line == "\n" and len(result) > 0:
                break
        return result

    def do_command(self, command):
        self._send(command)
        response = self._receive()
        if not response.strip().endswith("OK"):
            print("Attenzione, risposta inattesa da Audacity per:\n  {}\n  -> {}".format(
                command, response.strip()))
        return response


# ---------------------------------------------------------------------------
# Utility
# ---------------------------------------------------------------------------

def sanitize(text):
    """Rende sicuro un testo per essere usato come nome file."""
    text = re.sub(r'[\\/:*?"<>|\t\n\r]', "_", text).strip()
    return text or "clip"


def parse_json_response(raw_response):
    """GetInfo restituisce il JSON seguito da 'BatchCommand finished: OK'."""
    text = raw_response.strip()
    if text.endswith("OK"):
        text = text.rsplit("\n", 1)[0]
    return json.loads(text)


# ---------------------------------------------------------------------------
# Logica principale
# ---------------------------------------------------------------------------

def get_wave_tracks(pipe):
    raw = pipe.do_command("GetInfo: Type=Tracks Format=JSON")
    tracks = parse_json_response(raw)
    wave_tracks = {}
    # GetInfo: Type=Tracks non restituisce un "index": l'indice della
    # traccia e' semplicemente la sua posizione nella lista, che e' lo
    # stesso numero usato nel campo "track" dei clip.
    for i, t in enumerate(tracks):
        if str(t.get("kind", "")).lower() == "wave":
            wave_tracks[i] = t.get("name", "Traccia_{}".format(i))
    return wave_tracks


def get_clips(pipe):
    raw = pipe.do_command("GetInfo: Type=Clips Format=JSON")
    return parse_json_response(raw)


def build_label_text(clip, track_name, clip_counter_per_track):
    name = clip.get("name")
    if name and name != track_name:
        return name
    idx = clip_counter_per_track[clip["track"]]
    return "{}_{:02d}".format(track_name, idx)


def add_labels_for_clips(pipe, clips, wave_tracks):
    """Crea una nuova label track e ci mette dentro una label per clip.
    Ritorna la lista (start, end, testo_label) nell'ordine di creazione."""

    clips = [c for c in clips if c.get("track") in wave_tracks]
    clips.sort(key=lambda c: (c["track"], c["start"]))

    if not clips:
        print("Nessun clip trovato sulle tracce audio del progetto.")
        return []

    pipe.do_command("NewLabelTrack:")

    clip_counter_per_track = {}
    created = []

    for label_index, clip in enumerate(clips):
        track_name = wave_tracks[clip["track"]]
        clip_counter_per_track[clip["track"]] = clip_counter_per_track.get(clip["track"], 0) + 1

        text = build_label_text(clip, track_name, clip_counter_per_track)
        start, end = clip["start"], clip["end"]

        pipe.do_command("Select: Start={} End={}".format(start, end))
        pipe.do_command("AddLabel:")
        pipe.do_command('SetLabel: Label={} Text="{}"'.format(label_index, text))

        created.append((clip["track"], start, end, text))
        print("Label {:>3}: {:>8.3f}s - {:>8.3f}s  \"{}\"".format(
            label_index, start, end, text))

    return created


def export_clips(pipe, labeled_clips, wave_tracks, out_dir, ext):
    os.makedirs(out_dir, exist_ok=True)
    for track_index, start, end, text in labeled_clips:
        filename = os.path.join(out_dir, sanitize(text) + "." + ext)
        pipe.do_command("Select: Start={} End={} Track={} TrackCount=1".format(
            start, end, track_index))
        pipe.do_command('Export2: Filename="{}" NumChannels=2'.format(filename))
        print("Esportato: {}".format(filename))


def main():
    parser = argparse.ArgumentParser(
        description="Aggiunge una label per ogni clip presente nelle tracce di Audacity.")
    parser.add_argument(
        "--export-dir",
        help="Se specificata, esporta subito ogni clip come file separato in questa cartella.")
    parser.add_argument(
        "--ext", default="wav",
        help="Estensione/formato dei file esportati (default: wav).")
    args = parser.parse_args()

    pipe = AudacityPipe()
    try:
        wave_tracks = get_wave_tracks(pipe)
        if not wave_tracks:
            sys.exit("Non ho trovato tracce audio nel progetto aperto in Audacity.")

        clips = get_clips(pipe)
        labeled = add_labels_for_clips(pipe, clips, wave_tracks)

        if args.export_dir and labeled:
            export_clips(pipe, labeled, wave_tracks, args.export_dir, args.ext)
        elif labeled:
            print(
                "\nFatto. Ora puoi usare File > Esporta > Esporta multiplo...\n"
                "scegliendo 'Dividi i file in base a: Etichette' per ottenere\n"
                "un file per ogni clip."
            )
    finally:
        pipe.close()


if __name__ == "__main__":
    main()
