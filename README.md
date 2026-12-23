# Shiny Apps — MzH Lab

Interactive single-cell transcriptomics atlases and analysis tools, served via Shiny Server on Docker.

**Live:** https://osmzhlab.uni-muenster.de/shiny/  
**Docker Hub:** https://hub.docker.com/repository/docker/mihem/shinyapps_3838

---

## Apps

| App | Description |
|---|---|
| [cerebro_covid19](https://osmzhlab.uni-muenster.de/shiny/cerebro_covid19/) | Single-cell atlas of CSF in Neuro-COVID and controls |
| [cerebro_meninges_mouse](https://osmzhlab.uni-muenster.de/shiny/cerebro_meninges_mouse/) | Single-cell atlas of the dura from mice |
| [cerebro_meninges_rat](https://osmzhlab.uni-muenster.de/shiny/cerebro_meninges_rat/) | Single-cell atlas of the meninges from rat |
| [cerebro_pcnsl](https://osmzhlab.uni-muenster.de/shiny/cerebro_pcnsl/) | Single-cell atlas of primary CNS B-cell lymphoma |
| [cerebro_pns_atlas](https://osmzhlab.uni-muenster.de/shiny/cerebro_pns_atlas/) | Single nuclei sural nerve atlas and its Xenium spatial data on CerebroNexus |
| [cerebro_pns_naive](https://osmzhlab.uni-muenster.de/shiny/cerebro_pns_naive/) | Single-cell atlas of peripheral nerve (naive mice) |
| [cerebro_pns_nodicam](https://osmzhlab.uni-muenster.de/shiny/cerebro_pns_nodicam/) | Single-cell atlas of peripheral nerve (NOD ICAM-1 deficient) |
| [cerebro_stroke](https://osmzhlab.uni-muenster.de/shiny/cerebro_stroke/) | Single-cell atlas of leukocytes in murine experimental stroke |
| [cerebro_uveitis](https://osmzhlab.uni-muenster.de/shiny/cerebro_uveitis/) | Single-cell atlas of intraocular leukocytes in uveitis |
| [cerebro_dura](https://osmzhlab.uni-muenster.de/shiny/cerebro_dura/) | Single-cell atlas of the dura (EAE mice, spatial) |
| [cerebro_PMS](https://osmzhlab.uni-muenster.de/shiny/cerebro_PMS/) | Single-cell atlas of progressive MS |
| [cerebro_in_seq](https://osmzhlab.uni-muenster.de/shiny/cerebro_in_seq/) | IN-Seq dataset |
| [btki](https://osmzhlab.uni-muenster.de/shiny/btki/) | BTKi therapy — PBMC and CSF analysis dashboard |
| [ns](https://osmzhlab.uni-muenster.de/shiny/ns/) | Neurosarcoidosis vs. MS classifier |
| [human_dura_atlas](https://osmzhlab.uni-muenster.de/shiny/human_dura_atlas/) | Human dura atlas with single-nucleus and spatial data (login required) |
| [demo](https://osmzhlab.uni-muenster.de/shiny/demo/) | CerebroNexus demo: sample single-cell and spatial data sets plus the Ren et al. COVID-19 atlas (1.46M cells), the Allen MERFISH atlas (3.9M cells), Kukanja et al. EAE and MS spinal cord and Xenium Prime 5K mouse brain |
| [builder](https://osmzhlab.uni-muenster.de/shiny/builder/) | CerebroNexus Builder with its bundled examples: configure, build and download a Viewer app (no uploads) |

Cerebro-based apps use [cerebroApp](https://github.com/romanhaa/cerebroApp) / [cerebroAppLite](https://github.com/mihem/cerebroAppLite).

---

## Repository structure

```
shinyapps_docker/
├── Dockerfile            # Fast incremental build from the rolling image
├── Dockerfile.bootstrap  # Clean rebuild from the pinned Rocker image
├── packages.R            # Complete direct R package manifest
├── docker-compose.yml    # Runtime config: ports, volumes, restart policy
├── apps/                 # All Shiny apps (bind-mounted into container)
│   ├── cerebro_covid19/
│   ├── cerebro_dura/
│   ├── btki/
│   ├── ns/
│   ├── human_dura_atlas/
│   └── ...
├── builder/              # Examples-only CerebroNexus Builder (own container)
├── 1_cerebro_host.R      # Helper: scaffold a new cerebroAppLite app
└── 2_cerebro_h5.R        # Helper: convert .crb expression matrix to HDF5
```

App data files (`.h5`, `.crb`, `.rds`) are **not** in git — they are large binary files that live on the server and are served via the bind mount.

For `human_dura_atlas`, the entire `private-data/` directory (including BPCells
matrices, `.qs2` spatial data, and the authentication database) and `spatial-assets/`
are also excluded. `viewer-auth.env` and SQLite files are ignored. Provision these
files separately on the server; cloning this repository alone is not sufficient.

---

## Deployment

### First-time setup on the server

```bash
# Clone repo
git clone <repo-url> /path/to/shinyapps_docker
cd /path/to/shinyapps_docker

# Place data files alongside app code (not tracked in git):
# apps/cerebro_covid19/extdata/v1.4/sc_merge_cerebro.h5
# apps/cerebro_dura/data/...  etc.

# Seed the rolling image once from the last complete image.
docker pull mihem/shinyapps_3838:v15
docker tag mihem/shinyapps_3838:v15 mihem/shinyapps_3838:rolling

# Build the incremental image.
docker compose build shiny

# Start the container
docker compose up -d
```

The container mounts `./apps` into `/srv/shiny-server/shiny` — only the app directories are visible inside the container. Infrastructure files (`Dockerfile`, `renv.lock`, etc.) are not exposed.

If `v15` or another complete rolling image is unavailable, create one from
scratch with the bootstrap Dockerfile:

```bash
docker buildx build --load \
  -f Dockerfile.bootstrap \
  -t mihem/shinyapps_3838:rolling \
  .
```

This clean path installs the system libraries and every package in
`packages.R`, so it is intentionally slower than a routine rolling build.

### Routine deployment (app code change only)

No rebuild needed. Just pull and restart:

```bash
git pull
docker compose restart
```

### Human dura atlas data and authentication

Provision `private-data/`, `spatial-assets/`, and `viewer-auth.env` separately
under `apps/human_dura_atlas/`. Authentication files must belong to the Shiny
user's numeric UID/GID inside the container: use mode `600` for `viewer-auth.env`
and `400` for `private-data/auth/credentials.sqlite`. Parent directories must be
traversable by that user. Git does not preserve ownership or these permissions.
See the [authentication deployment notes](apps/human_dura_atlas/viewer/AUTHENTICATION-DEPLOYMENT.md).

### Demo large datasets

The `demo` app is a copy of CerebroNexus `inst/` (app.R, viewer/, extdata/; the
HLA core `R/hla_*.R` is copied to `viewer/hla_tcr_motifs/core/`). The small
sample `.crb` files are git-ignored like all `.crb` files and must be copied to
the server separately. Their provenance is documented in CerebroNexus
`data-raw/DATASETS.md`.

The large data sets live outside the repository, one folder each in a
`demo-data/` directory next to the checkout, mounted read-only as `/data/demo`
(see `docker-compose.yml`):

| Folder | Data set |
|---|---|
| `ren` | Ren et al. COVID-19 atlas (1.46M cells, TCR/BCR; ~28 GB) |
| `allen` | Allen whole mouse brain MERFISH (59 sections, 3.9M cells) |
| `eae` | Kukanja et al. 2024 mouse EAE spinal cord, in situ sequencing (44 sections) |
| `ms` | Kukanja et al. 2024 human MS spinal cord, Xenium (6 sections) |
| `xenium-prime` | 10x Xenium Prime 5K mouse brain |

Each folder holds a `.crb` with its adjacent `.h5` and its `.viewer` Viewer
Pack (EAE and MS also `<name>.pictures/`), as CerebroNexus
`run-demo.R --data=ren,allen,eae,ms,xenium-prime --prepare-only` writes them.
Build the Viewer Pack with the CerebroNexus version the demo runs
(`buildViewerPack(<crb>, overwrite = TRUE)`). `apps/demo/.Renviron` names each
`.crb`, because Shiny Server does not pass container environment variables to
apps. Upload or resume a folder from the machine that holds the prepared data:

```bash
rsync -a --append-verify --partial --info=progress2 --chmod=D755,F644 \
  -e "ssh -o ControlMaster=no -o ControlPath=none" \
  <prepared-dir>/ <user>@<server>:<path-to>/demo-data/<folder>/
```

The Viewer serves a section picture only from its own app folder and links the
EAE and MS pictures there at startup. `apps/` is mounted read-only, so copy them
beforehand (git-ignored); the Viewer then finds them and skips the link:

```bash
rsync -a --chmod=D755,F644 ../demo-data/eae/cerebro_kukanja_eae.pictures/ \
  apps/demo/spatial-assets/demo-pictures/cerebro_kukanja_eae.pictures/
```

(the same for `ms`, `cerebro_kukanja_ms`).

Changing the volume list needs `docker compose up -d` (recreates the container).

### Sural nerve atlas on CerebroNexus

`cerebro_pns_atlas` is a `CerebroNexus::createShinyApp()` bundle of the
sural nerve atlas. It replaced the earlier cerebroAppLite app of the same
name and the TissUUmaps export of the Xenium sections. The bundle's
`app.R`, `viewer/` and `extdata/` are in git; its
`cerebro_config.rds` and `private-data/` (`.crb`, Viewer Pack and the H5
matrix) are not and must be copied to the server.

The 2024 `.crb` kept no expression matrix: the old app attached
`sc_merge_cerebro.h5` through its options. The H5 already has the layout
CerebroNexus reads, so it is reused unchanged and only the `.crb` is converted:

```r
obj <- CerebroNexus:::.readLegacyCerebro("sc_merge_cerebro_h5.crb")
obj$setExpressionBackend(
  "h5",
  location = "sc_merge_cerebro.h5",
  md5 = unname(tools::md5sum("sc_merge_cerebro.h5"))
)
saveCerebro(obj, "pns_atlas.crb") # next to the H5; also writes the Viewer Pack
createShinyApp(
  cerebro_data = c("Sural nerve atlas" = "pns_atlas.crb"),
  result_dir = "cerebro_pns_atlas",
  welcome_message = "<p>...</p><p>...</p>", # paragraphs only, see below
  point_size = 1,
  point_opacity = 0.3,
  cerebro_options = list(
    exclude_trivial_metadata = TRUE,
    projections_show_hover_info = FALSE
  )
)
```

The second data set, "Sural nerve Xenium", holds the four Xenium sections
with a post-Xenium H&E stain (S01, S14, S24, S30; 99 genes) as one `.crb`
with one FOV per section, and the cell type groups transferred from the
snRNA-seq atlas. The H&E images are in `spatial-assets/`, which is not in git
either. The scale of each image differs (1.595 to 1.65 pixels of the
full-size image per micron), and so does a shift of up to 75 µm. Both were
fitted per section by matching the cell centroids to the hematoxylin-stained
nuclei. The TissUUmaps scales (1.6 or 1.7, no shift) are off by up to
100 µm. If the image's pixel is `scale * (micron + shift)`, then in
`createShinyApp()` the image gets
`bounds = c(xmin = -shift_x, xmax = width / scale - shift_x, ymin = -shift_y, ymax = height / scale - shift_y)`,
with `flip_y = TRUE` in `spatial_image_settings`. Pass
`initial_dataset = "Sural nerve atlas"`: otherwise the app opens the smaller
`.crb`, which is the Xenium one.

The Xenium data set has a second projection, `atlas_umap`, which is the
default one: each cell sits on the snRNA-seq atlas UMAP, on a nucleus among
its 30 nearest atlas neighbours. For Linked views, which otherwise prefers a
projection named `umap`, pass
`cerebro_options$viewer_content[["Sural nerve Xenium"]]$default_projection = "atlas_umap"`.

The Data info page styles the welcome message itself: give it one or two plain
`<p>` paragraphs (the publication, the data, the links), without a heading,
`<br>` or inline margins. The Viewer already shows the data set name as the
heading below it.

To update it to a new CerebroNexus release, run `createShinyApp()` again with
that release and replace the app folder. A change to the welcome message only
changes `cerebro_config.rds`; copy it and `touch restart.txt` in the app folder.

### Builder demonstration

The `builder` service runs the CerebroNexus Builder in examples-only mode
(`builder/app.R`): visitors load the bundled examples, build them and download
the result as a `.zip`; uploads, server folders and Projects are off. It runs
in its own container, so a visitor's build cannot reach the other apps or
their data:

- image `shinyapps_builder:local`, built on the server from `builder/Dockerfile`
  (the pinned Shiny image plus CerebroNexus from a release tag); not pushed;
- Shiny Server runs as the user `shiny` without capabilities, on a read-only
  file system, with its own network and no data mounts;
- limits: 10 GB memory, 4 CPUs at lower priority than the other apps, 1024
  processes, 3 visitors at a time (a further visitor is told it is busy). One
  visitor with all three examples needs about 2.5–3 GB and two cores while
  building;
- `/tmp` is a 3 GB tmpfs: builds go there, and the Builder loads a dataset
  only while it has at least 1 GiB free.

The package leaves out the larger examples and would download them on first
use; the read-only container could not store them, so `builder/Dockerfile`
downloads them into the image. Update to a new CerebroNexus release (only the
Builder restarts):

```bash
# in builder/Dockerfile: ARG CEREBRONEXUS=github::mihem/CerebroNexus@v<version>
docker compose build builder
docker compose up -d builder
```

Both containers publish their port on `127.0.0.1` only (`3838` for the apps,
`3839` for the Builder), so they are reachable only through the reverse proxy.
The proxy forwards `/shiny/builder` before `/shiny` and caps request bodies,
e.g. for Apache:

```apache
<Location /shiny/builder>
    LimitRequestBody 1048576
</Location>
ProxyPass        /shiny/builder http://127.0.0.1:3839/shiny/builder
ProxyPassReverse /shiny/builder http://127.0.0.1:3839/shiny/builder
ProxyPass        /shiny http://127.0.0.1:3838/shiny
ProxyPassReverse /shiny http://127.0.0.1:3838/shiny
```

### After adding a new R package

```bash
git pull
docker compose build shiny
docker compose up -d
```

The Dockerfile starts from the previous `rolling` image. `pak` therefore sees
the existing package library and performs the minimum necessary installation
work. `pak` prefers binaries when available and falls back to source packages
when needed. A failed build does not replace the existing `rolling` image.

### Push a new image to Docker Hub

```bash
VERSION=v17
docker compose build shiny
docker tag mihem/shinyapps_3838:rolling mihem/shinyapps_3838:${VERSION}
docker push mihem/shinyapps_3838:${VERSION}
docker push mihem/shinyapps_3838:rolling
```

`rolling` always points to the newest release. Keep each numbered tag immutable
so an earlier image remains available for rollback.

---

## Adding a new R package

Add the package name to `required_packages` in `packages.R`, then rebuild:

```bash
# On the server:
git pull
docker compose build shiny
docker compose up -d
```

Because the previous `rolling` image is the build base, only the new package
and updates selected by `pak` are installed. `packages.R` remains the complete
manifest used by both the incremental and clean bootstrap builds.

---

## Adding a new app

1. Create the app directory under `apps/`:

   ```bash
   # For a cerebroAppLite app:
   Rscript 1_cerebro_host.R apps/my_new_app

   # Convert expression matrix to HDF5 (optional, for large datasets):
   Rscript 2_cerebro_h5.R apps/my_new_app
   ```

2. Place data files (`.h5`, `.crb`) under `apps/my_new_app/extdata/` on the server.

3. Restart the container — Shiny Server auto-discovers new app subdirectories:

   ```bash
   docker compose restart
   ```

No image rebuild is needed to add an app.

---

## Useful commands

```bash
docker compose up -d          # start / restart in background
docker compose down           # stop and remove container
docker compose logs -f        # stream logs
docker compose ps             # check container status
```
