---
name: komodo-docker-image
description: Optimaliseer een Dockerfile/Docker-image van een app die via Arons Komodo-opzet gebouwd en gedeployd wordt (builder proba-11, registry.aronbauwens.me, deploy op proba-12 achter caddy-docker-proxy). Gebruik bij "image optimaliseren", "Dockerfile verbeteren/kleiner/sneller", "build duurt lang", "image te groot", of /komodo-docker-image, in een app-repo zoals arlab_website of tsjb_nextjs.
---

# Docker-images optimaliseren voor Komodo

Doel: kleinere images, snellere builds en een container die zich netjes gedraagt in Komodo, zonder
dat de app anders werkt. Communiceer in het Nederlands. Meet vóór en na; claim geen winst zonder cijfers.

## De omgeving (waarom dit telt)

- **Build:** Komodo clonet de repo op de builder `proba-11` (4 vCPU / 8 GB, swap) en draait
  `docker build` (BuildKit) met de `Dockerfile` in de root, tenzij `build_path`/`dockerfile_path` in de
  TOML anders zegt. Elke zondag 04:00 wist de Procedure `cleanup-builder` de build-cache: de eerste
  build daarna is koud. Laagvolgorde en `RUN --mount=type=cache` maken de rest van de week het verschil.
- **Registry:** `registry.aronbauwens.me/komodo/<build>`, tags `latest`, `0.0.N`, commit-hash.
  `registry_cleanup` houdt 10 versies per repo; kleinere lagen = minder opslag en snellere pulls.
- **Deploy:** op `proba-12` (productie, gedeeld met klantensites: geheugen telt, alert op 75 %/85 %).
  Komodo-Deployment of Stack in het Docker-netwerk `web`, **geen gepubliceerde poorten**; Caddy vindt
  de container via de labels `caddy = <domein>` en `caddy.reverse_proxy = {{upstreams <poort>}}`.
  De app moet dus op `0.0.0.0:<poort>` luisteren, niet op `localhost`.
- **Data:** bind mount `/srv/<app>/data:/app/data`. Docker maakt een ontbrekende hostmap aan als root.
- **Config:** de TOML staat in `kruimol/cloud-infra`, `komodo/apps/<app>.toml` (Build, Deployment of
  Stack, Procedure `<app>-release`). Push naar `main` van de app-repo = build én productie-deploy.
  Push naar een andere branch = preview (zodra `proba-23` er is). Secrets: Komodo-variabelen `[[APP_X]]`.

## Werkwijze

1. **Verkennen.** Lees `Dockerfile`, `.dockerignore`, `package.json` (scripts, dependencies vs
   devDependencies, framework), de entrypoint (bv. `server.ts`) en, als die bereikbaar is, de TOML
   van de app in cloud-infra (`~/clients/04_cloud_structure/komodo/apps/`). Zoek welke env-variabelen
   de code leest en welke paden ze beschrijft.
2. **Nulmeting** (als `docker` lokaal werkt; anders zeggen dat je niet kon meten):
   ```bash
   docker build -t <app>:voor .                      # tijd noteren (koud)
   docker image ls <app>:voor --format '{{.Size}}'
   docker history <app>:voor --format '{{.Size}}\t{{.CreatedBy}}' | head -20
   ```
3. **Voorstel** met per wijziging de reden en het risico. Vraag bij gedragswijzigingen (andere
   gebruiker, ander startcommando, andere Node-versie) eerst akkoord.
4. **Uitvoeren** op een eigen branch, niet op `main`.
5. **Verifiëren** (zie hieronder) en een tabel voor/na geven: grootte, buildtijd koud en warm
   (alleen code gewijzigd), stoptijd, geheugen in rust (`docker stats --no-stream`).
6. **Afronden:** commit op de branch. Mergen naar `main` start een productie-deploy: alleen met akkoord
   van Aron. Moet de Komodo-TOML mee veranderen (poort, volume, `extra_args`, build_args), zeg dat
   expliciet en pas hem aan in cloud-infra.

## Checklist

**Build-snelheid**
- `.dockerignore` met minstens `.git`, `node_modules`, `.next`, `dist`, `.env*`, logs, tests/docs die
  de build niet nodig heeft. Een `.env` mag nooit in de image belanden.
- Eerst alleen de lockfile kopiëren en installeren, pas daarna de broncode (`COPY package*.json` →
  `npm ci` → `COPY . .`).
- Cache-mounts: `RUN --mount=type=cache,target=/root/.npm npm ci` (Next.js ook
  `--mount=type=cache,target=/app/.next/cache` bij `npm run build`). Vereist `# syntax=docker/dockerfile:1`.
- Geen onnodige `apk add`/`apt-get` in latere stages; combineer en ruim op in dezelfde `RUN`.

**Image-grootte**
- Multi-stage: deps → build → runner. In de runner alleen wat runtime nodig heeft.
- Geen devDependencies in de runner: `npm ci --omit=dev` in een aparte stage, of `npm prune --omit=dev`
  na de build.
- Next.js: `output: "standalone"` in `next.config` en dan `.next/standalone`, `.next/static` en
  `public` kopiëren. **Let op bij een eigen server** (Express/`server.ts` met `next({ ... })`):
  standalone genereert zijn eigen `server.js`; dan ofwel de eigen server bundelen (esbuild) en de
  standalone `node_modules` gebruiken, ofwel bij `npm prune --omit=dev` blijven. Test dit grondig.
- Pin de basisimage op een minor-versie (`node:24-alpine` of preciezer), niet `latest`. Alpine (musl)
  breekt soms native modules (sharp, prisma, bcrypt): dan `-slim` (Debian).
- `NEXT_TELEMETRY_DISABLED=1`, `NODE_ENV=production`.

**Gedrag in Komodo**
- **Signalen:** de app moet op SIGTERM stoppen, anders duurt elke deploy 10 s. Start met
  `CMD ["node", "server.js"]` (exec-vorm), niet via `npm run …` of shell-vorm. Lukt dat niet: `tini` in
  de image, of in de Komodo-Deployment `extra_args = ["--init"]` / in een Stack `init: true`.
  Meet: `time docker stop <container>` moet ruim onder 10 s blijven.
- **Luisteren** op `0.0.0.0` (`ENV HOSTNAME=0.0.0.0`, `PORT`), `EXPOSE <poort>` als documentatie.
- **Niet als root** (`USER node` of eigen uid). Gevolg voor de bind mount: de hostmap op `proba-12`
  moet van die uid zijn, eenmalig `sudo chown -R <uid>:<gid> /srv/<app>/data`. Zeg dat erbij; zonder
  dat faalt schrijven naar `/app/data` (EACCES) pas in productie.
- **HEALTHCHECK** zodat Komodo "unhealthy" toont, bv.
  `HEALTHCHECK --interval=30s --timeout=3s CMD wget -qO- http://127.0.0.1:3000/ >/dev/null || exit 1`
  (busybox-`wget` zit in alpine; op `-slim` `node -e "fetch(...)"`).
- Schrijfbare paden (`/app/data`, uploads) aanmaken in de image met de juiste eigenaar.

**Secrets en build-args**
- Geen secrets in `ARG`/`ENV`: `build_args` in Komodo zijn zichtbaar met `docker inspect`.
  Runtime-secrets via de `environment` van de Deployment/Stack (`[[APP_X]]`).
- Een secret dat de build écht nodig heeft: Komodo `secret_args` +
  `RUN --mount=type=secret,id=NAAM NAAM=$(cat /run/secrets/NAAM) …`.
- `NEXT_PUBLIC_*` wordt bij de build ingebakken: die horen in `build_args`, niet in de runtime-env.

## Verifiëren

```bash
docker build -t <app>:na .
docker run -d --name <app>-test -p 3999:3000 -e ... -v "$PWD/tmpdata:/app/data" <app>:na
curl -sI http://localhost:3999/ | head -3          # 200
# statische assets en API-routes van de app ook even opvragen
docker logs <app>-test | tail -20                   # geen fouten, geen EACCES
time docker stop <app>-test                          # < 10 s, liefst < 2 s
docker inspect --format '{{.Config.User}} {{json .Config.Healthcheck}}' <app>:na
docker rm <app>-test
```

Herhaal de build na een kleine codewijziging om de warme buildtijd te meten. Wijzigt de verwachte
data in `/app/data` (paden, eigenaar), controleer dan of bestaande data op `proba-12` nog leesbaar is.

## Bekende uitgangssituatie

`kruimol/arlab_website` (nov 2026): `node:24-alpine`, multi-stage maar kopieert de volledige
`node_modules` (met devDependencies) en `.next` in de runner, `CMD npm run start` (npm als PID 1,
daarom `--init` in de TOML), draait als root, eigen Express-server (`server.ts` → `dist/`), schrijft
naar `/app/data`. Goede kandidaat voor: `npm prune --omit=dev`, exec-vorm `CMD`, cache-mounts,
HEALTHCHECK, `.dockerignore` nakijken. Non-root alleen samen met de `chown` op `proba-12`.
