#!/usr/bin/env python3
"""Fase 0: teste de fumaça do hls4ml (compile + predict = csim C++) com a topologia VF em miniatura.
Saída: hls/smoke_phase0/ (dentro de target_hw_v2). Não usa dados reais."""
from pathlib import Path
import numpy as np, torch, torch.nn as nn, hls4ml

ROOT = Path(__file__).resolve().parent.parent
torch.manual_seed(0)
m = nn.Sequential(nn.Conv1d(1, 4, 11, padding=5, bias=False), nn.BatchNorm1d(4), nn.ReLU(), nn.MaxPool1d(5),
                  nn.Conv1d(4, 4, 7, padding=3, bias=False), nn.BatchNorm1d(4), nn.ReLU(), nn.MaxPool1d(5),
                  nn.Conv1d(4, 4, 5, padding=2, bias=False), nn.BatchNorm1d(4), nn.ReLU(), nn.AvgPool1d(40),
                  nn.Flatten(), nn.Linear(4, 3)).eval()
cfg = hls4ml.utils.config_from_pytorch_model(m, input_shape=(1, 1000), granularity="name", backend="Vitis")
cfg["Model"]["Precision"] = "ap_fixed<16,6>"
hm = hls4ml.converters.convert_from_pytorch_model(m, hls_config=cfg, output_dir=str(ROOT / "hls" / "smoke_phase0"),
                                                  part="xc7z020clg400-1", io_type="io_stream", backend="Vitis")
hm.compile()
x = np.random.default_rng(0).standard_normal((8, 1, 1000)).astype(np.float32)
y_t = m(torch.tensor(x)).detach().numpy()
y_h = np.asarray(hm.predict(np.ascontiguousarray(x.transpose(0, 2, 1)))).reshape(8, 3)
print("max|diff|", float(np.abs(y_t - y_h).max()), "argmax iguais", int((y_t.argmax(1) == y_h.argmax(1)).sum()), "/8")
