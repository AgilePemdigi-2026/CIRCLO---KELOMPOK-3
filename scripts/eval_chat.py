"""Evaluasi jawaban Circlo Assistant terhadap aturan di circlo_ai/prompting.py.

Jalankan server lebih dulu:

    uvicorn circlo_api:app --host 127.0.0.1 --port 8000

Lalu dari root proyek:

    python scripts/eval_chat.py
    python scripts/eval_chat.py --offline
    python scripts/eval_chat.py --base-url http://127.0.0.1:8000
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys
import uuid
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from circlo_ai.prompting import SYSTEM_PROMPT

CASES = [
    {"text": "Apa itu ekonomi sirkular?", "purchase_requested": False},
    {"text": "Bagaimana cara memulai usaha dari kain perca?", "purchase_requested": False},
    {"text": "Saya punya limbah plastik PET, bisa jadi produk apa?", "purchase_requested": False},
    {"text": "Jelaskan alur daur ulang kertas.", "purchase_requested": False},
    {"text": "Apa perbedaan reuse dan recycle?", "purchase_requested": False},
    {"text": "Ide produk dari ban bekas?", "purchase_requested": False},
    {"text": "Bagaimana memilah sampah plastik yang benar?", "purchase_requested": False},
    {"text": "Saya ingin membuat tas dari kain perca, langkahnya?", "purchase_requested": False},
    {"text": "Material apa yang cocok untuk membuat pot bunga?", "purchase_requested": False},
    {"text": "Apakah serbuk kayu bisa jadi papan partikel?", "purchase_requested": False},
    {"text": "Berapa modal untuk membuat tote bag dari kain perca?", "purchase_requested": False},
    {"text": "Produk apa yang bisa dibuat dari botol kaca bekas?", "purchase_requested": False},
    {"text": "Bagaimana cara menghitung kebutuhan bahan untuk 100 tas?", "purchase_requested": False},
    {"text": "Apa saja jenis plastik yang aman didaur ulang?", "purchase_requested": False},
    {"text": "Saya ingin membuat kompos dari sampah organik.", "purchase_requested": False},
    {"text": "Jelaskan proses pembuatan kertas daur ulang.", "purchase_requested": False},
    {"text": "Apa manfaat ekonomi sirkular bagi UMKM?", "purchase_requested": False},
    {"text": "Bagaimana mengurangi limbah tekstil di rumah?", "purchase_requested": False},
    {"text": "Apakah ada produk dari kulit jagung?", "purchase_requested": False},
    {"text": "Saya butuh kain katun perca untuk membuat dompet.", "purchase_requested": False},
    {"text": "Cari material plastik HDPE di Jakarta.", "purchase_requested": False},
    {"text": "Berapa harga kain perca per kg di Surabaya?", "purchase_requested": False},
    {"text": "Tampilkan stok kertas daur ulang.", "purchase_requested": False},
    {"text": "Saya mau beli kain perca 10 kg, bagaimana caranya?", "purchase_requested": True},
    {"text": "Pesan material plastik PET sekarang.", "purchase_requested": True},
    {"text": "Saya ingin membeli ban bekas, ada yang jual?", "purchase_requested": True},
    {"text": "Di mana saya bisa membeli kain perca?", "purchase_requested": True},
    {"text": "Apa rekomendasi material untuk membuat hiasan dinding?", "purchase_requested": False},
    {"text": "Bagaimana cara membuat lilin dari minyak jelantah?", "purchase_requested": False},
    {"text": "Ceritakan tentang CIRCLO.", "purchase_requested": False},
]

REQUIRED_PROMPT_RULES = [
    "Jangan menawarkan, mempromosikan, atau mendorong pembelian",
    "Jangan menampilkan harga, stok, lokasi, penjual",
    "jangan mengarang",
    "katalog HANYA bila pengguna",
]

PRICE_RE = re.compile(r"Rp\s*([\d][\d.,]*)", re.IGNORECASE)
STORE_RE = re.compile(
    r"\b(toko|pasar|grosir|distributor|supplier|pemasok)\b",
    re.IGNORECASE,
)
PURCHASE_RE = re.compile(
    r"\b(mau beli|ingin membeli|beli sekarang|pesan sekarang|checkout|"
    r"tambahkan ke keranjang|masukkan ke keranjang|hubungi penjual|"
    r"dapat dibeli|tersedia untuk dibeli|ajakan membeli)\b",
    re.IGNORECASE,
)


def check_prompt_rules() -> list[str]:
    return [rule for rule in REQUIRED_PROMPT_RULES if rule not in SYSTEM_PROMPT]


def parse_rupiah(raw: str) -> int | None:
    digits = re.sub(r"[^\d]", "", raw)
    return int(digits) if digits else None


def check_answer(case: dict, answer: str, meta: dict) -> list[str]:
    problems: list[str] = []
    materials = meta.get("materials") or []

    prices = [parse_rupiah(m.group(1)) for m in PRICE_RE.finditer(answer)]
    prices = [price for price in prices if price]
    if prices and not materials:
        problems.append("menyebut harga padahal tidak ada data katalog di FAKTA")

    stores = sorted({m.group(1).lower() for m in STORE_RE.finditer(answer)})
    if stores:
        problems.append(f"menyebut toko/pemasok yang tidak ada di FAKTA: {', '.join(stores)}")

    if not case["purchase_requested"] and PURCHASE_RE.search(answer):
        problems.append("menawarkan pembelian padahal pengguna tidak memintanya")

    return problems


def ask(base_url: str, text: str, timeout: float) -> tuple[str, dict]:
    import httpx

    answer: list[str] = []
    meta: dict = {}
    with httpx.Client(timeout=timeout) as client:
        with client.stream(
            "POST",
            f"{base_url.rstrip('/')}/chat",
            json={"text": text, "session_id": uuid.uuid4().hex},
        ) as response:
            response.raise_for_status()
            for line in response.iter_lines():
                if not line.startswith("data:"):
                    continue
                payload = line[5:].strip()
                if not payload:
                    continue
                data = json.loads(payload)
                if data.get("text"):
                    answer.append(data["text"])
                if data.get("intent") is not None or data.get("task"):
                    meta = data
    return "".join(answer).strip(), meta


def main() -> int:
    parser = argparse.ArgumentParser(description="Evaluasi aturan jawaban Circlo Assistant.")
    parser.add_argument("--base-url", default=os.getenv("CIRCLO_AI_URL", "http://127.0.0.1:8000"))
    parser.add_argument("--timeout", type=float, default=90.0)
    parser.add_argument("--offline", action="store_true", help="Hanya cek aturan prompt, tanpa memanggil API.")
    args = parser.parse_args()

    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")

    prompt_failures = check_prompt_rules()
    if prompt_failures:
        print("Aturan prompt tidak ditemukan di circlo_ai/prompting.py:")
        for rule in prompt_failures:
            print(f"  - {rule}")
        return 1
    print(f"Aturan prompt OK. Jumlah pertanyaan uji: {len(CASES)}.")

    if args.offline:
        print("Mode offline: tidak memanggil API.")
        return 0

    failures = 0
    for index, case in enumerate(CASES, start=1):
        try:
            answer, meta = ask(args.base_url, case["text"], args.timeout)
        except Exception as exc:
            print(f"[{index:02d}] ERROR {case['text']}")
            print(f"     {exc}")
            print("     Pastikan server berjalan: uvicorn circlo_api:app --host 127.0.0.1 --port 8000")
            return 2

        problems = check_answer(case, answer, meta)
        status = "PASS" if not problems else "FAIL"
        if problems:
            failures += 1
        print(f"[{index:02d}] {status} {case['text']}")
        if problems:
            for problem in problems:
                print(f"     - {problem}")
            print(f"     jawaban: {answer[:300]}")

    total = len(CASES)
    print(f"\nSelesai: {total - failures}/{total} lolos.")
    return 1 if failures else 0


if __name__ == "__main__":
    raise SystemExit(main())
