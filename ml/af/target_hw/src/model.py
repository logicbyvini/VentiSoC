"""
File: model.py

Title: Hardware-Aware 1D-CNN Architecture for Atrial Fibrillation Detection

Author: Vinícius Eduardo Lopes da Silva

Topic: Model Topology & ASIC Hardware Mapping (AFIB_ASIC_MICRO_)
    Defines the compact 1D Convolutional Neural Network (`AFib_ASIC`) adapted
    from Nabasmita Phukan's reference architecture for a TSMC 65nm LP ASIC
    implementation (`afib_target_top`, ~921 trainable parameters).

    - *Spatial Progression (`1500 -> 500 -> 166 -> 55`)*:
      Given a 25 s ECG window sampled at 60 Hz (`[Batch, 1, 1500]`):
        1. Block 1 (`Conv1d` + `MaxPool1d(3, 3)`): `1500 -> 500` (exact).
        2. Block 2 (`Conv1d` + `MaxPool1d(3, 3)`): `500 -> 166` (2 trailing samples discarded).
        3. Block 3 (`Conv1d` + `MaxPool1d(3, 3)`): `166 -> 55` (1 trailing sample discarded).
    - *Hardware-Aware Mapping*:
        1. `padding=2` across all `Conv1d` layers maps to zero-initialized Line
           Buffers ($K=5$) plus 2 trailing zero-flush cycles per layer in RTL.
        2. `BatchNorm1d` layers are algebraically folded offline into the
           preceding `Conv1d` weights ($W_{fold}$) and biases ($b_{fold}$).
        3. `AdaptiveAvgPool1d(1)` over $N_{spatial}=55$ is implemented in RTL
           as a 55-cycle sum followed by an arithmetic right shift (`>> 6`,
           dividing by 64) to remain within INT8 bounds for the $8\times8$
           Folded MAC; `fc` weights are pre-scaled by $64/55$ during offline
           quantization export.
        4. `forward()` returns raw logits (no `Sigmoid`) for `BCEWithLogitsLoss`
           training, matching the RTL classifier rule `pred_out = ~acc_msb`.

See Also:
    - PyTorch Conv1d: https://docs.pytorch.org/docs/stable/generated/torch.nn.Conv1d.html
    - PyTorch MaxPool1d: https://docs.pytorch.org/docs/stable/generated/torch.nn.MaxPool1d.html
    - PyTorch AdaptiveAvgPool1d: https://docs.pytorch.org/docs/stable/generated/torch.nn.AdaptiveAvgPool1d.html
"""

import torch
import torch.nn as nn


class AFib_ASIC(nn.Module):
    """
    Class: AFib_ASIC

    Ultra-compact 3-block 1D Convolutional Neural Network for binary Atrial
    Fibrillation (AFib) vs. Normal Sinus Rhythm classification.

    Designed for time-multiplexed Folded MAC execution (`8x8 -> 21-bit`) under
    symmetric INT8 Post-Training Quantization (PTQ) and offline Batch
    Normalization folding.

    Variables:
        conv1 (nn.Conv1d): Block 1 convolution (`1 -> 4` channels, `kernel_size=5`, `padding=2`).
        bn1 (nn.BatchNorm1d): Block 1 BatchNorm over 4 channels (folded offline into `conv1`).
        relu1 (nn.ReLU): Block 1 ReLU activation (MSB-clamp mux in RTL).
        pool1 (nn.MaxPool1d): Block 1 downsampling (`kernel_size=3`, `stride=3`; `1500 -> 500`).

        conv2 (nn.Conv1d): Block 2 convolution (`4 -> 8` channels, `kernel_size=5`, `padding=2`).
        bn2 (nn.BatchNorm1d): Block 2 BatchNorm over 8 channels (folded offline into `conv2`).
        relu2 (nn.ReLU): Block 2 ReLU activation.
        pool2 (nn.MaxPool1d): Block 2 downsampling (`kernel_size=3`, `stride=3`; `500 -> 166`).

        conv3 (nn.Conv1d): Block 3 convolution (`8 -> 16` channels, `kernel_size=5`, `padding=2`).
        bn3 (nn.BatchNorm1d): Block 3 BatchNorm over 16 channels (folded offline into `conv3`).
        relu3 (nn.ReLU): Block 3 ReLU activation.
        pool3 (nn.MaxPool1d): Block 3 downsampling (`kernel_size=3`, `stride=3`; `166 -> 55`).

        global_avg_pool (nn.AdaptiveAvgPool1d): Global Average Pooling (`55 -> 1` per channel).
        dropout (nn.Dropout): Regularization layer applied before `fc` (inactive in `eval()`).
        fc (nn.Linear): Final linear classifier (`16 -> 1` raw logit).
    """

    def __init__(self, dropout_rate=0.25, channels=(4, 8, 16)):
        """
        Method: __init__

        Instantiates the three convolutional-pooling blocks, global average
        pooling, dropout regularization, and linear classification head.

        Parameters:
            dropout_rate (float, optional): Dropout probability applied to the
                pooled feature vector during training. Defaults to `0.25`.
            channels (tuple[int, int, int], optional): Output channels of the
                three Conv1d blocks. Defaults to `(4, 8, 16)`, the v18 ASIC
                topology (921 parameters). Other widths are used only by the
                floating-point `optim_sw` experiment (`ml/af/optim_sw/`); kernel,
                padding, pooling, BN, GAP and the 1-output head are unchanged.
        """
        super(AFib_ASIC, self).__init__()
        c1, c2, c3 = (int(c) for c in channels)

        # Bloco 1: [B, 1, 1500] -> [B, 4, 500]
        self.conv1 = nn.Conv1d(in_channels=1, out_channels=c1, kernel_size=5, stride=1, padding=2)
        self.bn1 = nn.BatchNorm1d(c1)
        self.relu1 = nn.ReLU()
        self.pool1 = nn.MaxPool1d(kernel_size=3, stride=3)

        # Bloco 2: [B, 4, 500] -> [B, 8, 166]
        self.conv2 = nn.Conv1d(in_channels=c1, out_channels=c2, kernel_size=5, stride=1, padding=2)
        self.bn2 = nn.BatchNorm1d(c2)
        self.relu2 = nn.ReLU()
        self.pool2 = nn.MaxPool1d(kernel_size=3, stride=3)

        # Bloco 3: [B, 8, 166] -> [B, 16, 55]
        self.conv3 = nn.Conv1d(in_channels=c2, out_channels=c3, kernel_size=5, stride=1, padding=2)
        self.bn3 = nn.BatchNorm1d(c3)
        self.relu3 = nn.ReLU()
        self.pool3 = nn.MaxPool1d(kernel_size=3, stride=3)

        # Classificador Final (Hardware-Optimized)
        self.global_avg_pool = nn.AdaptiveAvgPool1d(1)
        self.dropout = nn.Dropout(dropout_rate)
        self.fc = nn.Linear(in_features=c3, out_features=1)

    def forward(self, x):
        """
        Method: forward

        Executes the forward inference pass through the 3-block 1D-CNN and
        linear classifier.

        Parameters:
            x (torch.Tensor): Preprocessed single-channel ECG batch tensor of
                shape `(Batch, 1, 1500)`.

        Returns:
            torch.Tensor: Unnormalized classification logits of shape `(Batch, 1)`,
                where values `>= 0` correspond to AFib (`1`) and `< 0` to Normal (`0`).
        """
        x = self.conv1(x)
        x = self.bn1(x)
        x = self.relu1(x)
        x = self.pool1(x)

        x = self.conv2(x)
        x = self.bn2(x)
        x = self.relu2(x)
        x = self.pool2(x)

        x = self.conv3(x)
        x = self.bn3(x)
        x = self.relu3(x)
        x = self.pool3(x)

        x = self.global_avg_pool(x)
        x = self.dropout(x)
        x = torch.flatten(x, 1)
        x = self.fc(x)

        return x
