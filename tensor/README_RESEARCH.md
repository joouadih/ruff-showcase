# [Showcase] RUFF - Depthwise & Pointwise SSD 🧩

## 📖 Standard Model

📝 Read [Dog Identifier](README.md) for general overview.

The approach combines robust feature extraction with lightweight detection, making it suitable for mobile deployment. The standard dog detection model uses the following pipeline:


- **Backbone**: Pre-trained ResNet50 extracts rich feature maps.  
- **Depthwise Conv**: Efficiently performs spatial convolution per channel.  
- **SSD Head**: Predicts object locations and class probabilities.  

&nbsp;

# Depthwise & Pointwise SSD-Heads

In this research version , we explore whether the SSD head itself can act as the pointwise convolution stage:

- Essentially, the SSD head replaces the explicit pointwise conv layer.  
- This reduces computation while retaining the ability to detect objects at multiple scales.  

The concept combines two complementary ideas:

1. **Depthwise convolution**: Efficient per-channel spatial filtering.  
2. **SSD head**: Fast, multi-scale object detection.  

By merging these, we aim to create a **mobile-friendly dog detection model** that is both lightweight and accurate.

🔬 Explore the detailed [Experiment results](README_EXPERIMENT.md)

## 📖 Background

### Standard Convolution

A `Conv2D(k×k, filters)` performs both spatial filtering and channel mixing in a single step, but it is computationally expensive:

$$
\text{Params} = k^2 \times C_{in} \times C_{out}
$$

### Depthwise Separable Convolution

Introduced in **MobileNets** (Howard et al., 2017), separable convs split this into:

1. **DepthwiseConv2D**: spatial filtering, one filter per channel.
2. **PointwiseConv2D (1×1)**: mixes channels and adjusts output depth.

$$
\text{Params} = k^2 \times C_{in} + C_{in} \times C_{out}
$$

This can dramatically cut parameters and FLOPs.

### SSD Heads

In **Single Shot MultiBox Detector (SSD)**, each feature map location predicts:

* Class confidence scores for each object category
* Bounding box offsets (4 values: center x, center y, width, height)

This is implemented using a simple `Conv2D(3×3, num_anchors × (num_classes + 4))` layer, where the `4` corresponds to the bounding box coordinates predicted for each anchor.

---

## 🧩 Idea

Instead of always doing:

```
DepthwiseConv2D → 1×1 Conv2D (pointwise) → SSD Head (3×3 Conv2D)
```

We explore whether:

```
DepthwiseConv2D → SSD Head (3×3 Conv2D)
```

is sufficient — essentially letting the SSD head itself act as the channel mixing / projection stage.

This potentially reduces computation further, at the risk of some expressivity loss.

---

## 📚 Related Work

* **MobileNets: Efficient Convolutional Networks for Mobile Vision Applications**
  Howard et al., 2017 — [arXiv:1704.04861](https://arxiv.org/abs/1704.04861)

* **Network Decoupling: From Regular to Depthwise Separable Convolutions**
  Guo et al., 2018 — [arXiv:1808.05517](https://arxiv.org/abs/1808.05517)
  *Includes experiments with SSD300 using decoupled convolutions.*

* **Fast Depthwise Separable Convolution for Embedded Systems**
  Wu et al., ICONIP 2018 — explores separable convs in detection heads.

* **MobileDets: Searching for Object Detection Architectures for Mobile Accelerators**
  Chen et al., CVPR 2021 — [arXiv:2004.14525](https://arxiv.org/abs/2004.14525)
  *Shows architecture search can favor a mix of depthwise and regular convolutions.*

---

## 🔬 Research Question

* Can SSD heads act as effective **pointwise projections** following a depthwise convolution?
* What is the trade-off between **accuracy** and **parameter efficiency**?


---

## 🚀 Next Steps

* further benchmark both designs (with and without intermediate pointwise conv).
* Compare mAP, FLOPs, latency.
* Explore lightweight datasets (VOC, COCO-lite).
* Regression (for bounding boxes)
* How does this interact with different backbones (ResNet, MobileNet, EfficientNet)?

---

## 📌 Citation

If you use this repository in your research, please cite the relevant papers above and reference this work-in-progress exploration.
