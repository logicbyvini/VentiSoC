# af_v18_stream — modo stream + validação do split de teste completo na Basys 3

Extensão do bundle `sw/af_v18` (que fica intocado). Mesmo SoC (NEORV32 + acelerador FA v18,
hash 4EBF3FF6, 50 MHz); muda só o firmware: autoteste de 32 janelas (igual ao v1) seguido de
**modo stream**, em que o PC envia janelas pela UART e recebe a predição.

## Resultado (2026-11-28, Basys 3, Vivado 2023.2)
- **6 638 / 6 638 janelas do split de teste bit-exatas** com o modelo INT8 (`afib_golden.bit_true_forward`), 0 erros.
- Métrica clínica na placa = modelo INT8: Sens 93,08 %, Spec 85,10 %, **G-Mean 89,00 %**, Acc 88,29 %
  (TP 2475, FN 184, TN 3386, FP 593).
- Por paciente: 06995 tem Spec 34,58 % (507 FPs, 85 % do total); limitação do modelo, não do HW.
- `hw_cycles` = 242 419 em todas as janelas (divergência D6, ver `sw/af_v18/reports/divergencia_latencia.md`).
- RTL validado == RTL entregue para tape-out (`hw/af/frontend/rtl`): ver `doc/hw_docs/rtl_tapeout_v18.sha256`.

Metodologia: janelas do split de teste inter-paciente do AFDB (mesmo pré-processamento e `scale_x`
do `export_ecg_vectors.py`). As janelas **não são contíguas no registro** (split agrupado por classe,
teto de 1000/classe). LTAFDB/NSRDB não foram usados (reservados ao teste externo).

## Reproduzir
1. Copiar `sw/af_v18` para fora do repo, substituir `rtl/neorv32/neorv32_imem_image.vhd` pela desta pasta.
2. `vivado -mode batch -source scripts/build.tcl` e `scripts/program.tcl`; btnC → autoteste PASS + `HELLO afib_stream v2`.
3. `python host/afib_live.py --no-plot --order as-is --patient <id> --max-windows 100000 --csv full_<id>.csv`
   (demo: `python host/afib_live.py --patient 06995 --speed 5 --max-windows 12`). Precisa de wfdb, numpy, matplotlib, pyserial.

Firmware: fonte em `~/Projetos/neorv32/sw/example/afib_cosim` (`make clean_all && make elf asm bin image`).
`firmware/v3_nao_validado/`: timeout no SLINK TX; **não compilado nem testado**.
