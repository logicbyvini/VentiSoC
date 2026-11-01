#include "svdpi.h"         // CABECALHO OBRIGATORIO CADENCE DPI
#include <torch/script.h>  // Header do LibTorch
#include <iostream>
#include <memory>
#include <vector>

// Exportar a função com "C" linkage
extern "C" {

    torch::jit::script::Module module;
    bool is_model_loaded = false;

    // Função de inicialização
    int init_golden_model(const char* model_path) {
        try {
            module = torch::jit::load(model_path);
            is_model_loaded = true;
            std::cout << "[DPI-C C++] Modelo TorchScript carregado com sucesso de: " << model_path << std::endl;
            return 1; // Sucesso (1 para bater com o check do SV)
        }
        catch (const c10::Error& e) {
            std::cerr << "[DPI-C C++] Erro ao carregar o modelo: " << e.what() << std::endl;
            return 0; // Falha
        }
    }

    // Função principal de inferência
    int run_inference(const short* ecg_data_in, int window_size, short* logits_out) {
        if (!is_model_loaded) {
            std::cerr << "[DPI-C C++] Erro: Modelo nao carregado. Chame init_golden_model primeiro." << std::endl;
            return 0;
        }

        // 1. Converter array C para Tensor
        std::vector<float> ecg_floats(window_size);
        for(int i = 0; i < window_size; i++) {
            ecg_floats[i] = (float)ecg_data_in[i] / 1024.0f; 
        }

        auto options = torch::TensorOptions().dtype(torch::kFloat32);
        torch::Tensor input_tensor = torch::from_blob(ecg_floats.data(), {1, 1, window_size}, options).clone();

        std::vector<torch::jit::IValue> inputs;
        inputs.push_back(input_tensor);

        // 2. Executar o Forward Pass
        torch::Tensor output_tensor;
        try {
            output_tensor = module.forward(inputs).toTensor();
        } catch (const c10::Error& e) {
            std::cerr << "[DPI-C C++] Erro durante a inferencia: " << e.what() << std::endl;
            return 0;
        }

	// 3. Extrair resultados com Saturação Q6.10 (Hardware Eq)
        float* out_data = output_tensor.data_ptr<float>();
        for (int i = 0; i < 3; i++) {
            float scaled_val = out_data[i] * 1024.0f;
            
            // Emula o teto/piso arquitetural de 16-bits (Q6.10)
            if (scaled_val > 32767.0f) {
                logits_out[i] = 32767;
            } else if (scaled_val < -32768.0f) {
                logits_out[i] = -32768;
            } else {
                logits_out[i] = (short)scaled_val;
            }
        }

        return 1; // Sucesso
    }
}
