# RCA-002 Trade-off entre Métricas de Desempenho e Redução dos Hiperparâmetros

Após o treinamento da versão v2 do modelo, cujas métricas de desempenho foram satisfatórias, chegando a 100% de sensibilidade para a detecção da fibrilação atrial e classificação do ritmo normal sinusal. Visando conformidade com os requisitos de área disponível para o bloco da rede neural, foi proposta como mudança em relação à versão 2, uma troca entre as métricas de desempenho por redução dos hiperparâmetros, visto que a CNN referente ao estudo de caso de fibrilação ventricular não atendeu aos requisitos de área ocupada, conforme a imagem :

[INSERIR IMAGEM REFERENTE À CNN DE FIBRILAÇÃO VENTRICULAR]

A alteração se deu a partir de uma redução pela metade dos hiperparâmetros, de modo que antes tinha-se [8, 16, 32] e agora temos [4, 8, 16] canais de entrada para as 3 camadas convolucionais sequencialmente conectadas. Como consequência dessa mudança de projeto, a quantidade de pesos do modelo reduziu para 921.
