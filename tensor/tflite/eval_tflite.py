# eval_tflite.py

import time
import argparse
import numpy as np
import tensorflow as tf

from pathlib import Path
from sklearn.metrics import confusion_matrix, classification_report

from tensorflow.keras.preprocessing.image import ImageDataGenerator

# ----------------------------
# Argument parsing
# ----------------------------
parser = argparse.ArgumentParser(
    description="Evaluate .h5 and .tflite models on test set"
)
parser.add_argument("--h5", required=True, help="Path to trained .h5 model")
parser.add_argument("--tflite", required=True, help="Path to TFLite model")
parser.add_argument(
    "--data", default="data/test", help="Path to test dataset (default: data/test)"
)
parser.add_argument(
    "--img-size", type=int, default=300, help="Input image size (default: 300)"
)
parser.add_argument(
    "--batch-size", type=int, default=16, help="Batch size for evaluation"
)
args = parser.parse_args()

# ----------------------------
# Data Generator
# ----------------------------
IMG_SZ = (args.img_size, args.img_size)
BS = args.batch_size

datagen = ImageDataGenerator(rescale=1.0 / 255)

test_gen = datagen.flow_from_directory(
    args.data,
    target_size=IMG_SZ,
    class_mode="binary",
    batch_size=BS,
    shuffle=False,
    classes=["nodog", "dog"],
)

true_labels = test_gen.classes
class_names = ["nodog", "dog"]

# ----------------------------
# Evaluate H5 model
# ----------------------------
print("\n==== Evaluating Keras (.h5) Model ====")
h5_model = tf.keras.models.load_model(args.h5)

start = time.time()
loss, acc = h5_model.evaluate(test_gen, verbose=0)
end = time.time()

h5_preds = (h5_model.predict(test_gen, verbose=0)[:, 0] > 0.5).astype(int)

print(f"H5 Model Accuracy: {acc:.4f}, Loss: {loss:.4f}")
print(f"H5 Inference Time: {(end - start):.2f} sec")
print("Confusion Matrix (H5):")
print(confusion_matrix(true_labels, h5_preds))
print("\nClassification Report (H5):")
print(classification_report(true_labels, h5_preds, target_names=class_names))

# ----------------------------
# Evaluate TFLite model
# ----------------------------
print("\n==== Evaluating TFLite Model ====")

interpreter = tf.lite.Interpreter(model_path=args.tflite)
interpreter.allocate_tensors()

input_details = interpreter.get_input_details()
output_details = interpreter.get_output_details()

print("TFLite Input:", input_details)
print("TFLite Output:", output_details)

# Run inference
tflite_preds = []
start = time.time()

for i in range(len(test_gen)):
    batch_x, _ = test_gen[i]
    for img in batch_x:
        img = np.expand_dims(img, axis=0).astype(input_details[0]["dtype"])

        interpreter.set_tensor(input_details[0]["index"], img)
        interpreter.invoke()
        output = interpreter.get_tensor(output_details[0]["index"])[0][0]
        tflite_preds.append(1 if output > 0.5 else 0)

end = time.time()
tflite_preds = np.array(tflite_preds[: len(true_labels)])  # trim excess if needed

acc_tflite = np.mean(tflite_preds == true_labels)

print(f"TFLite Model Accuracy: {acc_tflite:.4f}")
print(f"TFLite Inference Time: {(end - start):.2f} sec")
print("Confusion Matrix (TFLite):")
print(confusion_matrix(true_labels, tflite_preds))
print("\nClassification Report (TFLite):")
print(classification_report(true_labels, tflite_preds, target_names=class_names))
