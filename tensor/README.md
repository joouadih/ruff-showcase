# [Showcase] RUFF - Dog Identifier 🐶🔍

This repository explores a **mobile-efficient model** that predicts whether a dog exists in an image. The aim is to deploy a **TFLite-compatible model** that runs smoothly on mobile devices, enabling real-time validation before users create dog profiles.  

The idea is inspired by the playful concept of *“Hotdog or Not”* ([*Silicon Valley - Jian Yangs hotdog app*](https://www.youtube.com/watch?v=tWwCK95X6go)). A simple, fun classifier, but with a practical use-case for the Ruff matchmaking platform.  

Inspired by peers at **MDU (Mälardalens University)** to make use of **pre-trained backbones** rather than training a model from scratch, saving time and computational resources while benefiting from trained and proven feature extraction capabilities.  

---

## 📖 Architecture

The dog detection model uses the following architectural pipeline:


- **Backbone**: Pre-trained ResNet50 extracts rich feature maps.  
- **Depthwise Conv**: Efficiently performs spatial convolution per channel.  
- **SSD Heads** *(Single Shot Detector)*: Predicts object locations and class probabilities.  

This approach combines robust feature extraction with lightweight detection, making it suitable for mobile deployment.



🧩 There is a research version described at [Depthwise & Pointwise SSD-Heads](README_RESEARCH.md)

🔬 Explore the detailed [Experiment results](README_EXPERIMENT.md)

---

## 📋 Pipeline Overview

The ML pipeline consists of four main stages:

1. **📂 Dataset Processing** - Download and prepare your data
2. **🏋️ Model Training & Evaluation** - Train your ML model
3. **🔄 Model Conversion** - Convert to mobile-friendly TFLite format
4. **✅ Performance Evaluation** - Compare original vs. TFLite model performance

---

## 🚀 Getting Started

### Step 1: 📂 Download & Process Dataset

Start by preparing your dataset for training:

```bash
python process_dataset.py
```

This script will:
- Download the required datasets
- Process and format data for training
- Create the necessary directory structure

### Step 2: 🏋️ Train & Evaluate Model

Train your machine learning model with customizable parameters:

```bash
python train_eval.py --epochs 100
```

#### 🎛️ Available Options:

| Parameter | Description | Default |
|-----------|-------------|---------|
| `--test-only` | Skip training, only evaluate existing model | `False` |
| `--epochs N` | Number of training epochs | `100` |
| `--research` | Enable research/experimental model | `False` |

#### 📝 Examples:
```bash
# Quick training with 50 epochs
python train_eval.py --epochs 50

# Only evaluate existing model
python train_eval.py --test-only

# Research mode with extended training
python train_eval.py --epochs 200 --research
```

### Step 3: 🔄 Convert Model to TFLite

Convert your trained model to TensorFlow Lite format for mobile deployment:

```bash
python tflite/convert_tflite.py --h5 path/to/model.h5 --out model.tflite
```

#### 🎛️ Available Options:

| Parameter | Description | Default |
|-----------|-------------|---------|
| `--h5` | Path to input .h5 model file | **Required** |
| `--out` | Output filename (saved in exports/) | **Required** |
| `--float16` | Enable float16 quantization for smaller file size | `False` |

#### 📝 Examples:
```bash
# Basic conversion
python tflite/convert_tflite.py --h5 exports/model_epoch50.h5 --out model_epoch50.tflite

# With float16 quantization (smaller file, with reduced precision)
python tflite/convert_tflite.py --h5 exports/model_epoch50.h5 --out model_epoch50.tflite --float16
```

> **💡 Note:** Converted models are automatically saved in the `exports/` folder.

### Step 4: ✅ Evaluate TFLite Model

Compare the performance of your original model against the TFLite version:

```bash
python eval_tflite.py --h5 path/to/model.h5 --tflite path/to/model.tflite
```

#### 🎛️ Available Options:

| Parameter | Description | Default |
|-----------|-------------|---------|
| `--h5` | Path to trained .h5 model | **Required** |
| `--tflite` | Path to TFLite model | **Required** |
| `--data` | Path to test dataset | `data/test` |
| `--img-size` | Input image size for evaluation | `300` |
| `--batch-size` | Batch size for evaluation | `16` |

#### 📝 Examples:
```bash
# Basic evaluation
python eval_tflite.py --h5 exports/model_epoch50.h5 --tflite exports/model_epoch50.tflite

# Custom test data and image size
python eval_tflite.py --h5 exports/model.h5 --tflite exports/model.tflite --data custom/test/path --img-size 224

# Larger batch size for faster evaluation
python eval_tflite.py --h5 exports/model.h5 --tflite exports/model.tflite --batch-size 32
```

---

## 📊 Expected Output Structure

After running the complete pipeline, your project structure should look like this:

```
ruff-matchmaking/
├── 📁 data/
│   ├── train/
│   ├── test/
│   └── validation/
├── 📁 exports/
│   ├── model_epoch50.h5
│   └── model_epoch50.tflite
├── 📁 tflite/
│   └── convert_tflite.py
├── process_dataset.py
├── train_eval.py
├── eval_tflite.py
└── requirements.txt
```


---

## ⚠️ Notes

- The TFLite model **cannot make use of XNNPACK** because it uses **ResNet50** as the backbone. XNNPACK is designed to **greatly accelerate floating-point inference**, but some complex architectures like ResNet50 may not fully support it, so enabling it could lead to compatibility issues or no performance gain.


---

## 📚 Related Work

* **MobileNets: Efficient Convolutional Networks for Mobile Vision Applications**
  Howard et al., 2017 — [arXiv:1704.04861](https://arxiv.org/abs/1704.04861)

* **Network Decoupling: From Regular to Depthwise Separable Convolutions**
  Guo et al., 2018 — [arXiv:1808.05517](https://arxiv.org/abs/1808.05517)
  *Includes experiments with SSD300 using decoupled convolutions.*

---

## 📌 Citation

If you use this repository in your research, please cite the relevant papers above and reference this work-in-progress exploration.
