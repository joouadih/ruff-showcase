import os, shutil, random, urllib.request, zipfile, tarfile
from pathlib import Path
import subprocess

BASE = Path("data")
DOWNLOADS = Path("downloads")
(TRAIN, VAL, TEST) = (BASE / "train", BASE / "val", BASE / "test")
KAGGLE_JSON = Path("kaggle.json")


def setup_dirs():
    for d in (TRAIN, VAL, TEST):
        (d / "dog").mkdir(parents=True, exist_ok=True)
        (d / "nodog").mkdir(parents=True, exist_ok=True)
    DOWNLOADS.mkdir(exist_ok=True)


def download_and_extract(url, dest, keep_download=True):
    local = DOWNLOADS / Path(url).name
    if not local.exists():
        print(f"📥 Downloading {url}")
        urllib.request.urlretrieve(url, local)

    # Get full suffix (e.g., '.tar.gz')
    suffix = "".join(local.suffixes)

    if suffix == ".zip":
        with zipfile.ZipFile(local, "r") as z:
            z.extractall(dest)
    elif suffix in (".tgz", ".tar.gz", ".tar"):
        with tarfile.open(local, "r:*") as t:
            t.extractall(dest)
    else:
        raise ValueError(f"Unsupported format: {local}")

    return dest


def download_from_kaggle(dataset, dest):
    assert KAGGLE_JSON.exists(), "❌ Place kaggle.json in script dir."
    os.environ["KAGGLE_CONFIG_DIR"] = str(KAGGLE_JSON.parent)
    dest.mkdir(parents=True, exist_ok=True)
    print(f"📡 Downloading {dataset} from Kaggle...")
    subprocess.run(
        ["kaggle", "datasets", "download", "-d", dataset, "-p", str(dest), "--unzip"],
        check=True,
    )


def cleanup_dirs(*dirs):
    for d in dirs:
        if d.exists():
            shutil.rmtree(d)


def get_all_images_safe(root_dir, exts=(".jpg", ".jpeg", ".png")):
    imgs = []
    for p in Path(root_dir).rglob("*"):
        try:
            if p.is_file() and p.suffix.lower() in exts:
                imgs.append(p)
        except PermissionError:
            print(f"Skip (Permission): {p}")
    return imgs


def split_and_copy(images, label):
    random.shuffle(images)
    n = len(images)
    train_i, val_i = int(0.7 * n), int(0.85 * n)
    for split, dst in zip(
        (images[:train_i], images[train_i:val_i], images[val_i:]), (TRAIN, VAL, TEST)
    ):
        for img in split:
            dest = dst / label / img.name
            dest.parent.mkdir(parents=True, exist_ok=True)
            try:
                shutil.copy(img, dest)
            except PermissionError:
                print(f"⚠️ Skip copy (Permission): {img}")


def prepare_dataset():
    setup_dirs()

    # 1) Stanford Dogs (select small sample)
    stanford_url = "http://vision.stanford.edu/aditya86/ImageNetDogs/images.tar"
    extracted = download_and_extract(stanford_url, BASE / "stanford_dogs")
    dog_imgs = get_all_images_safe(BASE / "stanford_dogs/Images")
    split_and_copy(dog_imgs[:2000], "dog")
    cleanup_dirs(BASE / "stanford_dogs")

    # 2) ImageWoof
    extracted = download_and_extract(
        "https://s3.amazonaws.com/fast-ai-imageclas/imagewoof2.tgz", BASE / "imagewoof"
    )
    imgs = get_all_images_safe(BASE / "imagewoof")
    split_and_copy(imgs, "dog")
    cleanup_dirs(BASE / "imagewoof")

    # 3) KTH Animals (no-dog)
    kth_url = "https://www.csc.kth.se/~heydarma/datasets/animal_database.tar.gz"
    extracted = download_and_extract(kth_url, BASE / "kth_animals")
    nodog_imgs = get_all_images_safe(BASE / "kth_animals")  # treat all as nodog
    split_and_copy(nodog_imgs, "nodog")
    cleanup_dirs(BASE / "kth_animals")

    # 4) Kaggle sets (Need Key)(Has not been tested)
    if False:
        kaggle_sets = {
            "jessicali9530/stanford-dogs-dataset": ("stanford_kaggle", "dog"),
            "alessiocorrado99/animals10": ("animals10", "nodog"),
        }

        for ds, (folder, label) in kaggle_sets.items():
            dest = BASE / folder
            download_from_kaggle(ds, dest)
            all_imgs = get_all_images_safe(dest)
            split_and_copy(all_imgs, label)
            cleanup_dirs(dest)

    # Summary
    dn = lambda lbl: sum(1 for d in (TRAIN, VAL, TEST) for _ in (d / lbl).glob("*"))
    print("Done")
    print(f" Dogs: {dn('dog')} | No‑Dogs: {dn('nodog')}")


if __name__ == "__main__":
    prepare_dataset()
