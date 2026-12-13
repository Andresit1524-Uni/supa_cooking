import subprocess
import sys
import zipfile
from pathlib import Path

# Extensiones de código fuente a incluir
INCLUDE_EXTS = {".gd", ".cs", ".md", ".tscn", ".csproj", ".sln", ".tres", ".typ"}


def get_files(repo: Path) -> list[Path]:
    try:
        out = subprocess.check_output(
            [
                "git",
                "-C",
                str(repo),
                "ls-files",
                "-z",
                "--cached",
                "--others",
                "--exclude-standard",
            ],
            stderr=subprocess.DEVNULL,
        )
        candidates = (repo / p for p in out.decode("utf-8").split("\0") if p)
    except subprocess.CalledProcessError:
        candidates = repo.rglob("*")

    return [p for p in candidates if p.is_file() and p.suffix.lower() in INCLUDE_EXTS]


def main() -> None:
    repo = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
    out_zip = Path(
        sys.argv[2] if len(sys.argv) > 2 else f"{repo.name}_source.zip"
    ).resolve()

    files = get_files(repo)
    with zipfile.ZipFile(out_zip, "w", zipfile.ZIP_DEFLATED) as zf:
        for f in files:
            zf.write(f, arcname=f.relative_to(repo))

    print(f"Listo: {len(files)} archivos comprimidos en {out_zip}")


if __name__ == "__main__":
    main()
