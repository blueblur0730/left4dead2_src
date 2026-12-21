# Vendored protobuf 2.3.0 runtime headers

`src/thirdparty/protobuf-2.3.0` tracks only the headers required to compile the generated `htmlmessages.pb.{h,cc}` files: the 16 headers in the transitive include closure of those generated files, plus the upstream BSD license in `COPYING.txt`. `protoc.exe` and the protocol definition are already in the repository; `vgui_controls` regenerates its protobuf C++ files automatically during a build. The runtime library comes from `build-support/win32-v142/libprotobuf.lib`.

The original leaked tree supplied the full protobuf 2.3.0 source distribution as ignored local files. Only this build-required header subset is added to Git. The rest of that vendor directory is not needed for the curated solution. Upstream project: https://github.com/protocolbuffers/protobuf (v2.3.0).
