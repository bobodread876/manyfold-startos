# Updating Manyfold Solo

## Determining the upstream version

Read the Solo image tag and digest from the root Dockerfile. Compare the tag with the current stable manyfold3d/manyfold release using verified upstream evidence.

## Applying the bump

Remove the leading `v` for the container tag. Inspect the published Solo image index. Confirm it has both linux/amd64 and linux/arm64. In the Dockerfile, replace the tag and index digest together using `ghcr.io/manyfold3d/manyfold-solo:TAG@sha256:DIGEST`. Keep the Solo variant. The upstream application source is at `https://github.com/manyfold3d/manyfold/tree/vTAG`.

## Rebuild revision 2

Use the StartOS packaging workspace, pinned CLI and project lock. Run npm ci, make arm and make x86 in a clean checkout. The SDK calls repair-spec/materialize.py before building. It verifies generated assets by archive and per-file SHA-256 and stages only the exact locked Alpine and RubyGems archives over HTTPS. For an offline build, pre-stage these archives by lowercase SHA-256 and run the following first.

```sh
python3 -IB repair-spec/materialize.py --offline /path/to/cache
python3 -IB repair-spec/materialize.py --check
```

A complete verified repair directory is reusable. A mismatched, linked, incomplete or unexpected file fails the build. Installation on StartOS requires no access to these sources. When updating, check upstream first and remove each local repair once its replacement has been verified.

### Ruby and SQLite

Rebuild Puma 8.1.5 with the matching Alpine openssl-dev 3.5.10-r0 headers. Confirm the pinned gem checksum in both lockfiles, retain the BSD notice and verify the native HTTP parser and OpenSSL support after removing build dependencies.

The image is Solo. Keep the development, test, MySQL and PostgreSQL groups out of the installed bundle. Do not remove platform locks just to hide alternatives from scanners. Rebuild the JSON, Psych, SQLite, Nokogiri, ffi and llhttp native extensions against the installed Ruby ABI. Verify the Ruby defaults, RDoc, WebSocket masking, HTTP parser, FFI function call, WAL and FTS5 checks in each installer. The SQLite source includes the two FTS5 backports in sqlite-fts5.patch. llhttp 9.5.0 replaces the vendored C implementation while retaining the Ruby binding. The ffi extension links to the system libffi 3.8.3.

### Native model tools

The netcdf directory describes the base compiler stage. The native directory records the offline Linux rebuilds of HDF5 2.3.1, Alembic 1.8.11, VTK IOHDF 9.5.2 and NetCDF 4.10.1 per CPU. Verify native/pins.json against the fetched sources, headers and signed Alpine development packages. Use netcdf/Dockerfile as the initial stage, then native/hdf.Dockerfile and native/stack.Dockerfile with UP set to the previous image and the matching context from pins.json. Use the nc, vtk and alembic targets. The native/collect script shows the precise outputs and stripping step.

Recheck original.sha256 and restored.sha256 inside repair/<cpu>/nc. The original APK ownership records remain. The six replacement files, new ABI and omitted unused VTK plug-ins are listed in netcdf/native.json and native/install.sh. Reject any change to the supported reader list. Exercise the VTK, Alembic and three NetCDF round trips in native/probe on both CPUs. Do not silence an HDF5 version warning.

### Browser

Start with the matching 0.156.0 source. Use the browser Yarn lock, verified registry inputs and the pinned Three.js worker. The viewer directory records the WebAssembly build including the serial HDF5 and external NetCDF builds, locale export and Vite normalization. See [the link kit](repair-spec/relink/README.md) for the source list and final linker command. Match the final WebAssembly and the compressed assets to viewer/frontend.sha256. Exercise real model rendering in Chromium.

The embedded Kiri:Moto still slices locally. The repaired builds replace QuickJS with the Bellard revision in the build inputs, supply matching Font Awesome files and skip the missing welcome model. quickjs/pins.json identifies the intermediate QuickJS builds. After disabling welcome seeding, quickjs/vendor.cjs inserts the upstream browser Clipper and JSZip sources at audited boundaries. Recheck every boundary before applying this transformation to another version. Compare the outputs to quickjs/replacements.json and quickjs/SHA256SUMS. The seven-package dependency inventory and 19 ZIP component matches are recorded alongside. Use the browser probe with Playwright, KD set to the extracted kiri_moto folder and STL set to a synthetic test model.

### Release checks

Compare both signed package manifests to the candidate commit. Check signatures, inventory each runtime, reconcile pinned overrides with the scanner and inspect bundled browser and native dependencies separately. Exercise setup and authenticated access, a library upgrade, model rendering, actual slicing, G-code export and reload, restart and encrypted backup restoration on isolated StartOS guests. Verify the restored file hashes and the clean first-run owner protections.

### Local decoders and runtime

Apply repair-spec/viewer/offline.patch to Manyfold before Vite. Use the local Draco loader. Download the three archives in viewer/local-inputs.json as NAME.tar.gz in a scratch directory. Run extract-rhino.py from there and extract its tar stdout into /tmp/run/rh7 in the pinned Emscripten environment. After building the viewer ports and Draco, run build-rhino with Bash. Copy rhino3dm.js and rhino3dm.wasm into runtime/rhino. Run pack-ldraw.py in the scratch directory and split parts.tgz into 32 MiB parts with two-digit numeric suffixes starting at 00. Verify runtime/hashes and the complete data digest in runtime/trim.sh. Preserve the part headers and license files.

Apply quickjs/integer.patch to vendor/quickjs/quickjs.c after staging and before qjs-compile. Compare the source hashes in quickjs/provenance.json. Disable the missing example model by changing only the main Kiri feature seed flag from true to false before vendor replacement. Check all three bundles. The scripts in runtime are bind-mounted only at build time. The replacement entrypoint performs directory setup, drops privileges and runs database preparation as the app user. Confirm upgrade, private model access, backup and restored file content on both architectures after changes.

### 0.156.0 browser build

Use the release at 001fa3b19f27d1d3db1ddaa9ab1c30b429bbf0b5. The offline build used Node 26.15.1 on Linux ARM64 and Yarn 4.19.0 from that source tree. Verify npm tarballs against their SHA-512 registry metadata before staging. Apply the three scoped TypeScript peer declarations in viewer/yarnrc.yml, keep install scripts and network off and use the local worker archive from commit d65e59e7e3955912efcd96576382ee736a62a36f. The first resolution substitutes that source folder for the Git reference. Check the resulting lock and repeat with immutable cache and lock before running Vite. Retain the local renderer patch, F3D, Draco and language inputs. Check compressed manifests after bundling. The 139 output files are pinned in viewer/frontend.sha256.

The upstream runtime now includes zendesk-rinku, bringing the expected pre-cleanup gem archive count to 238. The native extension checks exercise Puma 8.1.5, websocket-driver 0.9.2 and websocket-extensions 0.3.0.
