# Writes tb_vectors-format checkpoints for exactly the 32 windows of ecg_vectors.h
import sys, re, numpy as np
sys.path.insert(0, "<home>/Projetos/VentiSoC/ml/af/target_hw/src")
import export_ecg_vectors as ev, afib_golden as ag
from dsp_pipeline import fetch_inter_patient_data
svh, hdr, out = sys.argv[1:4]
params, h32, tag = ev.parse_svh(svh)
idx = [int(m.group(1)) for m in re.finditer(r"\{\s*(\d+)u,", open(hdr).read().split("ecg_samples")[0])]
assert len(idx) == 32
X_train, _, _, _, X_test, y_test, _ = fetch_inter_patient_data(60, 25, return_patient_ids=True)
scale_x = float(np.percentile(np.abs(X_train), 99.95)) / 127.0
x_q = np.clip(np.round(X_test / scale_x), -128, 127).astype(np.int64)
man = ag.write_test_vectors(out, x_q, y_test, [(i, "firmware") for i in idx], params, tag, scale_x=scale_x)
print("FWVEC", man["num_windows"], man["param_hash32"], idx[:6])
