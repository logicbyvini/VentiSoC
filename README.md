<img width="1600" height="1059" alt="image" src="https://github.com/user-attachments/assets/9ea13564-f3c4-45bc-9f35-1d45ee412bb0" /><img width="1600" height="922" alt="image" src="https://github.com/user-attachments/assets/712bc4df-c4c7-45ff-9a37-5f876292f38e" />
Como é possível observar, na linha 91, o estado DONE foi atingido com sucesso. O fato do sinal tready estar constantemente em nível alto indica que foi utilizado um modelo ideal para o receptor
(tempo de escrita e leitura idealmente próximos de 0, já que o tready se encontra em nível alto ininterruptamente).

<img width="1600" height="1059" alt="image" src="https://github.com/user-attachments/assets/92c1bf55-3628-4e37-87c9-57a24adbf0c9" />
Aqui, como é possível ver, no index 30 existem "implicit elses", visto que conforme a arquitetura, surgem em razão da ausência da condicional "else" durante o uso das condicionais
"if-else", de modo que o EDA realize a inferência de um "else" implícito. Os index 30 referentes à linha 93 estão destacados em cor vermelha pelo fato de que a DUT(Design Under Test)
nunca atingiu o estado "DONE" ao mesmo tempo em que o sinal m_axis_tready estivesse em '0'.
