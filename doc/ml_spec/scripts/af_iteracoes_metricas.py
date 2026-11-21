"""Extrai as métricas de teste de cada versão da FA (somente leitura).

Lê ml/af/target_hw/metrics/<tag>/medical_metrics.txt (formatos PT e EN),
recalcula Se/Sp/Acc a partir da matriz de confusão (conferência), calcula
G-Mean = sqrt(Se*Sp) quando o relatório não o traz (coluna gmean_calc) e
compara com a tabela de doc/ml_docs/af_training_rca/README.md.
Saída: doc/ml_spec/dados/af_iteracoes.csv e resumo no stdout.
Uso: python3 doc/ml_spec/scripts/af_iteracoes_metricas.py  (da raiz do repo)
"""
import csv, math, os, re, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
MET = os.path.join(ROOT, "ml", "af", "target_hw", "metrics")
OUT = os.path.join(ROOT, "doc", "ml_spec", "dados", "af_iteracoes.csv")
README = os.path.join(ROOT, "doc", "ml_docs", "af_training_rca", "README.md")

PAT = {
    "acc": r"(?:Acuracia Global|Global Accuracy):\s*([\d.]+)%",
    "f1": r"F1-Score \(AFib\):\s*([\d.]+)%",
    "se": r"(?:Sensibilidade|Sensitivity):\s*([\d.]+)%",
    "sp": r"(?:Especificidade|Specificity):\s*([\d.]+)%",
    "auc": r"(?:Global ROC-AUC|ROC-AUC Global|AUC[^:\n]*):\s*([\d.]+)%",
    "gmean": r"(?:Medical G-Mean|G-Mean[^:\n]*):\s*([\d.]+)%",
    "thr": r"(?:Threshold|Limiar)[^:\n]*:\s*([\d.]+)",
}
CM = r"\[(?:VP|TP):\s*(\d+)\s*\|\s*FP:\s*(\d+)\s*\|\s*(?:VN|TN):\s*(\d+)\s*\|\s*FN:\s*(\d+)\]"


def parse(path):
    txt = open(path, encoding="utf-8", errors="replace").read()
    head = txt.split("Golden epoch")[0]  # só o cabeçalho (limiar calibrado)
    r = {}
    for k, p in PAT.items():
        m = re.search(p, head)
        r[k] = float(m.group(1)) if m else None
    m = re.search(CM, head)
    if m:
        tp, fp, tn, fn = map(int, m.groups())
        r.update(tp=tp, fp=fp, tn=tn, fn=fn, n=tp + fp + tn + fn,
                 se_cm=100 * tp / (tp + fn), sp_cm=100 * tn / (tn + fp),
                 acc_cm=100 * (tp + tn) / (tp + fp + tn + fn))
    return r


def readme_table():
    rows = {}
    for line in open(README, encoding="utf-8"):
        m = re.match(r"\|\s*\**`([^`]+)`\**\s*\|(.*)", line)
        if m and "%" in line:
            cells = [c.strip().strip("*").replace(" %", "").strip() for c in m.group(2).split("|")]
            rows[m.group(1)] = cells
    return rows


def main():
    tags = sorted(d for d in os.listdir(MET) if os.path.isfile(os.path.join(MET, d, "medical_metrics.txt")))
    rd = readme_table()
    fields = ["tag", "n", "acc", "se", "sp", "f1", "auc", "gmean", "gmean_calc", "thr",
              "tp", "fp", "tn", "fn", "cm_confere", "readme_confere"]
    out = []
    for t in tags:
        r = parse(os.path.join(MET, t, "medical_metrics.txt"))
        gc = math.sqrt(r["se"] * r["sp"]) if r.get("se") is not None and r.get("sp") is not None else None
        ok_cm = all(abs(r[a] - r[b]) < 0.006 for a, b in (("se", "se_cm"), ("sp", "sp_cm"), ("acc", "acc_cm"))) if "tp" in r else None
        rr = rd.get(t)
        ok_rd = None
        if rr:
            try:
                ok_rd = abs(float(rr[0]) - r["acc"]) < 0.006 and abs(float(rr[1]) - r["se"]) < 0.006 and abs(float(rr[2]) - r["sp"]) < 0.006
            except ValueError:
                ok_rd = None
        row = dict(tag=t, n=r.get("n"), acc=r["acc"], se=r["se"], sp=r["sp"], f1=r["f1"], auc=r["auc"],
                   gmean=r["gmean"], gmean_calc=None if gc is None else round(gc, 2), thr=r["thr"],
                   tp=r.get("tp"), fp=r.get("fp"), tn=r.get("tn"), fn=r.get("fn"),
                   cm_confere=ok_cm, readme_confere=ok_rd if rr else "sem_linha_no_README")
        out.append(row)
    with open(OUT, "w", newline="", encoding="utf-8") as f:
        f.write("# Gerado por doc/ml_spec/scripts/af_iteracoes_metricas.py a partir de ml/af/target_hw/metrics/*/medical_metrics.txt (cabeçalho, limiar calibrado).\n")
        f.write("# gmean_calc = sqrt(Se*Sp) calculado aqui; gmean = valor do relatório (quando existe).\n")
        w = csv.DictWriter(f, fieldnames=fields)
        w.writeheader()
        w.writerows(out)
    for row in out:
        print(row)


if __name__ == "__main__":
    sys.exit(main())
