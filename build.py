"""Packs the mod in mods-unpacked into a zip in dist."""
import pathlib, zipfile

root = pathlib.Path(__file__).resolve().parent
(root / "dist").mkdir(exist_ok=True)
for mod in sorted((root / "mods-unpacked").iterdir()):
    out = root / "dist" / f"{mod.name}.zip"
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        for f in sorted(mod.rglob("*")):
            if f.is_file():
                z.write(f, f.relative_to(root).as_posix())
    print(out)
