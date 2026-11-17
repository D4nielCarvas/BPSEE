"""Exporta os modelos treinados para TFLite/LiteRT (on-device) e copia para o app.

IMPORTANTE: o export para LiteRT/TFLite so funciona em Linux x86 ou macOS.
No Windows, rode em WSL ou no CI (Etapa 18, GitHub Actions ubuntu runner).

Uso:
    uv run python export_litert.py \
        --arvore runs/arvore/train/weights/best.pt \
        --doenca runs/doenca/train/weights/best.pt
"""
from __future__ import annotations

import argparse
import shutil
from pathlib import Path

from ultralytics import YOLO

APP_MODELS = Path(__file__).parent / ".." / "app" / "assets" / "models"


def export_one(weights: str) -> Path | None:
    model = YOLO(weights)
    try:
        out = model.export(format="tflite", int8=True)
        return Path(out)
    except Exception as e:  # noqa: BLE001
        print(f"[!] Falha ao exportar {weights}: {e}")
        print("    LiteRT/TFLite export so funciona em Linux x86 ou macOS.")
        print("    No Windows, rode em WSL ou no CI (Etapa 18, GitHub Actions ubuntu).")
        return None


def main() -> None:
    parser = argparse.ArgumentParser(description="Export on-device (LiteRT/TFLite)")
    parser.add_argument("--arvore", help="best.pt do modelo_arvore")
    parser.add_argument("--doenca", help="best.pt do modelo_doenca")
    args = parser.parse_args()

    APP_MODELS.mkdir(parents=True, exist_ok=True)

    targets = [
        (args.arvore, "modelo_arvore.tflite"),
        (args.doenca, "modelo_doenca.tflite"),
    ]
    for weights, dest in targets:
        if not weights:
            continue
        p = export_one(weights)
        if p is not None and p.exists():
            shutil.copy(p, APP_MODELS / dest)
            print(f"modelo -> {APP_MODELS / dest}")


if __name__ == "__main__":
    main()
