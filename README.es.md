# Hub de Rojkar

Mantiene al día en segundos las apps Rojkar de tu familia, de tu equipo o tuyas y os permite compartir proyectos. Lo alojas tú. Todo
se cifra en los dispositivos: el hub no ve ninguna tarea, ningún proyecto ni ningún nombre.

[English](README.md) (completo) · [Deutsch](README.de.md)

**Necesitas** un servidor con Docker (Unraid, TrueNAS SCALE u otro Linux) y un proxy inverso con una dirección https.

1. **Abre la terminal del servidor.** Unraid: el icono **`>_`** arriba a la derecha. TrueNAS SCALE: **System → Shell**. Otros: SSH.
2. **Pega una línea**, con la dirección que usarán tus apps.

   Unraid:

   ```sh
   curl -fsSL https://raw.githubusercontent.com/enkiedu-org/rojkar-hub/main/install.sh | HUB_ADDRESS=https://rojkar.example.org bash
   ```

   TrueNAS SCALE y otros servidores Linux:

   ```sh
   curl -fsSL https://raw.githubusercontent.com/enkiedu-org/rojkar-hub/main/install.sh | sudo HUB_ADDRESS=https://rojkar.example.org bash
   ```

3. **Reenvía la dirección:** en el proxy inverso, `https://rojkar.example.org` al puerto **4540** del servidor. En
   `https://rojkar.example.org/v1/health` debe aparecer `rojkar-hub`.
4. **Abre la página de administración.** En tu ordenador ejecuta `ssh -L 4541:localhost:4541 root@tu-servidor`, déjalo abierto y ve a
   `http://localhost:4541`. Introduce el código del paso 2, elige una contraseña y activa después el segundo factor. **Nunca** abras
   el puerto 4541 en el proxy inverso ni en el router.
5. **Invita, primero a ti.** Cada invitación sirve para una persona, una vez, durante 7 días. Cada persona elige su frase de
   contraseña; tú no la ves ni puedes restablecerla. Para eso está la clave de recuperación que muestra la app.

**Actualizar:** pega otra vez la línea del paso 2. **Quitar:** `docker rm -f rojkar-hub`; los datos se conservan hasta que ejecutes
`docker volume rm rojkar-hub-data`.

Qué está protegido y qué no: en la [guía en inglés](README.md#what-is-protected-and-what-is-not).
