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
  C. Aviso (não falha): separador de milhar não uniforme no documento.
Fora do v0: números da FV, integração com confere_cobertura_docs.py e leitura do .log de compilação.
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
TCC1_INVAL = r"(?=.*(TCC1|TCC\s*1|primeira etapa))(?=.*invalidad)"  # "relatado no TCC1, invalidado"
HEX = re.compile(r"\b(?=[0-9a-fA-F]*[a-fA-F])(?=[0-9a-fA-F]*\d)[0-9a-fA-F]{7,40}\b")
P = "[,.]"  # vírgula ou ponto decimal; literais partidos para o arquivo não casar consigo mesmo

PROIBIDO = [
    # (rótulo, padrão, exceção na mesma frase ou None)
    *[(f"métrica do v17/v17b como atual ({x})", ANTES + x.replace(",", P) + r"(?!\d)", HIST)
      for x in ("88,43", "95,94", "81,50", "97,08", "89,13", "69,43", "69,37")],
    ("cobertura com waivers do v17/v18 (95,9x)", ANTES + "95" + P + "97" + r"(?!\d)", None),
    ("cobertura do v17 (99,1x)", ANTES + "99" + P + "17" + r"(?!\d)", None),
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
]
BITEXATO = (r"bit[- ]exa(t|ct)", r"placa|FPGA|Basys")
PYNQ = (r"pynq", r"\bFV\b|ventricular|alvo")   # PYNQ-Z2 só pode aparecer como alvo da FV

PARES = [
    # (rótulo, padrão do número, contexto exigido na mesma frase)
    (f"G-Mean FP32 {V['gm_fp32']}", decimal(V["gm_fp32"]), r"FP32|ponto flutuante|PyTorch"),
    (f"G-Mean INT8 {V['gm_int8']}", decimal(V["gm_int8"]), r"INT8|inteir|placa|Basys|FPGA"),
    (f"ciclos do núcleo {V['cic_nucleo']}", inteiro(V["cic_nucleo"]), r"n[úu]cleo|especifica|spec|RTL"),
    (f"ciclos medidos na placa {V['cic_placa']}", inteiro(V["cic_placa"]), r"placa|wrapper|FPGA|Basys"),
    (f"ciclos medidos no GLS {V['cic_gls']}", inteiro(V["cic_gls"]), r"GLS|n[íi]vel de portas|gate"),
    (f"latência medida {V['lat_placa_ms']} ms", decimal(V["lat_placa_ms"]), r"placa|medid|FPGA|Basys"),
    (f"cobertura bruta {V['cob_bruta']}", decimal(V["cob_bruta"]), r"(?=.*cobertura)(?=.*brut)"),
    (f"{V['jan_teste']} janelas de teste", inteiro(V["jan_teste"]), r"janela"),
    (f"{V['mesma_dec']}/{V['jan_teste']} mesma decisão",
     r"(?<![\d.,])" + inteiro(V["mesma_dec"], True) + r"\s*/\s*" + inteiro(V["jan_teste"], True) + r"(?!\d)", r"placa|mesma decis|FPGA|Basys"),
    (f"{V['jan_gls']}/{V['jan_gls']} janelas do GLS/RTL", rf"(?<!\d){V['jan_gls']}\s*/\s*{V['jan_gls']}(?!\d)",
     r"GLS|RTL|simula"),
    (f"{V['jan_fw']}/{V['jan_fw']} janelas do firmware", rf"(?<!\d){V['jan_fw']}\s*/\s*{V['jan_fw']}(?!\d)",
     r"firmware|placa|FPGA|Basys"),
    (f"{V['testes']}/{V['testes']} regressão", rf"(?<!\d){V['testes']}\s*/\s*{V['testes']}(?!\d)",
     r"regress|UVM|teste"),
]


def confere(tex):
    """Devolve (linhas do relatório, achados); achado = (seção, rótulo, arquivo, linha, frase)."""
    linhas = ler(tex, tex.parent, set())
    lista = list(frases(linhas))
    out, ach = [], []
    out.append(f"# confere_tcc.py v0 sobre {tex.name} ({len({a for a, _, _ in linhas})} arquivos, "
               f"{len(linhas)} linhas sem comentários e sem listagens)")
    out.append("# valores das fontes: " + ", ".join(f"{k}={v}" for k, v in V.items()))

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
        if tem(PYNQ[0], f) and not tem(PYNQ[1], f):
            achado("A", "PYNQ-Z2 como plataforma implementada (só alvo da FV)", arq, n, f)
        for h in HEX.findall(f):
            if h.upper() != "4EBF3FF6":
                achado("A", "referência interna: hash", arq, n, f)
        for m in re.finditer(r"(\d+)\s+janelas\s+distintas", f):
            if int(m.group(1)) != V["jan_dist"]:
                achado("A", f"janelas distintas = {m.group(1)} (fonte: {V['jan_dist']})", arq, n, f)
    if not ach:
        out.append("  OK    nenhuma ocorrência")

    out.append("\nB. Pares número <-> contexto (mesma frase ou linha de tabela)")
    for rot, pat, ctx in PARES:
        ocs = [(a, n, f) for a, n, f in lista if re.search(pat, f)]
        ruins = [(a, n, f) for a, n, f in ocs if not tem(ctx, f)]
        for a, n, f in ruins:
            achado("B", f"{rot} sem contexto /{ctx}/", a, n, f)
        if not ruins:
            out.append(f"  OK    {rot}: {len(ocs)} ocorrência(s)")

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
    (r"O teste da FA é independente.", "independente"),
    (r"Ver \nolinkurl{x/y}.", "nolinkurl"),
    (r"Ver o script treino.py.", ".py/.md"),
    (r"Conforme o commit 6da76ab.", "hash"),
    (r"Como no handoff.", "handoff"),
    (r"A divergência D5 foi resolvida.", "D1–D11"),
    (r"Conforme o item 17a.", "itens numerados"),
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
