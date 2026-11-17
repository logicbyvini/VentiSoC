## RCA-001 - Overfitting e Instabilidade de Treinamento
	Após realizar a simulação com lotes contendo 32 janelas, learning rate configurado em 0.001 e weight_decay em 1e-6 (sem dropout), o gráfico de perdas x épocas apresentou um comportamento de instabilidade e alta variância. Além disso, foi observado que a curva referente à perda durante o treinamento apresentou um comportamento abrupto, atingindo rapidamente uma perda nula e estabilizando constantemente nesse mesmo valor, o que indica overfitting, ou seja, a rede não abstraiu padrões genéricos para a realização das classificações. Além disso, o comportamento de alta variância foi observada na curva, o que se dá pelo fato de que o número de janelas por lote é consideravelmente baixo quando comparado com o número de janelas total(88.368 janelas) do dataset de treinamento (essa disparidade provocou um alto ruído estocástico na atualização dos gradientes).
	Em razão disso, foram realizadas as seguintes modificações :
		 Redução do weight_decay, de 1e-6 para 1e-3, deixando os pesos mais próximos de zero, reduzindo o overfitting.
		 Adição de uma camada de dropout,  antes da camada linear final. Durante o treinamento, aleatoriamente zera alguns dos elementos do tensor de entrada com probabilidade p, recebendo como argumento a probabilidade de zerar os elementos do tensor de entrada:
		 	 dropout(p, inplace)
		 	 Documentação de referência : ttps://docs.pytorch.org/docs/2.15/generated/torch.nn.Dropout.html
		 O dropout reduz overfitting pois uma parcela dos neurônios é desligada durante o treinamento de forma aleatória e os neurônios desativados mudam aleatoriamente a cada nova iteração. O dropout força cada neurônio a não depender entre si para corrigirem erros um do outro, fazendo com que cada neurônio aprenda características por conta própria. Além disso, há o efeito de ensemble (equivale a combincação de várias subredes) e melhoria na generalização
		 
	Versão Antiga : v1
	Versão com os presentes incrementos : v2
