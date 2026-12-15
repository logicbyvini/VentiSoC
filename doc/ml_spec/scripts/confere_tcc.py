#!/usr/bin/env python3
"""Somente leitura. Conferidor v0 do texto do TCC2 (monografia), que fica fora deste repositório.

Uso (da raiz do repo):
    python3 -I -B doc/ml_spec/scripts/confere_tcc.py <caminho do .tex principal do TCC> [--saida ARQ]
    python3 -I -B doc/ml_spec/scripts/confere_tcc.py --autoteste   (casos certos e errados gerados na hora)
    python3 -I -B doc/ml_spec/scripts/confere_tcc.py <.tex principal> --grava-base   (regrava a lista de falhas conhecidas)
Saída padrão: doc/ml_spec/dados/confere_tcc.txt.
Falhas conhecidas: doc/ml_spec/dados/confere_tcc_conhecidas.tsv (outra com --base ARQ) guarda as falhas do texto antigo
do TCC1 (rótulo, arquivo, frase), gravada uma vez com --grava-base. Uma falha que está na lista é relatada como conhecida e
não reprova; código 0 só se não houver falha nova. A comparação usa a frase, não o número da linha, e conta repetições.

O .tex principal é lido junto com os arquivos de \\input/\\include, sem comentários e sem o conteúdo
de lstlisting/verbatim (código dos apêndices). A unidade de contexto é a frase (ou a linha de tabela).

Regras (v0):
  A. Proibições (mapa do TCC2, seção 5). Os números proibidos são valores invalidados, fixos aqui.
  B. Pares número <-> contexto. Os números são lidos das fontes do repositório, não fixos aqui:
       evidencias/export_v18.log                      G-Mean FP32 e INT8
       dados/fpga_full_split_metricas.txt             janelas de teste, ciclos medidos na placa
       dados/af_int8_v18_confere.txt                  janelas do GLS, do firmware e distintas
       hw_docs/spec_af/af_spec.tex (Tab. budget)      ciclos do núcleo (especificação)
       evidencias/backend_v18/gls_sim.log             ciclos medidos no GLS
       evidencias/regress_v18/urg_dashboard_raw.txt   cobertura bruta (GROUP) e número de testes
     48 e 32 isolados nunca são casados; só as formas compostas (48/48, 32/32, N janelas distintas).
     FV (v1), métricas em % com 2 casas derivadas do valor completo da fonte (arredondamento único):
       ml/vf/baseline_rotulos/results/avaliacao_{corrigido,original}.txt   réplica local: acurácia, recall, inflação
       dados/fv_parametros_macs.txt, dados/fv_phukan_contagem.txt          parâmetros e MACs; parâmetros do artigo
       ml/vf/target_hw_v2/results/cv_resumo.json, fase4/teste_resumo.json  validação cruzada, poda e teste da v2
     FA, variantes de largura: dados/fa_largura.txt (scripts/fa_largura.py), média e dp por variante; valores < 2,00 fora.
     target_hw_v2 não é versionado: se faltar, os pares da v2 (e os seus casos no autoteste) são pulados com AVISO.
     Números iguais com significados diferentes (ex.: S do denso no teste = S da dobra 2) formam um grupo de colisão:
     basta o contexto de um deles. Valores sem informação (100,00, 0,00) não viram par.
     Métrica da FV escrita em fração (0,9898) falha em A: 4 casas em qualquer frase, 3 casas só em frase da FV.
  Outro trabalho: uma frase (ou linha de tabela) com \\cite de um trabalho da lista OUTROS e sem "este/neste/deste
     trabalho" traz dado publicado por esse trabalho. Nela, PYNQ/Zynq não falha em A e os pares de B não valem
     (ex.: Sp 99,43 de Nagarajan et al. coincide com S da retenção 1.00 da FV). A lista cresce só com trabalhos
     cujos dados colidem com uma regra.
  C. Aviso (não falha): separador de milhar não uniforme no documento.
Fora: integração com confere_cobertura_docs.py e leitura do .log de compilação.
"""
import re
import sys
from pathlib import Path

R = Path(__file__).resolve().parents[3]
ML = R / "doc/ml_spec"


def rd(p):
    return Path(p).read_text(encoding="utf-8", errors="replace")


def g(txt, pat, cast=str, fonte=""):
    m = re.search(pat, txt, re.M)
    if not m:
        raise SystemExit(f"padrão não encontrado em {fonte}: {pat}")
    return cast(m.group(1))


# ---- valores das fontes ----------------------------------------------------------------------
exp = rd(ML / "evidencias/export_v18.log")
fsm = rd(ML / "dados/fpga_full_split_metricas.txt")
cnf = rd(ML / "dados/af_int8_v18_confere.txt")
spec = rd(R / "doc/hw_docs/spec_af/af_spec.tex")
gls = rd(ML / "evidencias/backend_v18/gls_sim.log")
urg = rd(ML / "evidencias/regress_v18/urg_dashboard_raw.txt")
gls_ciclos = set(re.findall(r"window=(\d+) cycles", gls))
if len(gls_ciclos) != 1:
    raise SystemExit(f"gls_sim.log: esperado um único valor de ciclos, achei {sorted(gls_ciclos)}")
urg_tot = g(urg, r"Total Coverage Summary\s*\n.*GROUP\s*\n(.*)\n", fonte="urg").split()
V = {
    "gm_fp32": g(exp, r"\[PyTorch FP32\] G-Mean: ([\d.]+)%", fonte="export_v18.log"),
    "gm_int8": g(exp, r"\[ASIC INT8\s*\] G-Mean: ([\d.]+)%", fonte="export_v18.log"),
    "jan_teste": g(fsm, r"^janelas (\d+) \|", int, "fpga_full_split_metricas.txt"),
    "mesma_dec": g(fsm, r"mesma decisão \(got == exp_pred\) (\d+)", int, "fpga_full_split_metricas.txt"),
    "cic_placa": g(fsm, r"hw_cycles != (\d+):", int, "fpga_full_split_metricas.txt"),
    "jan_gls": g(cnf, r"num_windows: (\d+)", int, "af_int8_v18_confere.txt"),
    "jan_fw": g(cnf, r"janelas do firmware: (\d+)", int, "af_int8_v18_confere.txt"),
    "jan_dist": g(cnf, r"distintas no total: (\d+)", int, "af_int8_v18_confere.txt"),
    "cic_nucleo": int(g(spec, r"Full window & ([\d\\,]+) &", fonte="af_spec.tex").replace("\\,", "")),
    "cic_gls": int(gls_ciclos.pop()),
    "cob_bruta": urg_tot[7],
    "testes": g(urg, r"Number of tests: (\d+)", int, "urg_dashboard_raw.txt"),
}
V["lat_placa_ms"] = f"{V['cic_placa'] / 50e6 * 1e3:.3f}"  # clock da placa: 50 MHz


# ---- padrões numéricos -------------------------------------------------------------------------
SEP = r"(?:\\,|\{,\}|\{\.\}|~|\\ | |\.|)"          # separador de milhar aceito
ANTES, DEPOIS = r"(?<![\d.,/])", r"(?![\d]|[.,]\d|\s*/\s*\d)"  # "/": forma composta N/N à parte


def inteiro(n, cru=False):
    s = str(n)
    grupos = []
    while s:
        grupos.insert(0, s[-3:])
        s = s[:-3]
    return SEP.join(grupos) if cru else ANTES + SEP.join(grupos) + DEPOIS


def decimal(x):
    i, f = str(x).split(".")
    return ANTES + i + r"(?:[,.]|\{,\})" + f + r"(?!\d)"


# ---- leitura do TCC ----------------------------------------------------------------------------
INPUT = re.compile(r"\\(?:input|include)\{([^}]+)\}")
VERB_INI = re.compile(r"\\begin\{(lstlisting|verbatim)\}")


def sem_comentario(linha):
    return re.sub(r"(?<!\\)%.*", "", linha)


def ler(tex, base, vistos):
    """Lista de (arquivo, nº da linha, texto sem comentário), seguindo \\input."""
    tex = tex if tex.suffix == ".tex" else tex.with_suffix(".tex")
    if tex in vistos:
        return []
    vistos.add(tex)
    linhas, fim_verb = [], None
    for n, linha in enumerate(rd(tex).splitlines(), 1):
        if fim_verb:
            if fim_verb in linha:
                fim_verb = None
            continue
        t = sem_comentario(linha)
        m = VERB_INI.search(t)
        if m:
            fim_verb = "\\end{%s}" % m.group(1)
            t = t[:m.start()]
            if fim_verb in linha[m.end():]:
                fim_verb = None
        for inc in INPUT.findall(t):
            linhas += ler(base / inc, base, vistos)
        linhas.append((tex.relative_to(base) if tex.is_relative_to(base) else tex, n, t))
    return linhas


FRASE = re.compile(r"(?<=[.;:!?])\s+(?=[A-ZÀ-Ú\\])|\\\\")


def frases(linhas):
    for arq, n, t in linhas:
        for f in FRASE.split(t):
            if f.strip():
                yield arq, n, f


# ---- regras --------------------------------------------------------------------------------------
def tem(pat, f):
    return re.search(pat, f, re.I) is not None


HIST = r"v17|descartad|hist[óo]ric"
# linha da FV sem G-Mean nem cobertura: números do v17 (97,08) e 99,17 coincidem com métricas da FV (Se macro de
# r = 0,20 e Sp da semente 1); nessa linha não são do v17
FV_LINHA = r"^(?!.*(G-Mean|cobertura|coverage))(?=.*(\bFV\b|\bTV\b|\bVF\b|\bVT\b|podad|prun|semente\s+[012]\b|seed\s+[012]\b|VFDB|CUDB|\d+/\d+/\d+))"
TCC1_INVAL = r"(?=.*(TCC1|TCC\s*1|primeira etapa|first stage))(?=.*(invalidad|invalidat|withdrawn))"  # "relatado no TCC1, invalidado"
HEX = re.compile(r"\b(?=[0-9a-fA-F]*[a-fA-F])(?=[0-9a-fA-F]*\d)[0-9a-fA-F]{7,40}\b")
P = "[,.]"  # vírgula ou ponto decimal; literais partidos para o arquivo não casar consigo mesmo

PROIBIDO = [
    # (rótulo, padrão, exceção na mesma frase ou None)
    *[(f"métrica do v17/v17b como atual ({x})", ANTES + x.replace(",", P) + r"(?!\d)", HIST)
      for x in ("88,43", "95,94", "81,50", "89,13", "69,43", "69,37")],
    ("métrica do v17/v17b como atual (97,08)", ANTES + "97" + P + r"08(?!\d)", HIST + "|" + FV_LINHA),
    ("cobertura com waivers do v17/v18 (95,9x)", ANTES + "95" + P + "97" + r"(?!\d)", None),
    ("cobertura do v17 (99,1x)", ANTES + "99" + P + "17" + r"(?!\d)", FV_LINHA),
    # "taquicardia ventricular" (TV) é termo da FV e não conta; a proibição é o rótulo do 06995 na FA
    ("taquicardia/taquicárdico (06995)", r"taquic[aá]rd\w*\b(?!\s+ventricular)", None),
    ("'o modelo usa a FC' (sem ablação)", r"modelo\s+usa\s+a\s+(FC|frequ[êe]ncia card)", None),
    ("80 janelas no RTL (são 77 distintas)", r"(?<![\d.,])80\s+janelas", None),
    ("4,85 ms como medida", ANTES + "4" + P + r"85(?!\d)\s*(\\,|~|\s)*ms", None),
    *[(f"número do TCC1 invalidado ({x})", ANTES + x.replace(",", P) + r"(?!\d)", TCC1_INVAL)
      for x in ("89,90", "91,34", "85,76", "2,836")],
    ("RF 176 do TCC1", r"(re[uú]so|reuse|\bRF\b)[^.]*?(?<![\d.,])176(?!\d)", TCC1_INVAL),
    ("168 % de BRAM do TCC1", ANTES + r"168\s*\\?%", TCC1_INVAL),
    ("teste da FA como independente", r"teste\s+(\w+\s+){0,4}independente", None),
    ("regra multi-semente 'fixada antes do teste'", r"fixad[ao]s?\s+antes\s+do\s+teste", None),
    ("Phukan 1,94 ms", ANTES + "1" + P + r"94(?!\d)\s*(\\,|~|\s)*ms", None),
    ("Phukan 78,26 mA", ANTES + "78" + P + r"26(?!\d)", None),
    ("'anotações clínicas precisas'", r"anota[çc][õo]es\s+cl[íi]nicas\s+precisas", None),
    ("referência interna: \\nolinkurl", r"\\nolinkurl", None),
    ("referência interna: arquivo .py/.md", r"\w\.(py|md)\b", None),
    ("referência interna: arquivo:linha", r"\w\.\w{1,4}:\d+\b", None),
    ("referência interna: handoff/transcript/sessão", r"\bhandoff|\btranscript|\bsess[ãa]o\b", None),
    ("referência interna: lacunas.md / D1–D11", r"lacunas|(?-i:(?<![\w(])D(?:1[01]|[1-9])\b)", None),
    ("referência interna: itens numerados da Tab. 7.x", r"(?<!\\)\bite(?:m|ns)\s+\d+[a-z]?\b", None),
    ("poda 'sem comprometer' o desempenho", r"sem\s+comprometer", None),
    ("label smoothing / AdamW 'essenciais'",
     r"(AdamW|label\s+smoothing)[^.]*essenci|essenci[^.]*(AdamW|label\s+smoothing)", None),
]
BITEXATO = (r"bit[- ]exa(t|ct)", r"placa|board|FPGA|Basys")
PYNQ = (r"pynq|zynq", r"\bFV\b|\bVF\b|ventricular|alvo|target")   # PYNQ-Z2/Zynq só como alvo da FV ou plataforma de outro trabalho
# trabalhos citados cujos dados (plataforma, métricas) colidem com regras deste arquivo; ver "Outro trabalho" no topo
OUTROS = ("nagarajan2026vlsi", "mian2024soc", "liu2025fpga", "hua2025gemm")
CITE_OUTRO = r"\\cite(?:\[[^\]]*\])?\{[^}]*\b(?:" + "|".join(OUTROS) + r")\b"
PROPRIO = r"\b(?:n?este|deste|nosso)\s+trabalho\b"


def de_outro(f):
    """Frase com dado publicado por outro trabalho: cita um de OUTROS e não fala deste trabalho."""
    return tem(CITE_OUTRO, f) and not tem(PROPRIO, f)


PARES = [
    # (rótulo, padrão do número, contexto exigido na mesma frase)
    (f"G-Mean FP32 {V['gm_fp32']}", decimal(V["gm_fp32"]), r"FP32|ponto flutuante|floating[- ]point|PyTorch"),
    (f"G-Mean INT8 {V['gm_int8']}", decimal(V["gm_int8"]), r"INT8|inteir|integer|placa|board|Basys|FPGA"),
    (f"ciclos do núcleo {V['cic_nucleo']}", inteiro(V["cic_nucleo"]), r"n[úu]cleo|especifica|spec|RTL"),
    (f"ciclos medidos na placa {V['cic_placa']}", inteiro(V["cic_placa"]), r"placa|wrapper|FPGA|Basys"),
    (f"ciclos medidos no GLS {V['cic_gls']}", inteiro(V["cic_gls"]), r"GLS|n[íi]vel de portas|gate"),
    (f"latência medida {V['lat_placa_ms']} ms", decimal(V["lat_placa_ms"]), r"placa|board|medid|measured|FPGA|Basys"),
    (f"cobertura bruta {V['cob_bruta']}", decimal(V["cob_bruta"]), r"(?=.*(cobertura|coverage))(?=.*(brut|\braw\b))"),
    (f"{V['jan_teste']} janelas de teste", inteiro(V["jan_teste"]), r"janela|window"),
    (f"{V['mesma_dec']}/{V['jan_teste']} mesma decisão",
     r"(?<![\d.,])" + inteiro(V["mesma_dec"], True) + r"\s*/\s*" + inteiro(V["jan_teste"], True) + r"(?!\d)", r"placa|board|mesma decis|same decision|FPGA|Basys"),
    (f"{V['jan_gls']}/{V['jan_gls']} janelas do GLS/RTL", rf"(?<!\d){V['jan_gls']}\s*/\s*{V['jan_gls']}(?!\d)",
     r"GLS|RTL|simula"),
    (f"{V['jan_fw']}/{V['jan_fw']} janelas do firmware", rf"(?<!\d){V['jan_fw']}\s*/\s*{V['jan_fw']}(?!\d)",
     r"firmware|placa|FPGA|Basys"),
    (f"{V['testes']}/{V['testes']} regressão", rf"(?<!\d){V['testes']}\s*/\s*{V['testes']}(?!\d)",
     r"regress|UVM|teste"),
]


# ---- FV: valores das fontes; métricas em % com 2 casas, derivadas do valor completo da fonte ------------------
VF = R / "ml/vf"
V2 = VF / "target_hw_v2/results"   # não versionado: sem ele, os pares da v2 são pulados com AVISO
TEM_V2 = (V2 / "cv_resumo.json").exists() and (V2 / "fase4/teste_resumo.json").exists()


def pct(x):
    """Fração -> texto em % com 2 casas ('98.98'), arredondamento único (meio para cima) do valor da fonte."""
    from decimal import Decimal, ROUND_HALF_UP
    return str((Decimal(repr(float(x))) * 100).quantize(Decimal("0.01"), ROUND_HALF_UP))


def bloco(txt, cab):
    i = txt.index("== " + cab)
    j = txt.find("\n==", i + 3)
    return txt[i:j if j >= 0 else None]


def media(txt, cab, met):
    return float(g(bloco(txt, cab), rf"^\s*{met}\s+média ([\d.]+)", fonte=f"avaliacao {cab} {met}"))


def custo(txt, modelo):
    m = re.search(rf"^{re.escape(modelo)}\s+\|\s*\d+\s*\|[^|]*\|\s*([\d ]+?)\s*\|\s*([\d ]+?)\s*\|", txt, re.M)
    if not m:
        raise SystemExit(f"fv_parametros_macs.txt: modelo não encontrado: {modelo}")
    return int(m.group(1).replace(" ", "")), int(m.group(2).replace(" ", ""))


BRC = rd(VF / "baseline_rotulos/results/avaliacao_corrigido.txt")
BRO = rd(VF / "baseline_rotulos/results/avaliacao_original.txt")
PMC = rd(ML / "dados/fv_parametros_macs.txt")
PHK = rd(ML / "dados/fv_phukan_contagem.txt")
_inf = re.search(r"inflação recall_0 corrigido ([+-][\d.]+)\s+IC95 \[([+-][\d.]+); ([+-][\d.]+)\]", BRC)
_info = re.search(r"inflação recall_0 original\s+([+-][\d.]+)\s+IC95 \[([+-][\d.]+); ([+-][\d.]+)\]", BRC)
if not (_inf and _info):
    raise SystemExit("avaliacao_corrigido.txt: linhas de inflação não encontradas")
FV = {
    "acc_reg": media(BRC, "strict / corrigido", "acuracia"),
    "acc_reg_orig": media(BRO, "strict / original", "acuracia"),
    "rec_reg": media(BRC, "strict / corrigido", "recall_0"),
    "rec_reg_orig": media(BRO, "strict / original", "recall_0"),
    "acc_ale": media(BRC, "leakage / corrigido", "acuracia"),
    "acc_ale_orig": media(BRO, "leakage / original", "acuracia"),
    "rec_ale": media(BRC, "leakage / corrigido", "recall_0"),
    "rec_ale_orig": media(BRO, "leakage / original", "recall_0"),
    "inf_rec": float(_inf.group(1)), "inf_rec_ic": (float(_inf.group(2)), float(_inf.group(3))),
    "inf_rec_orig": float(_info.group(1)), "inf_rec_orig_ic": (float(_info.group(2)), float(_info.group(3))),
}
FV["inf_acc"] = round(FV["acc_ale"] - FV["acc_reg"], 4)
FV["par_rep"], FV["mac_rep"] = custo(PMC, "baseline")
FV["par_den"], FV["mac_den"] = custo(PMC, "target_hw_v2, denso (final)")
FV["par_pod"], FV["mac_pod"] = custo(PMC, "target_hw_v2, podado (final)")
FV["par_art"] = g(PHK, r"5 camadas, núcleo 3x1: artigo\s+(\d+)", int, "fv_phukan_contagem.txt")
FV["par_art_d1"] = g(PHK, r"densa 5120->128\s+(\d+)", int, "fv_phukan_contagem.txt")

# réplica: "divisão" basta (frase que compara as duas divisões, "de 90,59 % para 99,25 %")
REG, ALE = r"registro|record|divis[ãa]o|split", r"aleat|random|segment|leakage|divis[ãa]o|split"
DEN, POD = r"dens|semente\s*0|seed\s*0", r"podad|prun|0(?:[,.]|\{,\})40|6/12/19"
CAN = r"\d+/\d+/\d+"   # linha da tabela de retenções (canais)
FV_PARES = [  # (rótulo, valor: str em % ou int, contexto)
    ("FV acurácia por registro", pct(FV["acc_reg"]), REG),
    ("FV recall TV/FV por registro, corrigido", pct(FV["rec_reg"]), REG),
    ("FV recall TV/FV por registro, original", pct(FV["rec_reg_orig"]), REG),
    ("FV acurácia aleatória, corrigido", pct(FV["acc_ale"]), ALE),
    ("FV acurácia aleatória, original", pct(FV["acc_ale_orig"]), ALE),
    ("FV recall TV/FV aleatória, corrigido", pct(FV["rec_ale"]), ALE),
    ("FV recall TV/FV aleatória, original", pct(FV["rec_ale_orig"]), ALE),
    ("FV inflação da acurácia (pp)", pct(FV["inf_acc"]), r"infla|acur"),
    ("FV inflação do recall, corrigido (pp)", pct(FV["inf_rec"]), r"infla|recall|sensibilidade"),
    ("FV IC da inflação, corrigido (inf.)", pct(-FV["inf_rec_ic"][0]), r"IC|intervalo|infla"),
    ("FV IC da inflação, corrigido (sup.)", pct(FV["inf_rec_ic"][1]), r"IC|intervalo|infla"),
    ("FV inflação do recall, original (pp)", pct(FV["inf_rec_orig"]), r"original|infla"),
    ("FV parâmetros da réplica", FV["par_rep"], r"r[ée]plica|baseline"),
    ("FV MACs da réplica", FV["mac_rep"], r"r[ée]plica|baseline"),
    # linha de tabela com denso e podado lado a lado (colunas Denso / Podado): um número é contexto do outro
    ("FV parâmetros do denso", FV["par_den"], DEN + "|16/32/48|" + inteiro(FV["par_pod"])),
    ("FV MACs do denso", FV["mac_den"], DEN + "|16/32/48|" + inteiro(FV["mac_pod"])),
    ("FV parâmetros do podado", FV["par_pod"], POD + "|" + inteiro(FV["par_den"])),
    ("FV MACs do podado", FV["mac_pod"], POD + "|" + inteiro(FV["mac_den"])),
    ("FV parâmetros do artigo (Phukan 2025)", FV["par_art"], r"artigo|Phukan|publicad|refer[êe]ncia"),
    ("FV parâmetros da 1ª densa do artigo", FV["par_art_d1"], r"artigo|Phukan|densa"),
]

if TEM_V2:
    import json
    CV = json.loads(rd(V2 / "cv_resumo.json"))
    TE = json.loads(rd(V2 / "fase4/teste_resumo.json"))
    TEt, CVt = rd(V2 / "fase4/teste_resumo.txt"), rd(V2 / "cv_resumo.txt")
    M = {k: TE["modelos"][k] for k in ("denso_final", "denso_s1", "denso_s2", "podado_final")}
    # o .json (precisão completa) tem de bater com o .txt (4 casas) que o resumo publica
    for t, v in ((g(bloco(TEt, "denso_final"), r"^\s*S ([\d.]+);"), M["denso_final"]["global"]["S"]),
                 (g(bloco(TEt, "podado_final"), r"^\s*S ([\d.]+);"), M["podado_final"]["global"]["S"]),
                 (g(CVt, r"denso S\s+([\d.]+)"), CV["denso"]["S"]["media"])):
        if t != f"{v:.4f}":
            raise SystemExit(f"target_hw_v2: .txt ({t}) e .json ({v}) divergem")
    PT = CV["poda"]["tabela"]
    LIM = (CV["denso"]["S"]["media"] - 0.01, CV["denso"]["se_fv_macro"]["media"] - 0.02)  # regra de poda (3.9)
    B = TE["bootstrap"]
    FV_PARES += [
        ("FV S do denso na validação cruzada", pct(CV["denso"]["S"]["media"]), r"valida[çc][ãa]o cruzada|dobras|" + DEN),
        ("FV S da dobra 2 (validação cruzada)", pct(CV["denso_por_dobra"]["fold2"]["S"]["media"]), r"dobra|fold"),
        *[(f"FV S da retenção {r} (validação cruzada)", pct(PT[r]["S"]["media"]), CAN + "|reten")
          for r in ("1.00", "0.75", "0.50", "0.40", "0.30", "0.25", "0.20")],
        ("FV limiar de S da regra de poda", pct(LIM[0]), r"limiar|regra|toler"),
        ("FV limiar de Se da regra de poda", pct(LIM[1]), r"limiar|regra|toler"),
        ("FV Se macro VFDB fora da dobra, denso", pct(CV["oof_vfdb_denso"]["s0"]["se_fv_macro"]), r"VFDB"),
        ("FV Sp VFDB fora da dobra, denso", pct(CV["oof_vfdb_denso"]["s0"]["sp_fv"]), r"VFDB"),
        ("FV Sp VFDB fora da dobra, podado", pct(CV["oof_vfdb_podado_s0"]["sp_fv"]), r"VFDB"),
        ("FV Sp global fora da dobra", pct(CV["oof_global_denso_s0"]["sp_fv"]), r"global|fora da dobra|todos os sujeitos"),
        ("FV S do denso no teste", pct(M["denso_final"]["global"]["S"]), DEN),
        ("FV Se macro do denso no teste", pct(M["denso_final"]["global"]["se_fv_macro"]), DEN),
        ("FV Sp do denso no teste", pct(M["denso_final"]["global"]["sp_fv"]), DEN),
        ("FV S do podado no teste", pct(M["podado_final"]["global"]["S"]), POD),
        ("FV Se macro do podado no teste", pct(M["podado_final"]["global"]["se_fv_macro"]), POD),
        ("FV Sp do podado no teste", pct(M["podado_final"]["global"]["sp_fv"]), POD),
        ("FV S da semente 1 no teste", pct(M["denso_s1"]["global"]["S"]), r"(?:sementes?|seeds?)\s+1\b"),
        ("FV S da semente 2 no teste", pct(M["denso_s2"]["global"]["S"]), r"(?:sementes?|seeds?)\s+(?:1\s+(?:e|and)\s+)?2\b"),
        ("FV Sp da semente 2 no teste", pct(M["denso_s2"]["global"]["sp_fv"]), r"(?:sementes?|seeds?)\s+(?:1\s+(?:e|and)\s+)?2\b"),
        ("FV IC de S do denso (inf.)", pct(B["denso_final"]["S"][0]), r"IC|intervalo|" + DEN),
        ("FV IC de S do podado (inf.)", pct(B["podado_final"]["S"][0]), r"IC|intervalo|" + POD),
        ("FV IC de S do podado (sup.)", pct(B["podado_final"]["S"][1]), r"IC|intervalo|" + POD),
        ("FV IC de Se macro do podado (sup.)", pct(B["podado_final"]["se_fv_macro"][1]), r"IC|intervalo|" + POD),
        ("FV IC da diferença de S (inf.)", pct(-B["diferenca_podado_menos_denso"]["S"][0]), r"diferen|\\Delta|IC"),
        ("FV falsos alarmes por hora, denso", pct(M["denso_final"]["falsos_alarmes"]["total"]["fa_por_hora"] / 100),
         r"alarme|/\s*h\b|hora"),
        ("FV falsos alarmes por hora, podado", pct(M["podado_final"]["falsos_alarmes"]["total"]["fa_por_hora"] / 100),
         r"alarme|/\s*h\b|hora"),
        ("FV TV classificada como FV, por janela", pct(M["denso_final"]["vt"]["por_janela"]), r"\bTV\b|taquicardia"),
        ("FV TV classificada como FV, macro", pct(M["denso_final"]["vt"]["macro"]), r"\bTV\b|taquicardia"),
    ]
    FV.update({"S_den": pct(M["denso_final"]["global"]["S"]), "S_pod": pct(M["podado_final"]["global"]["S"])})

FV_GENERICO = {"100.00", "0.00"}   # valores sem informação: não viram par
PARES += [(rot, decimal(v) if isinstance(v, str) else inteiro(v), ctx)
          for rot, v, ctx in FV_PARES if not (isinstance(v, str) and v in FV_GENERICO)]
# métrica da FV escrita em fração (o texto usa %): 4 casas em qualquer frase, 3 casas só em frase da FV
# (3 casas sozinhas colidem com pesos e constantes da FA, ex. o peso de classe 0,994)
_fr = [float(v) / 100 for _, v, _ in FV_PARES if isinstance(v, str) and v not in FV_GENERICO and 0.5 <= float(v) / 100 < 1]
FV_FRACAO = sorted({f"{x:.4f}" for x in _fr}) + sorted({f"{x:.3f}" for x in _fr})
CTX_FV = r"\bFV\b|\bVF\b|ventricular|podad|prun|VFDB|CUDB|\bTV\b|\bVT\b|r[ée]plica|baseline"

# ---- FA: variantes de largura (dados/fa_largura.txt, gerado por scripts/fa_largura.py) ---------------------
# média e dp por variante e diferenças em relação ao controle, em % com 2 casas (arredondamento único da fonte).
# Contexto na mesma frase ou linha de tabela: canais da variante, "largura", "controle", "dobro", "quádruplo".
LARG = rd(ML / "dados/fa_largura.txt")
CTX_LARG = r"4/8/16|8/16/32|16/32/64|largura|controle|dobro|qu[áa]druplo|largas|wid"


def _p2(x):
    from decimal import Decimal, ROUND_HALF_UP
    return str(abs(Decimal(x)).quantize(Decimal("0.01"), ROUND_HALF_UP))


FA_LARG = []
for m in re.finditer(r"^agregado (\S+) canais (\S+) (\S+) media (\S+) dp (\S+)$", LARG, re.M):
    FA_LARG += [(f"FA largura {m.group(2)} {m.group(3)} média", _p2(m.group(4)), CTX_LARG),
                (f"FA largura {m.group(2)} {m.group(3)} dp", _p2(m.group(5)), CTX_LARG)]
for m in re.finditer(r"^diferenca (\S+) menos controle (\S+) media (\S+) ", LARG, re.M):
    FA_LARG.append((f"FA largura diferença {m.group(1)} {m.group(2)}", _p2(m.group(3)), CTX_LARG))
if len(FA_LARG) != 34:
    raise SystemExit(f"fa_largura.txt: esperados 34 valores, achei {len(FA_LARG)}")
# valores abaixo de 2,00 (dp e diferenças pequenas) não viram par: colidem com folgas, incertezas e perdas da FV
FA_LARG = [(rot, v, ctx) for rot, v, ctx in FA_LARG if float(v) >= 2.0]
PARES += [(rot, decimal(v), ctx) for rot, v, ctx in FA_LARG]


def confere(tex):
    """Devolve (linhas do relatório, achados); achado = (seção, rótulo, arquivo, linha, frase)."""
    linhas = ler(tex, tex.parent, set())
    lista = list(frases(linhas))
    lista2 = [(a, n, f, lista[i - 1][2] if i and lista[i - 1][:2] == (a, n) else "") for i, (a, n, f) in enumerate(lista)]
    out, ach = [], []
    out.append(f"# confere_tcc.py v0 sobre {tex.name} ({len({a for a, _, _ in linhas})} arquivos, "
               f"{len(linhas)} linhas sem comentários e sem listagens)")
    out.append("# valores das fontes: " + ", ".join(f"{k}={v}" for k, v in V.items()))
    out.append("# FV (% com 2 casas): " + ", ".join(f"{r.removeprefix('FV ')}={v}" for r, v, _ in FV_PARES))

    def achado(sec, rot, arq, n, f):
        ach.append((sec, rot, arq, n, f))
        out.append(f"  FALHA [{sec}] {rot}: {arq}:{n}: {' '.join(f.split())[:160]}")

    out.append("\nA. Proibições (mapa do TCC2, seção 5)")
    for arq, n, f in lista:
        for rot, pat, exc in PROIBIDO:
            if tem(pat, f) and not (exc and tem(exc, f)):
                achado("A", rot, arq, n, f)
        if tem(BITEXATO[0], f) and tem(BITEXATO[1], f):
            achado("A", "bit-exato ligado à FPGA/placa", arq, n, f)
        if tem(PYNQ[0], f) and not tem(PYNQ[1], f) and not de_outro(f):
            achado("A", "PYNQ-Z2/Zynq como plataforma implementada (só alvo da FV ou de trabalho citado)", arq, n, f)
        for h in HEX.findall(f):
            if h.upper() != "4EBF3FF6":
                achado("A", "referência interna: hash", arq, n, f)
        for m in re.finditer(r"(\d+)\s+janelas\s+distintas", f):
            if int(m.group(1)) != V["jan_dist"]:
                achado("A", f"janelas distintas = {m.group(1)} (fonte: {V['jan_dist']})", arq, n, f)
        for x in FV_FRACAO:
            if re.search(decimal(x), f) and (len(x) == 6 or tem(CTX_FV, f)):
                achado("A", f"métrica da FV em fração ({x.replace('.', ',')}); o texto usa %", arq, n, f)
    if not ach:
        out.append("  OK    nenhuma ocorrência")

    out.append("\nB. Pares número <-> contexto (mesma frase ou linha de tabela)")
    if not TEM_V2:
        out.append(f"  AVISO {V2.relative_to(R)} ausente: pares da FV v2 (validação cruzada e teste) pulados")
    # números iguais com significados diferentes (colisões) formam um grupo: basta um dos contextos
    grupos = {}
    for rot, pat, ctx in PARES:
        grupos.setdefault(pat, []).append((rot, ctx))
    for pat, membros in grupos.items():
        rot = " = ".join(r for r, _ in membros)
        ctx = "|".join(c for _, c in membros)
        # pares da FV: o contexto pode estar também na frase anterior da mesma linha (frase de continuação)
        ocs = [(a, n, f, ant) for a, n, f, ant in lista2 if re.search(pat, f)]
        ruins = [(a, n, f) for a, n, f, ant in ocs
                 if not de_outro(f) and not any(tem(c, f) or (r.startswith("FV ") and tem(c, ant)) for r, c in membros)]
        for a, n, f in ruins:
            achado("B", f"{rot} sem contexto /{ctx}/", a, n, f)
        if not ruins:
            out.extend(f"  OK    {r}: {len(ocs)} ocorrência(s)" for r, _ in membros)
        if len(membros) > 1:
            out.append(f"  (colisão: {rot})")

    out.append("\nC. Avisos (não falham)")
    estilos = {}
    for _, _, t in linhas:
        for m in re.finditer(r"(?<![\d.,])\d{1,3}(\\,|\{,\}|~|\.)\d{3}(?![\d]|[.,]\d)", t):
            estilos[m.group(1)] = estilos.get(m.group(1), 0) + 1
    if len(estilos) > 1:
        out.append(f"  AVISO separador de milhar não uniforme: {estilos}")
    else:
        out.append(f"  OK    separador de milhar: {estilos or 'nenhum número com separador'}")
    out.append(f"\nRESULTADO: {'CONFERE' if not ach else f'{len(ach)} FALHA(S)'}")
    return out, ach


# ---- autoteste: casos gerados na hora (literais proibidos partidos, como no resto do arquivo) ----
def _c(a, b):
    return a + "," + b


CASOS_OK = rf"""
\chapter{{Casos que devem passar}}
O G-Mean em FP32 foi {V['gm_fp32'].replace('.', ',')}\,\%, e o INT8 na placa, {V['gm_int8'].replace('.', ',')}\,\%.
A especificação prevê 240\,920 ciclos no núcleo. O GLS mediu 240\,922 ciclos.
Na placa, cada janela levou 242\,419 ciclos, ou seja, {V['lat_placa_ms'].replace('.', ',')}\,ms medidos.
A cobertura funcional bruta foi de {V['cob_bruta'].replace('.', ',')}\,\%. O teste tem 6\,638 janelas.
Na placa, 6\,638/6\,638 tiveram a mesma decisão. O GLS acertou 48/48 e o firmware 32/32.
A regressão UVM passou 57/57. Ao todo, 77 janelas distintas.
No v17, descartado, o G-Mean era {_c('88', '43')}\,\%. Relatado no TCC1 e invalidado: {_c('89', '90')}\,\%.
A cadeia é bit-exata entre o modelo em software e o RTL em simulação.
A PYNQ-Z2 é o alvo da FV. O hash dos parâmetros é 4EBF3FF6.
Mian e Zafar usaram o hls4ml em um SoC PYNQ-Z2 \cite{{mian2024soc}}.
Liu \etal{{}} 2025 \cite{{liu2025fpga}} & FPGA Zynq 7Z020 (HLS) \\
\begin{{itemize}} \item Filtros de 16, 32 e 48 canais. \end{{itemize}}
\node (d1) [dense] {{Densa}};
% comentário com handoff e 240\,922 sem contexto
\begin{{lstlisting}}
open("treino.py")  # 240922
\end{{lstlisting}}
A taquicardia ventricular fica fora das classes.
"""
CASOS_ERRO = [  # (frase, trecho do rótulo esperado)
    (rf"O G-Mean na placa foi {V['gm_fp32'].replace('.', ',')}\,\%.", "G-Mean FP32"),
    (rf"Em ponto flutuante, {V['gm_int8'].replace('.', ',')}\,\%.", "G-Mean INT8"),
    (r"A placa levou 240\,920 ciclos.", "ciclos do núcleo"),
    (r"O GLS mediu 242.419 ciclos.", "ciclos medidos na placa"),
    (r"O núcleo leva 240922 ciclos.", "ciclos medidos no GLS"),
    (rf"A cobertura foi {V['cob_bruta'].replace('.', ',')}\,\%.", "cobertura bruta"),
    (r"Foram avaliados 6\,638 exemplos.", "6638 janelas"),
    (r"O RTL reproduziu 80 janelas.", "80 janelas"),
    (r"O GLS acertou 6\,638/6\,638.", "mesma decisão"),
    (r"Na placa, 48/48 acertos.", "janelas do GLS"),
    (r"A placa passou 57/57.", "regressão"),
    (r"Ao todo, 78 janelas distintas.", "janelas distintas = 78"),
    (r"A latência foi de 4,85 ms.", "4,85 ms"),
    (rf"O G-Mean era {_c('88', '43')}\,\%.", "métrica do v17"),
    (rf"A cobertura com waivers foi {_c('95', '97')}\,\%.", "waivers"),
    (rf"A cobertura foi {_c('99', '17')}\,\%.", "cobertura do v17"),
    (rf"A acurácia foi {_c('89', '90')}\,\%.", "TCC1 invalidado"),
    (r"A saída na FPGA é bit-exata.", "bit-exato"),
    (r"O registro 06995 é taquicárdico.", "taquic"),
    (r"O registro 06995 tem taquicardia sinusal.", "taquic"),
    (r"O sistema foi implementado na PYNQ-Z2.", "PYNQ"),
    (r"Neste trabalho, o acelerador roda na PYNQ-Z2.", "PYNQ"),
    (r"Neste trabalho, a PYNQ-Z2 foi usada, como em \cite{mian2024soc}.", "PYNQ"),   # citação não isenta este trabalho
    (r"O acelerador foi implementado em uma Zynq-7020 \cite{duarte2018fast}.", "PYNQ"),   # citação fora de OUTROS
    (r"O teste da FA é independente.", "independente"),
    (r"Ver \nolinkurl{x/y}.", "nolinkurl"),
    (r"Ver o script treino.py.", ".py/.md"),
    (r"Conforme o commit 6da76ab.", "hash"),
    (r"Como no handoff.", "handoff"),
    (r"A divergência D5 foi resolvida.", "D1–D11"),
    (r"Conforme o item 17a.", "itens numerados"),
]


# ---- autoteste da FV: valores em % gerados das fontes; os da v2 só com target_hw_v2 presente ----------------
def _v(rot):
    """Valor de FV_PARES pelo rótulo, como o texto escreve: '98,98' ou '1\\,875'."""
    v = next(v for r, v, _ in FV_PARES if r == "FV " + rot)
    return v.replace(".", ",") if isinstance(v, str) else inteiro(v, True).replace(SEP, r"\,")


def _mil(n):
    s = f"{n:,}".replace(",", r"\,")
    return s


CASOS_OK += rf"""
Na divisão por registro, a acurácia foi {_v('acurácia por registro')}\,\% e o recall de TV/FV, {_v('recall TV/FV por registro, corrigido')}\,\% (original {_v('recall TV/FV por registro, original')}\,\%).
Na divisão aleatória, a acurácia foi {_v('acurácia aleatória, corrigido')}\,\% ({_v('acurácia aleatória, original')}\,\% no original) e o recall, {_v('recall TV/FV aleatória, corrigido')}\,\% ({_v('recall TV/FV aleatória, original')}\,\% no original).
A inflação da acurácia foi de {_v('inflação da acurácia (pp)')} pontos. A do recall foi de {_v('inflação do recall, corrigido (pp)')} pontos, com IC de $-{_v('IC da inflação, corrigido (inf.)')}$ a $+{_v('IC da inflação, corrigido (sup.)')}$. No rótulo original, a inflação foi de {_v('inflação do recall, original (pp)')} pontos.
A réplica local tem {_mil(FV['par_rep'])} parâmetros e {_mil(FV['mac_rep'])} MACs. O artigo informa {_mil(FV['par_art'])} parâmetros, {_mil(FV['par_art_d1'])} deles na primeira densa.
O denso tem {_mil(FV['par_den'])} parâmetros e {_mil(FV['mac_den'])} MACs, e o podado, {_mil(FV['par_pod'])} e {_mil(FV['mac_pod'])}.
Parâmetros & {_mil(FV['par_den'])} & {_mil(FV['par_pod'])} \\
MACs por janela & {_mil(FV['mac_den'])} & {_mil(FV['mac_pod'])} \\
Na FA, o peso de classe normal é {FV['rec_reg']:.3f}.
""".replace(f"{FV['rec_reg']:.3f}", f"{FV['rec_reg']:.3f}".replace(".", ","))
CASOS_OK += rf"""
Na validação cruzada, o denso teve $S$ de {_v('S do denso na validação cruzada')}\,\%. Na dobra 2, {_v('S da dobra 2 (validação cruzada)')}\,\%.
1,00 & 16/32/48 & {_v('S da retenção 1.00 (validação cruzada)')} \\ 0,75 & 12/24/36 & {_v('S da retenção 0.75 (validação cruzada)')} \\ 0,50 & 8/16/24 & {_v('S da retenção 0.50 (validação cruzada)')} \\
0,40 & 6/12/19 & {_v('S da retenção 0.40 (validação cruzada)')} \\ 0,30 & 4/9/14 & {_v('S da retenção 0.30 (validação cruzada)')} \\ 0,25 & 4/8/12 & {_v('S da retenção 0.25 (validação cruzada)')} \\ 0,20 & 3/6/9 & {_v('S da retenção 0.20 (validação cruzada)')} \\
Os limiares da regra são {_v('limiar de S da regra de poda')}\,\% e {_v('limiar de Se da regra de poda')}\,\%.
Nos sujeitos da VFDB, fora da dobra, a Se macro foi {_v('Se macro VFDB fora da dobra, denso')}\,\% e a Sp, {_v('Sp VFDB fora da dobra, denso')}\,\% no denso e {_v('Sp VFDB fora da dobra, podado')}\,\% no podado.
A Sp global fora da dobra foi {_v('Sp global fora da dobra')}\,\%.
No teste, o denso teve $S$ de {_v('S do denso no teste')}\,\%, Se macro de {_v('Se macro do denso no teste')}\,\% e Sp de {_v('Sp do denso no teste')}\,\%.
O podado teve $S$ de {_v('S do podado no teste')}\,\%, Se macro de {_v('Se macro do podado no teste')}\,\% e Sp de {_v('Sp do podado no teste')}\,\%.
A semente 1 teve $S$ de {_v('S da semente 1 no teste')}\,\%. A semente 2 teve $S$ de {_v('S da semente 2 no teste')}\,\% e Sp de {_v('Sp da semente 2 no teste')}\,\%.
O IC de $S$ vai de {_v('IC de S do denso (inf.)')} no denso e de {_v('IC de S do podado (inf.)')} a {_v('IC de S do podado (sup.)')} no podado. O IC da diferença começa em $-{_v('IC da diferença de S (inf.)')}$.
Os falsos alarmes foram {_v('falsos alarmes por hora, denso')} por hora no denso e {_v('falsos alarmes por hora, podado')} por hora no podado.
Das janelas de TV, {_v('TV classificada como FV, por janela')}\,\% foram classificadas como FV, ou {_v('TV classificada como FV, macro')}\,\% na média por sujeito.
As sementes 1 e 2 do denso tiveram $S$ de {_v('S da semente 1 no teste')}\,\% e {_v('S da semente 2 no teste')}\,\%.
O IC da Se macro do podado vai até {_v('IC de Se macro do podado (sup.)')}\,\%.
0,20 & 3/6/9 & 510 & 69\,027 & 97,06 & 97,08 \\
Denso, semente 1 & 97,61 & 99,17 \\
Nagarajan \etal{{}} 2026 \cite{{nagarajan2026vlsi}} & Batimentos & CNN 1D & Se 95,31, Sp {_v('S da retenção 1.00 (validação cruzada)')} \\
""" if TEM_V2 else ""
CASOS_OK += "".join(f"Na variante de largura, {v.replace('.', ',')}.\n" for _, v, _ in FA_LARG)
# abstract em inglês: ponto decimal, contexto pelas palavras em inglês
CASOS_OK += rf"""
The floating-point and INT8 decisions agree, with a G-Mean of {V['gm_fp32']}\,\% and {V['gm_int8']}\,\%.
The regression passed 57 of 57 runs, with {V['cob_bruta']}\,\% raw functional coverage.
On the board, the decisions matched the integer model on 6\,638 of 6\,638 test windows.
""" + (rf"""
Pruned to {_mil(FV['par_pod'])} parameters, it achieved a score of {_v('S do podado no teste').replace(',', '.')}\,\%, with macro sensitivity of {_v('Se macro do podado no teste').replace(',', '.')}\,\% and specificity of {_v('Sp do podado no teste').replace(',', '.')}\,\%.
""" if TEM_V2 else "")
CASOS_ERRO += [
    (rf"The G-Mean on the board was {V['gm_fp32']}\,\%.", "G-Mean FP32"),
    (rf"The coverage was {V['cob_bruta']}\,\%.", "cobertura bruta"),
    (r"We evaluated 6\,638 examples.", "6638 janelas"),
    (rf"The model has {_mil(FV['par_pod'])} parameters.", "FV parâmetros do podado"),
]
CASOS_OK += rf"""
Com o rótulo corrigido, a divisão aleatória eleva a acurácia de {_v('acurácia por registro')}\,\% para {_v('acurácia aleatória, corrigido')}\,\%. A sensibilidade sobe de {_v('recall TV/FV por registro, corrigido')}\,\% para {_v('recall TV/FV aleatória, corrigido')}\,\%.
"""
CASOS_ERRO += [
    (rf"A sensibilidade sobe de {_v('recall TV/FV por registro, corrigido')}\,\%.", "FV recall TV/FV por registro"),
    # contexto na linha anterior não vale (só a frase anterior da mesma linha)
    ("Na divisão por registro, a acurácia caiu.\n" + rf"A sensibilidade foi {_v('recall TV/FV por registro, corrigido')}\,\%.",
     "FV recall TV/FV por registro"),
    (rf"O G-Mean do modelo podado foi {_c('97', '08')}\,\%.", "métrica do v17"),
    (rf"A cobertura da FV foi {_c('99', '17')}\,\%.", "cobertura do v17"),
    (rf"O podado teve acurácia de {_v('acurácia aleatória, corrigido')}\,\%.", "FV acurácia aleatória"),
    (rf"O modelo tem {_mil(FV['par_pod'])} parâmetros.", "FV parâmetros do podado"),
    (rf"O artigo tem {_mil(FV['par_rep'])} parâmetros.", "FV parâmetros da réplica"),
    (rf"O modelo usa {_mil(FV['par_art'])} parâmetros.", "FV parâmetros do artigo"),
    (rf"A acurácia foi {FV['acc_reg']:.4f}.".replace(".", ",", 1), "em fração"),
    (rf"A sensibilidade de FV foi {FV['rec_reg']:.3f}.".replace(".", ",", 1), "em fração"),
    (r"A poda foi feita sem comprometer a acurácia.", "sem comprometer"),
    (r"O label smoothing e o AdamW foram essenciais.", "essenciais"),
]
if TEM_V2:
    CASOS_ERRO += [
        (rf"O podado teve $S$ de {_v('S do denso no teste')}\,\%.", "FV S do denso no teste"),   # colisão com a dobra 2
        # a linha de Nagarajan sem a citação: o número volta a ser a S da retenção 1.00 sem contexto
        (rf"Nagarajan \etal{{}} 2026 & Batimentos & CNN 1D & Se 95,31, Sp {_v('S da retenção 1.00 (validação cruzada)')} \\", "FV S da retenção 1.00"),
        (rf"O denso teve Sp de {_v('Sp do podado no teste')}\,\%.", "FV Sp do podado no teste"),  # colisão com a semente 2
        (rf"A semente 1 teve $S$ de {_v('S da semente 2 no teste')}\,\%.", "FV S da semente 2"),
        (rf"Foram {_v('falsos alarmes por hora, denso')} janelas.", "FV falsos alarmes"),
        (rf"O denso teve $S$ de {_v('S do denso na validação cruzada')}\,\% no teste.".replace("denso", "modelo"),
         "FV S do denso na validação cruzada"),
        (rf"A Sp foi {_v('Sp VFDB fora da dobra, denso')}\,\%.", "FV limiar de Se"),
    ]


def autoteste():
    import tempfile
    erros = []
    with tempfile.TemporaryDirectory() as d:
        ok = Path(d) / "ok.tex"
        ok.write_text(CASOS_OK, encoding="utf-8")
        out, ach = confere(ok)
        for a in ach:
            erros.append(f"falso positivo: {a[1]} em: {a[4].strip()[:100]}")
        for rot, _, _ in PARES:  # cada par precisa ter sido exercitado no caso que passa
            if f"OK    {rot}: 0 ocorrência(s)" in out:
                erros.append(f"par sem ocorrência no caso que passa: {rot}")
        for frase, esperado in CASOS_ERRO:
            t = Path(d) / "erro.tex"
            t.write_text(frase + "\n", encoding="utf-8")
            _, ach = confere(t)
            if not any(esperado in a[1] for a in ach):
                erros.append(f"não pegou ({esperado}): {frase} -> {[a[1] for a in ach]}")
        t = Path(d) / "base.tex"
        t.write_text("O RTL reproduziu 80 janelas.\n", encoding="utf-8")
        _, ach = confere(t)
        b = Path(d) / "base.tsv"
        b.write_text("".join(f"{chave(a)}\n" for a in ach), encoding="utf-8")
        if compara_base(ach, b)[0]:
            erros.append("lista de conhecidas não absorveu a própria falha")
        t.write_text("O RTL reproduziu 80 janelas.\nA latência foi de 4,85 ms.\n", encoding="utf-8")
        novas = compara_base(confere(t)[1], b)[0]
        if len(novas) != 1 or "4,85" not in novas[0][1]:
            erros.append(f"lista de conhecidas: esperada 1 falha nova (4,85 ms), veio {[a[1] for a in novas]}")
    print(f"autoteste: {1 + len(CASOS_ERRO)} casos (1 arquivo que deve passar, {len(CASOS_ERRO)} frases que devem falhar)")
    for e in erros:
        print("  FALHA", e)
    print("autoteste:", "OK" if not erros else f"{len(erros)} FALHA(S)")
    return 1 if erros else 0


def main():
    args = sys.argv[1:]
    if args == ["--autoteste"]:
        return autoteste()
    saida = ML / "dados/confere_tcc.txt"
    base = ML / "dados/confere_tcc_conhecidas.tsv"
    grava = "--grava-base" in args
    if grava:
        args.remove("--grava-base")
    for opt in ("--saida", "--base"):
        if opt in args:
            i = args.index(opt)
            if opt == "--saida":
                saida = Path(args[i + 1])
            else:
                base = Path(args[i + 1])
            del args[i:i + 2]
    if len(args) != 1:
        raise SystemExit(__doc__)
    out, ach = confere(Path(args[0]).expanduser().resolve())
    if grava:
        base.write_text("".join(f"{chave(a)}\n" for a in ach), encoding="utf-8")
        print(f"lista de falhas conhecidas gravada: {base} ({len(ach)} falhas)")
    novas, n_conh, sumidas = compara_base(ach, base)
    out = out[:-1]  # troca a linha RESULTADO
    out.append(f"\nD. Falhas conhecidas do texto antigo ({base.name})")
    out.append(f"  {n_conh} falha(s) casada(s) com a lista; {sumidas} item(ns) da lista não ocorreram mais")
    for a in novas:
        out.append(f"  NOVA  [{a[0]}] {a[1]}: {a[2]}:{a[3]}: {' '.join(a[4].split())[:160]}")
    out.append(f"\nRESULTADO: {'CONFERE' if not novas else f'{len(novas)} FALHA(S) NOVA(S)'}"
               f" ({len(ach)} falha(s) no total, {n_conh} conhecida(s))")
    saida.parent.mkdir(parents=True, exist_ok=True)
    saida.write_text("\n".join(out) + "\n", encoding="utf-8")
    print("\n".join(out))
    return 1 if novas else 0


def chave(a):
    """Chave estável de um achado: rótulo, arquivo e frase normalizada (sem número de linha)."""
    return "\t".join((a[1], str(a[2]), " ".join(a[4].split())))


def compara_base(ach, base):
    """Devolve (achados novos, nº de achados conhecidos, nº de itens da lista sem ocorrência)."""
    from collections import Counter
    resto = Counter(base.read_text(encoding="utf-8").splitlines()) if base.exists() else Counter()
    novas, n_conh = [], 0
    for a in ach:
        k = chave(a)
        if resto[k] > 0:
            resto[k] -= 1
            n_conh += 1
        else:
            novas.append(a)
    return novas, n_conh, sum(resto.values())


if __name__ == "__main__":
    sys.exit(main())
