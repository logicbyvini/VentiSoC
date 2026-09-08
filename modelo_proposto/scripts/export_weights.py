#!/usr/bin/env python3

import sys
from pathlib import Path
import torch
import torch.nn as nn

# Garante a resolução correta dos imports locais
sys.path.append(str(Path(__file__).resolve().parent))

# Importa a topologia da rede e os caminhos padronizados
from treinar_cnn_fv import VentricularFibrillationCNN, MODELS_DIR, BASE_DIR


def to_q5_10(tensor):
    """Converte um tensor float do PyTorch para Q5.10 (multiplica por 1024 e arredonda)."""
    return torch.clamp(torch.round(tensor * 1024.0), -32768, 32767).to(torch.int16).tolist()


def format_sv_array_1d(data):
    return "'{" + ", ".join([str(x) for x in data]) + "}"


def format_sv_array_2d(data):
    return "'{\n        " + ",\n        ".join([format_sv_array_1d(row) for row in data]) + "\n    }"


def format_sv_array_3d(data):
    return "'{\n    " + ",\n    ".join([format_sv_array_2d(mat) for mat in data]) + "\n}"


def get_bn_params(bn_layer):
    """Calcula os pesos dobrados W_bn e B_bn do BatchNorm (Batch Normalization Folding)."""
    w = bn_layer.weight.detach()
    b = bn_layer.bias.detach()
    m = bn_layer.running_mean.detach()
    v = bn_layer.running_var.detach()
    eps = bn_layer.eps
    
    # Fórmulas matemáticas do BN Folding
    w_bn = w / torch.sqrt(v + eps)
    b_bn = b - m * w_bn
    return to_q5_10(w_bn), to_q5_10(b_bn)


def export_to_systemverilog():
    print("[INFO] Instanciando modelo podado campeão (6, 12, 19)...")
    model = VentricularFibrillationCNN(c1=6, c2=12, c3=19)
    
    caminho_modelo = MODELS_DIR / "cnn_fv_pytorch_melhor_3classes_PODADA.pt"
    
    if not caminho_modelo.exists():
        print(f"[ERRO CRÍTICO] Arquivo de pesos não encontrado: {caminho_modelo}")
        sys.exit(1)
        
    print(f"[INFO] Carregando pesos de: {caminho_modelo}")
    
    checkpoint = torch.load(caminho_modelo, map_location='cpu', weights_only=True)
    if isinstance(checkpoint, dict) and 'state_dict' in checkpoint:
        model.load_state_dict(checkpoint['state_dict'])
    else:
        model.load_state_dict(checkpoint)
        
    model.eval()

    # Destino preferencial: pasta rtl/ do projeto
    rtl_dir = BASE_DIR / "rtl"
    if rtl_dir.exists():
        output_file = rtl_dir / "weights_pkg.sv"
    else:
        output_file = Path("weights_pkg.sv")

    print(f"[INFO] Gerando pacote SystemVerilog em: {output_file}")

    with open(output_file, "w") as f:
        f.write("`timescale 1ns / 1ps\n\n")
        f.write("package weights_pkg;\n\n")
        
        # ==========================================
        # CONV 1 + BN 1
        # ==========================================
        print("[INFO] Extraindo Conv1 + BN1...")
        w_conv1 = model.features[0].weight.detach().permute(0, 2, 1)
        w_bn1, b_bn1 = get_bn_params(model.features[1])
        
        w_conv1_list = to_q5_10(w_conv1)
        s = w_conv1.shape 
        
        f.write(f"    // ---- Camada 1: Conv1 + BN1 ----\n")
        f.write(f"    localparam signed [15:0] W_CONV1 [0:{s[0]-1}][0:{s[1]-1}][0:{s[2]-1}] = {format_sv_array_3d(w_conv1_list)};\n")
        f.write(f"    localparam signed [15:0] W_BN1 [0:{len(w_bn1)-1}] = {format_sv_array_1d(w_bn1)};\n")
        f.write(f"    localparam signed [15:0] B_BN1 [0:{len(b_bn1)-1}] = {format_sv_array_1d(b_bn1)};\n\n")

        # ==========================================
        # CONV 2 + BN 2
        # ==========================================
        print("[INFO] Extraindo Conv2 + BN2...")
        w_conv2 = model.features[4].weight.detach().permute(0, 2, 1)
        w_bn2, b_bn2 = get_bn_params(model.features[5])
        
        w_conv2_list = to_q5_10(w_conv2)
        s = w_conv2.shape
        
        f.write(f"    // ---- Camada 2: Conv2 + BN2 ----\n")
        f.write(f"    localparam signed [15:0] W_CONV2 [0:{s[0]-1}][0:{s[1]-1}][0:{s[2]-1}] = {format_sv_array_3d(w_conv2_list)};\n")
        f.write(f"    localparam signed [15:0] W_BN2 [0:{len(w_bn2)-1}] = {format_sv_array_1d(w_bn2)};\n")
        f.write(f"    localparam signed [15:0] B_BN2 [0:{len(b_bn2)-1}] = {format_sv_array_1d(b_bn2)};\n\n")

        # ==========================================
        # CONV 3 + BN 3
        # ==========================================
        print("[INFO] Extraindo Conv3 + BN3...")
        w_conv3 = model.features[8].weight.detach().permute(0, 2, 1)
        w_bn3, b_bn3 = get_bn_params(model.features[9])
        
        w_conv3_list = to_q5_10(w_conv3)
        s = w_conv3.shape
        
        f.write(f"    // ---- Camada 3: Conv3 + BN3 ----\n")
        f.write(f"    localparam signed [15:0] W_CONV3 [0:{s[0]-1}][0:{s[1]-1}][0:{s[2]-1}] = {format_sv_array_3d(w_conv3_list)};\n")
        f.write(f"    localparam signed [15:0] W_BN3 [0:{len(w_bn3)-1}] = {format_sv_array_1d(w_bn3)};\n")
        f.write(f"    localparam signed [15:0] B_BN3 [0:{len(b_bn3)-1}] = {format_sv_array_1d(b_bn3)};\n\n")

        # ==========================================
        # FULLY CONNECTED (LINEAR)
        # ==========================================
        print("[INFO] Extraindo Camada Linear (Classifier)...")
        w_fc = model.classifier[2].weight.detach()
        b_fc = model.classifier[2].bias.detach()
        
        w_fc_list = to_q5_10(w_fc)
        b_fc_list = to_q5_10(b_fc)
        s = w_fc.shape 
        
        f.write(f"    // ---- Camada de Saída (Fully Connected) ----\n")
        f.write(f"    localparam signed [15:0] W_FC [0:{s[0]-1}][0:{s[1]-1}] = {format_sv_array_2d(w_fc_list)};\n")
        f.write(f"    localparam signed [15:0] B_FC [0:{len(b_fc_list)-1}] = {format_sv_array_1d(b_fc_list)};\n\n")

        f.write("endpackage\n")
        
    print(f"[OK] Sucesso! Arquivo '{output_file}' gerado com sucesso!")


if __name__ == "__main__":
    export_to_systemverilog()
