# Rebuild the Manyfold browser viewer

The browser viewer uses F3D 4.0.1 with Open CASCADE Technology 8.0.2 (LGPL 2.1 with the OCCT exception), Web-IFC 0.0.77 and CDT. The OCCT license and exception are in the source archive and in the packaged notices. You may modify the library, relink the viewer and reverse engineer it to debug changes. The build turns off native signal conversion for WebAssembly. The Emscripten changes in Web-IFC enable installation of the static library.

From this directory, on an ARM64 Docker host with the image pinned in ../viewer/emsdk.sha available, run the following in a disposable container. The only writable mount is an empty output directory. The regular application does not need Docker or access to these files.

```sh
mkdir result
docker run --rm --platform linux/arm64 --network none --pull=never \
  --security-opt=no-new-privileges --cap-drop ALL \
  --mount "type=bind,src=$PWD,target=/kit,readonly" \
  --mount "type=bind,src=$PWD/result,target=/result" \
  --entrypoint /bin/bash "emscripten/emsdk@$(cat ../viewer/emsdk.sha)" /kit/run
```

The three object parts concatenate into a single gzip-compressed tar. It supplies the application objects, static libraries and JS glue as used by the linker. The script checks every archive before unpacking. command.json is the exact linker argument vector. With unchanged inputs the expected SHA-256 of f3d.wasm is 47f1c310ebfefaff56d8a85046a13f01c8a03080972bbf765f6364fef311c517.

To change OCCT, extract OCCT-8.0.2.tar.gz into occt-src with the first path component removed. Apply your changes and run bash /path/to/viewer/build-occt using the same SDK in a separate clean container. The script disables OCC_CONVERT_SIGNALS and installs to /depends. Copy the changed libTK*.a archives referenced in command.json to an empty replacement folder and add a read-only mount from that directory to /replacement before the image name in the command above. The script replaces those archives after checking the original inputs.

Replace the F3D dist files in the frontend build with the new outputs. Rebuild the matching 0.155.0 frontend with the checked-in browser lock and the locale export from ../viewer, then regenerate both compressed versions, the Vite manifests, archive hashes and the package input manifest. Rebuild and sign your own package with the StartOS SDK.

sources.json lists the source archives used for this viewer. web-ifc-0.77.tar.gz contains the corresponding source tree including the modified CMake configuration. CDT.tar.gz contains the CDT source. The native system viewer has separate build inputs under ../native and ../netcdf.
