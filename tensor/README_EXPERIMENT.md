# [Showcase] RUFF - Depthwise & Pointwise SSD - EXPERIMENT 🧩

This part contains experiments on binary classification of dog images using deep learning models with SSD (Single Shot MultiBox Detector) and Depthwise/Pointwise convolutions.

🧩 The research is described at [Depthwise & Pointwise SSD-Heads](README_RESEARCH.md)

📝 Read [Dog Identifier](README.md) for general overview.

All experiment results, including training plots and confusion matrices, are stored in the `/experiment` folder.

## ⚠️ Limitations

- **Training Duration**  
  Both experiments were only trained for 30 epochs, which is relatively minimal for deep learning models of this scale. Longer training schedules or fine-tuned learning rate schedules might improve generalization and reduce misclassifications.  

- **Comparative Baselines**  
  We did not benchmark against other well-established visual backbones or detection models such as **VGG16, EfficientNet, MobileNet, or Vision Transformers (ViT)**. Including such baselines would strengthen the evaluation and highlight the real-world performance trade-offs.  

- **Dataset Scope**  
  The experiments were restricted to a binary classification task (dog vs. no-dog). Testing on more diverse datasets such as **CIFAR-10, MNIST, or ImageNet subsets** would provide better insights into how well the architecture generalizes across domains.  

- **Deployment Perspective**  
  While results show promising accuracy, no experiments were performed to test the **inference speed or efficiency on resource-constrained devices**, which is often a key motivation for depthwise/pointwise convolutions.  


## Dataset

| Split       | No-Dog | Dog   |
|------------|--------|-------|
| Train      | 2,436  | 10,467|
| Validation | 522    | 2,243 |
| Test       | 522    | 2,244 |

---

## Experiment 1: ResNet50 Backbone → Depthwise & Pointwise → SSD

### Test Evaluation

- **Loss:** 0.2126  
- **Accuracy:** 91.40%  

**Confusion Matrix:**

|          | Pred No-Dog | Pred Dog |
|----------|-------------|----------|
| True No-Dog | 316         | 206      |
| True Dog    | 32          | 2,212    |

**Sample Predictions:**

| Image                         | Predicted        | True       |
|-------------------------------|----------------|-----------|
| 4608.png                      | No-Dog (0.00)   | No-Dog    |
| n02099712_7963.jpg            | Dog (1.00)      | Dog       |
| n02086240_4345.JPEG           | Dog (0.99)      | Dog       |
| n02111889_6249.JPEG           | Dog (0.99)      | Dog       |
| n02112018_5094.jpg            | Dog (0.99)      | Dog       |

**Training History**  

![Loss Plot](./experiment/base/loss_plot.png)  
![Accuracy Plot](./experiment/base/accuracy_plot.png)  
![Confusion Matrix](./experiment/base/confusion_matrix.png)  

---

## Experiment 2: Depthwise → SSD (acting as Pointwise)

### Test Evaluation

- **Loss:** 0.2643  
- **Accuracy:** 90.35%  

**Confusion Matrix:**

|          | Pred No-Dog | Pred Dog |
|----------|-------------|----------|
| True No-Dog | 282         | 240      |
| True Dog    | 27          | 2,217    |

**Sample Predictions:**

| Image                         | Predicted        | True       |
|-------------------------------|----------------|-----------|
| n02089973_1106.jpg            | Dog (0.97)      | Dog       |
| n02105641_10648.JPEG          | Dog (0.93)      | Dog       |
| 6_81.png                       | No-Dog (0.05)   | No-Dog    |
| n02096294_3287.JPEG           | Dog (0.99)      | Dog       |
| 5_20.jpg                       | Dog (0.89)      | No-Dog    |

**Training History**  

![Loss Plot](./experiment/research/loss_plot.png)  
![Accuracy Plot](./experiment/research/accuracy_plot.png)  
![Confusion Matrix](./experiment/research/confusion_matrix.png)  

---

## Observations

- Both models achieve high accuracy (>90%) on test data.
- Experiment 1 (ResNet50 backbone with depthwise & pointwise SSD) achieves slightly higher test accuracy (91.40%) compared to Experiment 2 (90.35%).  
- The confusion matrix indicates that Experiment 1 has fewer false positives and false negatives.  
- Training and validation curves show stable convergence across 30 epochs for both experiments.  

---

## 📚 Related Work

* **Network Decoupling: From Regular to Depthwise Separable Convolutions**
  Guo et al., 2018 — [arXiv:1808.05517](https://arxiv.org/abs/1808.05517)
  *Includes experiments with SSD300 using decoupled convolutions.*

* **Fast Depthwise Separable Convolution for Embedded Systems**
  Wu et al., ICONIP 2018 — explores separable convs in detection heads.

* **MobileDets: Searching for Object Detection Architectures for Mobile Accelerators**
  Chen et al., CVPR 2021 — [arXiv:2004.14525](https://arxiv.org/abs/2004.14525)
  *Shows architecture search can favor a mix of depthwise and regular convolutions.*

---

