# convert_to_tflite.py

import argparse
import tensorflow as tf
from pathlib import Path

# ----------------------------
# Argument parsing
# ----------------------------
parser = argparse.ArgumentParser(
    description="Convert Keras .h5 model to TFLite format."
)
parser.add_argument("--h5", required=True, help="Path to input .h5 model file.")
parser.add_argument(
    "--out", required=True, help="Output filename (saved inside exports/)."
)
parser.add_argument(
    "--float16",
    action="store_true",
    help="Enable float16 quantization (default: False).",
)
args = parser.parse_args()

# ----------------------------
# Load Keras model
# ----------------------------
h5_path = Path(args.h5)
if not h5_path.exists():
    raise FileNotFoundError(f"Input model not found: {h5_path}")

print(f"Loading model from {h5_path} ...")
model = tf.keras.models.load_model(h5_path)

# ----------------------------
# Convert to TFLite
# ----------------------------
converter = tf.lite.TFLiteConverter.from_keras_model(model)
converter.optimizations = [tf.lite.Optimize.DEFAULT]

# Add this before converting
print("Model input details:")
for i, layer in enumerate(model.inputs):
    print(f" Input {i}: shape={layer.shape}, dtype={layer.dtype}")

print("Model output details:")
for i, layer in enumerate(model.outputs):
    print(f" Output {i}: shape={layer.shape}, dtype={layer.dtype}")

# If float16 enabled
if args.float16:
    converter.target_spec.supported_types = [tf.float16]
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    converter.target_spec.supported_ops = [tf.lite.OpsSet.TFLITE_BUILTINS]  # Add this

print("Converting to TFLite...")
tflite_model = converter.convert()

# ----------------------------
# Save TFLite model inside exports/
# ----------------------------

# args.out is whatever the user provides
out_path = Path(args.out).expanduser().resolve()  # absolute path, resolves ../ or ~
out_path.parent.mkdir(parents=True, exist_ok=True)  # create parent folders if missing

with open(out_path, "wb") as f:
    f.write(tflite_model)

print(f"Saved model to {out_path}")
