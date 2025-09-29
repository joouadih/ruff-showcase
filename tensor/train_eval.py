# train_eval.py

import os, random, argparse
import numpy as np

import matplotlib.pyplot as plt
import tensorflow as tf

from pathlib import Path
from sklearn.metrics import confusion_matrix, ConfusionMatrixDisplay

from tensorflow.keras.preprocessing.image import ImageDataGenerator
from tensorflow.keras.callbacks import ModelCheckpoint

# ----------------------------
# Argument parsing
# ----------------------------
parser = argparse.ArgumentParser()
parser.add_argument(
    "--test-only", action="store_true", help="Only evaluate the model, skip training."
)
parser.add_argument(
    "--epochs", type=int, default=100, help="Number of epochs (default: 100)"
)
parser.add_argument(
    "--research", action="store_true", help="'Research' version (default: False)"
)
args = parser.parse_args()

# ----------------------------
# Argument Configurations
# ----------------------------
IS_TEST_ONLY = args.test_only if args.test_only else False
IS_RESEARCH = args.research if args.research else False
EPOCHS = args.epochs if args.epochs else 100  # Should be defaulted by argument parser

# ----------------------------
# Paths and constants
# ----------------------------
DATA_BASE = Path("data")
(TRAIN, VAL, TEST) = (DATA_BASE / "train", DATA_BASE / "val", DATA_BASE / "test")
IMG_SZ = (300, 300)
BS = 16

PRED_THRESHOLD = 0.5

# Configurations
RESULT_BASE = Path("results")
if not RESULT_BASE.exists():
    RESULT_BASE.mkdir(exist_ok=True)

MODEL_BASE = Path("checkpoints")
if not MODEL_BASE.exists():
    MODEL_BASE.mkdir(exist_ok=True)

if IS_RESEARCH:
    from models.dog_model_research import build_model

    MODEL_PATH = str(MODEL_BASE / "dog_research_ssd.h5")
else:
    from models.dog_model import build_model

    MODEL_PATH = str(MODEL_BASE / "dog_ssd.h5")

# ----------------------------
# Data Generators
# ----------------------------
augment = ImageDataGenerator(
    rescale=1.0 / 255,
    rotation_range=20,
    zoom_range=0.2,
    width_shift_range=0.1,
    height_shift_range=0.1,
    horizontal_flip=True,
)
# Normalization without augmentation
base_noaug = ImageDataGenerator(rescale=1.0 / 255)

train_gen = augment.flow_from_directory(
    TRAIN,
    target_size=IMG_SZ,
    class_mode="binary",
    batch_size=BS,
    classes=["nodog", "dog"],
)
val_gen = base_noaug.flow_from_directory(
    VAL,
    target_size=IMG_SZ,
    class_mode="binary",
    batch_size=BS,
    classes=["nodog", "dog"],
)
test_gen = base_noaug.flow_from_directory(
    TEST,
    target_size=IMG_SZ,
    class_mode="binary",
    batch_size=BS,
    shuffle=False,
    classes=["nodog", "dog"],
)

# Count images
train_counts = {cls: len(list((TRAIN / cls).glob("*"))) for cls in ["nodog", "dog"]}
val_counts = {cls: len(list((VAL / cls).glob("*"))) for cls in ["nodog", "dog"]}
test_counts = {cls: len(list((TEST / cls).glob("*"))) for cls in ["nodog", "dog"]}

# ----------------------------
# Build Model
# ----------------------------
model = build_model(input_shape=(*IMG_SZ, 3))
model.compile(optimizer="adam", loss="binary_crossentropy", metrics=["accuracy"])

# ----------------------------
# Training
# ----------------------------
if not IS_TEST_ONLY:
    cp = ModelCheckpoint(MODEL_PATH, save_best_only=True, monitor="val_accuracy")
    hist = model.fit(train_gen, validation_data=val_gen, epochs=EPOCHS, callbacks=[cp])

    # Save accuracy plot
    plt.figure()
    plt.plot(hist.history["accuracy"], label="Train Accuracy")
    plt.plot(hist.history["val_accuracy"], label="Val Accuracy")
    plt.legend()
    plt.title("Training/Validation Accuracy")
    plt.savefig(RESULT_BASE / "accuracy_plot.png")
    plt.close()

    # Save loss plot
    plt.figure()
    plt.plot(hist.history["loss"], label="Train Loss")
    plt.plot(hist.history["val_loss"], label="Val Loss")
    plt.legend()
    plt.title("Training/Validation Loss")
    plt.savefig(RESULT_BASE / "loss_plot.png")
    plt.close()

    # Save training log
    training_log_file = RESULT_BASE / "training_log.txt"
    with open(training_log_file, "w") as f:
        f.write("==== Training History ====\n\n")
        for epoch in range(len(hist.history["accuracy"])):
            f.write(
                f"Epoch {epoch+1}: Train Loss={hist.history['loss'][epoch]:.4f}, "
                f"Val Loss={hist.history['val_loss'][epoch]:.4f}, "
                f"Train Acc={hist.history['accuracy'][epoch]:.4f}, "
                f"Val Acc={hist.history['val_accuracy'][epoch]:.4f}\n"
            )

# ----------------------------
# Evaluation & Test Inference
# ----------------------------
print("Loading model weights from:", MODEL_PATH)
model.load_weights(MODEL_PATH)
loss, acc = model.evaluate(test_gen)
print(f"Test Accuracy: {acc:.4f}")

# Confusion matrix
preds = model.predict(test_gen)
pred_labels = (preds[:, 0] > PRED_THRESHOLD).astype(int)
true_labels = test_gen.classes
class_names = ["nodog", "dog"]
cm = confusion_matrix(true_labels, pred_labels, labels=[0, 1])

# Save confusion matrix plot
disp = ConfusionMatrixDisplay(confusion_matrix=cm, display_labels=class_names)
disp.plot(cmap="Blues")
plt.title("Confusion Matrix")
plt.savefig(RESULT_BASE / "confusion_matrix.png")
plt.close()

# Unpack confusion matrix safely
try:
    tn, fp, fn, tp = cm.ravel()
except ValueError:
    tn = fp = fn = tp = 0

# ----------------------------
# Logging test results
# ----------------------------
log_file = RESULT_BASE / "test_results.txt"
with open(log_file, "w") as f:
    f.write("==== Dataset Counts ====\n")
    f.write(f"Train: {train_counts}\n")
    f.write(f"Validation: {val_counts}\n")
    f.write(f"Test: {test_counts}\n\n")

    f.write("==== Test Evaluation ====\n")
    f.write(f"Loss: {loss:.4f}\n")
    f.write(f"Accuracy: {acc:.4f}\n\n")

    f.write("==== Confusion Matrix ====\n")
    f.write(f"TN: {tn}, FP: {fp}, FN: {fn}, TP: {tp}\n\n")

    f.write("==== Sample Predictions ====\n")
    sample_indices = random.sample(
        range(len(test_gen.filepaths)), min(5, len(test_gen.filepaths))
    )
    for idx in sample_indices:
        img_path = test_gen.filepaths[idx]
        img = tf.keras.preprocessing.image.load_img(img_path, target_size=IMG_SZ)
        arr = tf.keras.preprocessing.image.img_to_array(img) / 255.0
        p = float(model.predict(arr[np.newaxis])[0, 0])
        pred = "Dog" if p > PRED_THRESHOLD else "No-Dog"
        true = "Dog" if test_gen.classes[idx] == 1 else "No-Dog"
        f.write(f"{Path(img_path).name} — Predicted: {pred} ({p:.2f}) | True: {true}\n")

        # Save prediction image
        plt.imshow(np.array(img))
        plt.title(f"Predicted: {pred} ({p:.2f}) | True: {true}")
        plt.axis("off")
        plt.savefig(RESULT_BASE / f"{Path(img_path).stem}_prediction.png")
        plt.close()
