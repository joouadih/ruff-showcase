# dog_model.py

import tensorflow as tf
from tensorflow.keras.layers import (
    Input,
    Conv2D,
    DepthwiseConv2D,
    BatchNormalization,
    ReLU,
    Reshape,
)
from tensorflow.keras.models import Model
from tensorflow.keras.applications import ResNet50


def ds_conv(x, pw_filters, kernel=3, strides=1):
    x = DepthwiseConv2D(kernel_size=kernel, strides=strides, padding="same")(x)
    x = BatchNormalization()(x)
    x = ReLU()(x)
    # Pointwise conv
    x = Conv2D(pw_filters, kernel_size=1, padding="same")(x)
    x = BatchNormalization()(x)
    x = ReLU()(x)
    return x


def ssd_head(x, num_anchors=6, num_classes=1):
    c = ds_conv(x, 256)

    c = Conv2D(num_anchors * num_classes, 3, padding="same")(c)
    c = Reshape((-1, num_classes))(c)

    c = tf.keras.layers.Activation("sigmoid")(c)
    c = tf.keras.layers.GlobalMaxPooling1D()(c)
    return c


def build_model(input_shape=(300, 300, 3), num_classes=1):
    inp = Input(shape=input_shape)
    backbone = ResNet50(weights="imagenet", include_top=False, input_tensor=inp)
    for layer in backbone.layers:
        layer.trainable = False

    fmap = backbone.get_layer("conv4_block6_out").output
    confidences = ssd_head(fmap, num_anchors=6, num_classes=num_classes)
    return Model(inputs=inp, outputs=confidences)
