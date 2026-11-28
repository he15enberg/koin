"""Fetch the public SMS datasets used by tools/bench.py into external/datasets/ (not committed).

    python tools/download_datasets.py

Sources (licences and data quality: docs/datasets.md):
  GitHub (MIT): harshsingh-io/indian-bank-sms-parser, manojrajm/KaasuPilot, akshar2324/txnparse, Anshul-Amin/tiny-aya-sms-extract
  Hugging Face: finndot/finnai-slm-data-v4 (Apache-2.0, synthetic), Meowniece/tiny-aya-sms-extract-v2-data (CC-BY-4.0, synthetic)
"""
import os
import subprocess
import urllib.request

ROOT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "external", "datasets")
GITHUB = ["harshsingh-io/indian-bank-sms-parser", "manojrajm/KaasuPilot", "akshar2324/txnparse", "Anshul-Amin/tiny-aya-sms-extract"]
HF = {
    "hf_finndot_v4": ("finndot/finnai-slm-data-v4", ["README.md", "train.jsonl", "val.jsonl", "test.jsonl", "val_sms.jsonl", "test_sms.jsonl"]),
    "hf_tinyaya": ("Meowniece/tiny-aya-sms-extract-v2-data",
                   ["README.md", "data/challenge_set.jsonl", "data/dev.jsonl", "data/test_id.jsonl", "data/test_ood.jsonl", "data/train.jsonl"]),
}


def main():
    os.makedirs(ROOT, exist_ok=True)
    for repo in GITHUB:
        dest = os.path.join(ROOT, repo.replace("/", "_"))
        if not os.path.isdir(dest):
            print("clone", repo)
            subprocess.run(["git", "clone", "-q", "--depth", "1", f"https://github.com/{repo}", dest], check=True)
    for folder, (ds, files) in HF.items():
        for f in files:
            dest = os.path.join(ROOT, folder, f)
            if os.path.exists(dest):
                continue
            os.makedirs(os.path.dirname(dest), exist_ok=True)
            print("download", ds, f)
            urllib.request.urlretrieve(f"https://huggingface.co/datasets/{ds}/resolve/main/{f}", dest)
    print("done:", ROOT)


if __name__ == "__main__":
    main()
