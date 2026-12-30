# Rojkar-Hub

Hält die Rojkar-Apps von dir, deiner Familie oder deinem Team in Sekunden auf demselben Stand und lässt euch Projekte teilen. Du
betreibst ihn selbst. Alles wird auf den Geräten verschlüsselt: Der Hub sieht keine Aufgabe, kein Projekt und keinen Namen.

[English](README.md) (ausführlich) · [Español](README.es.md)

**Du brauchst** einen Server mit Docker (Unraid, TrueNAS SCALE oder ein anderes Linux) und einen Reverse Proxy mit https-Adresse.

1. **Shell des Servers öffnen.** Unraid: das Symbol **`>_`** oben rechts. TrueNAS SCALE: **System → Shell**. Sonst: SSH.
2. **Eine Zeile einfügen**, mit der Adresse, die deine Apps verwenden sollen.

   Unraid:

   ```sh
   curl -fsSL https://raw.githubusercontent.com/enkiedu-org/rojkar-hub/main/install.sh | HUB_ADDRESS=https://rojkar.example.org bash
   ```

   TrueNAS SCALE und andere Linux-Server:

   ```sh
   curl -fsSL https://raw.githubusercontent.com/enkiedu-org/rojkar-hub/main/install.sh | sudo HUB_ADDRESS=https://rojkar.example.org bash
   ```

3. **Adresse weiterleiten:** `https://rojkar.example.org` im Reverse Proxy an Port **4540** des Servers. Unter
   `https://rojkar.example.org/v1/health` muss dann `rojkar-hub` stehen.
4. **Verwaltungsseite öffnen.** Am eigenen Computer `ssh -L 4541:localhost:4541 root@dein-server` starten, offen lassen und
   `http://localhost:4541` aufrufen. Den Einrichtungscode aus Schritt 2 eingeben, ein Passwort wählen und danach den zweiten Faktor
   einschalten. **Port 4541 nie** über den Reverse Proxy oder den Router freigeben.
5. **Einladen, dich selbst zuerst.** Jede Einladung gilt für eine Person, einmal, 7 Tage lang. Jede Person wählt ihre Passphrase
   selbst; du siehst sie nie und kannst sie nicht zurücksetzen. Dafür ist der Wiederherstellungsschlüssel da, den die App zeigt.

**Aktualisieren:** die Zeile aus Schritt 2 noch einmal einfügen. **Entfernen:** `docker rm -f rojkar-hub`; die Daten bleiben, bis du
`docker volume rm rojkar-hub-data` ausführst.

Was geschützt ist und was nicht, steht in der [englischen Anleitung](README.md#what-is-protected-and-what-is-not).
