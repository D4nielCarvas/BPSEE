"""Gera datasets dummy para smoke-test do pipeline (Etapas 7/9).

NAO representa laranjas reais; apenas valida que treino e export rodam
de ponta a ponta. Os arquivos ficam em datasets/ (gitignored).
"""
from __future__ import annotations

import random
from pathlib import Path

from PIL import Image, ImageDraw

random.seed(42)
ROOT = Path("datasets")
W = H = 64


def arvore_set(split: str, n: int) -> None:
    img_dir = ROOT / "arvore" / "images" / split
    lbl_dir = ROOT / "arvore" / "labels" / split
    img_dir.mkdir(parents=True, exist_ok=True)
    lbl_dir.mkdir(parents=True, exist_ok=True)
    for i in range(n):
        img = Image.new("RGB", (W, H), (40 + random.randint(0, 30), 90 + random.randint(0, 40), 20))
        draw = ImageDraw.Draw(img)
        lines = []
        for _ in range(random.randint(1, 3)):
            x1, y1 = random.randint(4, W - 20), random.randint(4, H - 20)
            x2, y2 = x1 + random.randint(6, 14), y1 + random.randint(6, 14)
            cls = random.randint(0, 2)  # fruto_verde/maduro/sobremaduro
            draw.rectangle([x1, y1, x2, y2], fill=(80 + cls * 40, 150, 40))
            lines.append(
                f"{cls} {(x1 + x2) / 2 / W:.4f} {(y1 + y2) / 2 / H:.4f} "
                f"{(x2 - x1) / W:.4f} {(y2 - y1) / H:.4f}"
            )
        saude_cls = 3 if random.random() < 0.7 else 4  # arvore_saudavel/doente
        lines.append(f"{saude_cls} 0.5 0.5 0.95 0.95")
        (lbl_dir / f"{split}_{i}.txt").write_text("\n".join(lines))
        img.save(img_dir / f"{split}_{i}.jpg")


def doenca_set(split: str, n: int) -> None:
    for cls_name in ["saudavel", "greening"]:
        d = ROOT / "doenca" / split / cls_name
        d.mkdir(parents=True, exist_ok=True)
        for i in range(n):
            base = (40, 120, 40) if cls_name == "saudavel" else (120, 160, 40)
            img = Image.new("RGB", (W, H), base)
            ImageDraw.Draw(img).rectangle([10, 10, 50, 50], outline=(255, 255, 255))
            img.save(d / f"{cls_name}_{split}_{i}.jpg")


def main() -> None:
    arvore_set("train", 12)
    arvore_set("val", 4)
    arvore_set("test", 4)
    doenca_set("train", 10)
    doenca_set("val", 4)
    doenca_set("test", 4)
    print(f"dummy gerado em {ROOT}")


if __name__ == "__main__":
    main()
