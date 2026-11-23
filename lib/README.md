# SysML libraries that sysmlc adds when it compiles

`sysmlc` loads these files together with every model, so a model may use them without
importing a path. They are copied here so that the Syside editor in VS Code can resolve
them too:

- `sysmlc.sysml`: `sysmlc::print` and `sysmlc::log` (from sysmlc-core, `sysmlc/sysml/lib`)
- `foreign_artifact_binding.sysml`: how external function bodies are bound (from sysmlc-core)
- `FixedWidthScalarValues.kerml`: `uint8`, `int16`, `float32`, ... (from sysmlc-library)

Copied on 2026-11-23 from the sysmlc versions pinned in `.devcontainer/Dockerfile`.
Do not put them inside an example's `model/` folder: sysmlc already adds them, and a second
copy would clash.
