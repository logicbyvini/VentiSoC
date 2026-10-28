#include <neorv32.h>
#include <stdint.h>
#include "ecg_data.h" // Aspas duplas, pois é um arquivo local do seu projeto

// Verifique se os nomes batem com os gerados pelo Python no seu header
// const uint32_t ecg_test_data[NUM_TEST_WINDOWS][WINDOW_SIZE];
// const uint32_t ecg_test_labels[NUM_TEST_WINDOWS];

// Alinhamento rígido com as Labels geradas pelo seu Python (Golden Model)
#define LABEL_NORMAL     0
#define LABEL_RUIDO      1
#define LABEL_FIBRILACAO 2

/**
 * @brief  Infere a classe baseada na lógica ArgMax.
 * @param  raw_word_0 Logit Ruído [31:16] e Normal [15:0]
 * @param  raw_word_1 Logit Fibrilação [15:0]
 * @return Retorna o padrão da label do Python (0, 1 ou 2)
 */
uint32_t cnn_inference(uint32_t raw_word_0, uint32_t raw_word_1) {
    int16_t logit_normal     = (int16_t)(raw_word_0 & 0x0000FFFF);
    int16_t logit_ruido      = (int16_t)((raw_word_0 & 0xFFFF0000) >> 16);
    int16_t logit_fibrilacao = (int16_t)(raw_word_1 & 0x0000FFFF);

    int16_t max_val = logit_normal;
    uint32_t inferred_class = LABEL_NORMAL;

    if (logit_ruido > max_val) {
        max_val = logit_ruido;
        inferred_class = LABEL_RUIDO;
    }
    
    if (logit_fibrilacao > max_val) {
        max_val = logit_fibrilacao;
        inferred_class = LABEL_FIBRILACAO;
    }

    return inferred_class;
}

int main() {
    uint32_t raw_logits[2];
    uint32_t resultado_classe;
    
    uint32_t total_acertos = 0; // Nosso Scoreboard local

    // Inicializa o Hardware
    neorv32_slink_setup(0); 
    
    // Configura UART0 para baudrate 19200 (para debug e Scoreboard via terminal)
    neorv32_uart0_setup(19200, 0);
    neorv32_uart0_printf("\n--- INICIANDO ACELERADOR CNN (Hardware-in-the-Loop) ---\n");

    // Loop de inferência e validação
    for (int i = 0; i < NUM_TEST_WINDOWS; i++) {
        
        // Fase de TX (Estímulo)
        for (int j = 0; j < WINDOW_SIZE; j++) {
            while (neorv32_slink_tx_full()); // Aguarda buffer liberar
            neorv32_slink_put(ecg_test_data[i][j]); 
        }

        // Fase de RX (Coleta de Logits)
        while (neorv32_slink_rx_empty());
        raw_logits[0] = neorv32_slink_get();
        
        while (neorv32_slink_rx_empty());
        raw_logits[1] = neorv32_slink_get();

        // Processamento
        resultado_classe = cnn_inference(raw_logits[0], raw_logits[1]);

        // Modelo matemático de referência
        uint32_t expected_label = ecg_test_labels[i];
        
        neorv32_uart0_printf("Janela [%d]: Previsto=%d | Esperado=%d -> ", i, resultado_classe, expected_label);

        if (resultado_classe == expected_label) {
            neorv32_uart0_printf("PASSOU (HIT)\n");
            total_acertos++;
        } else {
            neorv32_uart0_printf("FALHOU (MISS)\n");
        }

        // Atuação Visual na FPGA
        // Mapeamos para LEDs (Ex: LED0 acende para Normal, LED1 p/ Ruído, etc)
        neorv32_gpio_port_set(1 << resultado_classe); 
    }

    // Resultado Final
    neorv32_uart0_printf("\nResultado Final\n");
    neorv32_uart0_printf("Acertos: %d de %d\n", total_acertos, NUM_TEST_WINDOWS);

    return 0;
}
