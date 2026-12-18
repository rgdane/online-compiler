"""Pre-download model HuggingFace yang dipakai compiler (jalan sekali, cache ke HF_HOME)."""
from huggingface_hub import snapshot_download

MODELS = [
    "sentence-transformers/all-MiniLM-L6-v2",
    "sentence-transformers/paraphrase-multilingual-mpnet-base-v2",
]

for name in MODELS:
    print(f"Prefetch: {name}")
    snapshot_download(repo_id=name)
    print(f"OK: {name}")
