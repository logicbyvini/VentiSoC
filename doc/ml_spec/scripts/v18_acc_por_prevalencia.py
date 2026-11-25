#!/usr/bin/env python3
"""Acurácia do v18 (FP32, limiar calibrado tau=+0,1495) reponderada pela proporção de FA de cada conjunto:
Acc(p) = p*Se + (1-p)*Sp, com Se/Sp do teste do v18 (metrics/v18_DualLead_ApplesToApples/medical_metrics.txt).
NÃO é avaliação nos dados do artigo: mostra só quanto a acurácia muda com a prevalência mantendo Se e Sp.
Verificação: com p do nosso teste (2659/6638) reproduz a acurácia medida (88,37 %)."""
import math
SE, SP = 93.16, 85.17           # medical_metrics.txt (v18), limiar tau
conj = {"nosso teste v18 (AFDB, 5 pacientes)": 2659/6638,
        "artigo: 6 bases, divisao por segmento (Tab. V)": 287306/(287306+173999),
        "artigo: AFDB (Tab. V)": 138376/(138376+2555),
        "artigo: ADB 8 registros, por registro (Tab. V/XII)": 3596/(3596+2200),
        "artigo: LTAF (Tab. V)": 108049/(108049+143116)}
print(f"G-Mean v18 (independe da prevalencia) = {math.sqrt(SE*SP):.2f}")
for k, p in conj.items():
    print(f"{k:55s} p_FA={p:.4f}  Acc_v18(p)={p*SE+(1-p)*SP:.2f}")
