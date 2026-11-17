import torch
import torch.nn as nn
from treinar_cnn_fv import VentricularFibrillationCNN

def to_q5_10(tensor):
    """Converte um tensor float do PyTorch para Q5.10 (multiplica por 1024 e arredonda)"""
    # Fixa limites do int16 para evitar overflow catastrófico
    return torch.clamp(torch.round(tensor * 1024.0), -32768, 32767).to(torch.int16).tolist()

def format_sv_array_1d(data):
    return "'{" + ", ".join([str(x) for x in data]) + "}"

def format_sv_array_2d(data):
    return "'{\n        " + ",\n        ".join([format_sv_array_1d(row) for row in data]) + "\n    }"

def format_sv_array_3d(data):
    return "'{\n    " + ",\n    ".join([format_sv_array_2d(mat) for mat in data]) + "\n}"

def get_bn_params(bn_layer):
    """Calcula os pesos dobrados W_bn e B_bn do BatchNorm"""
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
    print("[INFO] Carregando modelo podado (6, 12, 19)...")
    model = VentricularFibrillationCNN(c1=6, c2=12, c3=19)
    model.load_state_dict(torch.load('cnn_fv_pytorch_melhor_3classes_PODADA.pt', map_location='cpu'))
    model.eval()

    # Mapeamento das camadas baseado na sua classe Sequential
    # features[0]=Conv1, [1]=BN1 | [4]=Conv2, [5]=BN2 | [8]=Conv3, [9]=BN3
    # classifier[2]=Linear(FC)
    
    with open("weights_pkg.sv", "w") as f:
        f.write("`timescale 1ns / 1ps\n\n")
        f.write("package weights_pkg;\n\n")
        
        print("[INFO] Extraindo Conv1 + BN1...")
        # PyTorch Conv1d weight é [out, in, kernel]. Verilog espera [out, kernel, in].
        w_conv1 = model.features[0].weight.detach().permute(0, 2, 1)
        w_bn1, b_bn1 = get_bn_params(model.features[1])
