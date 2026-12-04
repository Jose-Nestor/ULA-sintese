# ULA de 8 bits — Síntese lógica com TCL

**CI Inovador 2 | Trabalho Final — Arquitetura ASIC e FPGA**  
**Professor:** Prof. Dr. Alexandre Coelho

## 1. Objetivo

Este projeto implementa uma Unidade Lógica e Aritmética (ULA) combinacional de 8 bits em SystemVerilog. O circuito realiza 16 operações, sendo oito lógicas e oito aritméticas. O fluxo inclui simulação RTL, síntese lógica automatizada com TCL no Cadence Genus para duas bibliotecas tecnológicas e simulação funcional das netlists no Cadence Xcelium.

O mesmo testbench é utilizado nas três simulações para verificar se os resultados obtidos correspondem aos valores esperados.

## 2. Especificação funcional

O módulo principal é `ula8`, definido em `rtl/ula8.sv`.

| Sinal | Direção | Largura | Descrição |
| --- | --- | ---: | --- |
| `a` | Entrada | 8 bits | Primeiro operando sem sinal |
| `b` | Entrada | 8 bits | Segundo operando sem sinal |
| `m` | Entrada | 1 bit | Modo: 1 = lógico; 0 = aritmético |
| `s` | Entrada | 3 bits | Seleção da operação |
| `f` | Saída | 8 bits | Resultado |

### 2.1. Operações implementadas

| `s[2:0]` | Modo lógico (`m = 1`) | Modo aritmético (`m = 0`) |
| --- | --- | --- |
| `000` | `~a` (NOT A) | `a + b` |
| `001` | `~(a \| b)` (NOR) | `a - b` |
| `010` | `~(a & b)` (NAND) | `a * b` |
| `011` | `~(a ^ b)` (XNOR) | `a / b` |
| `100` | `a & b` (AND) | `a - 1` |
| `101` | `a \| b` (OR) | `b - 1` |
| `110` | `a ^ b` (XOR) | `a + ~b` |
| `111` | `~b` (NOT B) | `~a + b` |

### 2.2. Decisões de implementação

- Os operandos são tratados como valores inteiros sem sinal de 8 bits (0 a 255).
- A saída contém somente os oito bits menos significativos do resultado. As operações de soma, subtração, multiplicação e decremento seguem, portanto, a aritmética módulo 256. Por exemplo, `255 + 1 = 0` e `0 - 1 = 255` na saída.
- A divisão retorna o quociente inteiro, descartando o resto. Por exemplo, `7 / 2 = 3`.
- **Divisão por zero:** quando `m = 0`, `s = 011` e `b = 0`, a saída é `8'h00`, independentemente de `a`.
- O operador `~` representa a negação bit a bit. As operações `a + ~b` e `~a + b` não incluem um incremento adicional.
- A ULA é implementada por lógica combinacional (`always @(*)`), sem clock, reset ou elementos de armazenamento previstos.

## 3. Estrutura de diretórios

A estrutura a seguir apresenta os arquivos principais e os resultados gerados. Os diretórios de saída são criados durante a execução conforme as instruções deste README.

```text
ULA-sintese/
├── README.md
├── rtl/
│   └── ula8.sv
├── tb/
│   └── ula8_tb.sv
├── scripts/
│   ├── synth_180nm.tcl
│   └── synth_45nm.tcl
├── lib/
│   ├── gf180mcu_fd_sc_mcu7t5v0__tt_025C_1v80.lib
│   ├── gf180mcu_fd_sc_mcu7t5v0.v
│   ├── primitives.v
│   ├── slow_vdd1v0_basicCells.lib
│   └── slow_vdd1v0_basicCells.v
├── netlist/
│   ├── ula8_180nm.v
│   └── ula8_45nm.v
├── reports/
│   ├── 180nm/
│   │   ├── area.txt
│   │   ├── power.txt
│   │   ├── gates.txt
│   │   └── timing.txt
│   └── 45nm/
│       ├── area.txt
│       ├── power.txt
│       ├── gates.txt
│       └── timing.txt
├── logs/
│   ├── simulacao_180nm.log
│   └── simulacao_45nm.log
└── simulacao_rtl.log
```

| Diretório/arquivo | Finalidade |
| --- | --- |
| `rtl/` | Descrição SystemVerilog da ULA |
| `tb/` | Testbench autochecking reutilizado nas simulações |
| `scripts/` | Scripts TCL de síntese das duas tecnologias |
| `lib/` | Bibliotecas Liberty (`.lib`) para síntese e modelos Verilog (`.v`) para simulação |
| `netlist/` | Circuitos Verilog mapeados para as células tecnológicas |
| `reports/` | Relatórios de área, potência, células e timing |
| `logs/` e `simulacao_rtl.log` | Evidências de execução e resultados das simulações |

## 4. Pré-requisitos e configuração

O projeto foi desenvolvido e executado em ambiente Linux com as seguintes ferramentas:

| Ferramenta | Versão utilizada | Finalidade |
| --- | --- | --- |
| Cadence Genus | `21.10-p002_1` | Síntese lógica |
| Cadence Xcelium | `24.09-s001` | Compilação, elaboração e simulação |
| SystemVerilog | — | RTL e testbench |
| TCL | Interpretador do Genus | Automação da síntese |

É necessário ter acesso às instalações e licenças das ferramentas Cadence, com os comandos `genus` e `xrun` disponíveis no `PATH`. A configuração das licenças e os caminhos de instalação dependem do ambiente do laboratório.

### 4.1. Bibliotecas tecnológicas

| Tecnologia | Biblioteca Liberty | Condição utilizada |
| --- | --- | --- |
| GF180MCU — 180 nm | `gf180mcu_fd_sc_mcu7t5v0__tt_025C_1v80.lib` | TT, 1,8 V, 25 °C |
| basicCells — identificada como 45 nm no projeto | `slow_vdd1v0_basicCells.lib` | Slow, 0,9 V, 125 °C (`PVT_0P9V_125C`) |

A identificação da segunda tecnologia como 45 nm segue a referência `zambezi45` encontrada no cabeçalho do modelo Verilog fornecido. Apesar de o nome da biblioteca conter `vdd1v0`, sua condição nominal registrada no Liberty e utilizada no relatório é de 0,9 V.

Para simular as netlists, utilizam-se os modelos Verilog correspondentes: `gf180mcu_fd_sc_mcu7t5v0.v` em conjunto com `primitives.v`, e `slow_vdd1v0_basicCells.v`.

### 4.2. Preparação do ambiente

Todos os comandos de terminal deste README devem ser executados **na raiz do projeto**, isto é, no diretório que contém `rtl/`, `tb/`, `lib/` e `scripts/`.

```bash
cd ULA-sintese
mkdir -p logs netlist reports/180nm reports/45nm
```

Os scripts utilizam caminhos relativos. Se a estrutura de pastas ou os nomes dos arquivos forem alterados, ajustar as variáveis `TOP`, `RTL`, `LIB`, `TECH`, `REPORT_DIR` e `NETLIST_DIR` nos scripts conforme necessário, além dos caminhos nos comandos de simulação.

## 5. Simulação RTL

O testbench `tb/ula8_tb.sv`, módulo `ula8_tb`, realiza 96 testes dirigidos, distribuídos em seis casos por operação (48 lógicos e 48 aritméticos). São exercitados casos típicos, operandos nulos, padrões complementares, overflow, underflow, divisão inteira e divisão por zero.

A task `check` aplica os estímulos, aguarda a estabilização e compara a saída `f` com o resultado esperado por meio do operador `===`. O testbench contabiliza aprovações e falhas e utiliza `$fatal` caso a verificação não seja aprovada.

O `timescale` é `1ns/1ps` e `SETTLE_TIME = 5` corresponde a uma espera de 5 ns por teste. Assim, os 96 testes totalizam 480 ns de tempo simulado. Esse intervalo não é uma restrição temporal de síntese nem uma medida do atraso real da ULA.

### 5.1. Compilar e executar

```bash
xrun -64bit -sv rtl/ula8.sv tb/ula8_tb.sv \
    -top ula8_tb -access +rwc -l simulacao_rtl.log
```

O comando `xrun` realiza a compilação, a elaboração e a simulação. A opção `-top` seleciona o testbench como módulo de topo; `-access +rwc` permite acesso aos sinais para depuração; `-l` define o arquivo de log.

### 5.2. Verificar o resultado

```bash
tail -n 12 simulacao_rtl.log
```

O resultado de referência está apresentado na seção 8.

## 6. Síntese lógica com Cadence Genus

Os scripts `scripts/synth_180nm.tcl` e `scripts/synth_45nm.tcl` utilizam o mesmo RTL e o mesmo fluxo, alterando a biblioteca tecnológica e os destinos dos arquivos de saída.

| Comando Genus | Função |
| --- | --- |
| `read_lib` | Carrega a biblioteca tecnológica |
| `read_hdl -sv` | Lê o RTL em SystemVerilog |
| `elaborate` | Elabora o módulo `ula8` |
| `check_design -unresolved` | Verifica referências não resolvidas e módulos vazios |
| `syn_gen` | Realiza síntese para lógica genérica |
| `syn_map` | Mapeia para células da biblioteca |
| `syn_opt` | Otimiza o circuito mapeado |
| `report gates/area/power/timing` | Gera relatórios |
| `write_hdl` | Exporta a netlist Verilog |

### 6.1. Tecnologia de 180 nm

No terminal Linux:

```bash
genus
```

No console do Genus:

```tcl
source scripts/synth_180nm.tcl
```

Após a mensagem `SINTESE CONCLUIDA - 180nm`, verifique se não há erros e encerre a sessão com `exit`.

### 6.2. Tecnologia de 45 nm (basicCells)

Inicie uma **nova sessão** do Genus no terminal, para não reutilizar o projeto ou as bibliotecas carregadas na sessão anterior:

```bash
genus
```

No console do Genus:

```tcl
source scripts/synth_45nm.tcl
```

Após a mensagem `SINTESE CONCLUIDA - 45nm`, verifique se não há erros e encerre a sessão com `exit`.

### 6.3. Consultar os resultados da síntese

| Arquivo gerado | 180 nm | 45 nm |
| --- | --- | --- |
| Netlist | `netlist/ula8_180nm.v` | `netlist/ula8_45nm.v` |
| Área | `reports/180nm/area.txt` | `reports/45nm/area.txt` |
| Potência | `reports/180nm/power.txt` | `reports/45nm/power.txt` |
| Células | `reports/180nm/gates.txt` | `reports/45nm/gates.txt` |
| Timing | `reports/180nm/timing.txt` | `reports/45nm/timing.txt` |

No terminal Linux, consulte os relatórios de área e potência:

```bash
cat reports/180nm/area.txt reports/180nm/power.txt
cat reports/45nm/area.txt reports/45nm/power.txt
```

A execução dos scripts sobrescreve as netlists e os relatórios de mesmo nome. Os scripts não definem restrições temporais explícitas; por isso, os relatórios de timing podem omitir caminhos não restringidos e não demonstram atendimento a uma meta de desempenho.

## 7. Simulação em nível de portas (Gate-Level Simulation)

As netlists sintetizadas mantêm o nome de módulo `ula8`. Assim, o testbench original pode ser reutilizado sem alterações. Em cada execução, deve-se compilar apenas a netlist da tecnologia selecionada e seus modelos de células, sem incluir simultaneamente `rtl/ula8.sv` ou a netlist da outra tecnologia.

### 7.1. GF180MCU — 180 nm

```bash
xrun -64bit -sv \
    +define+FUNCTIONAL \
    lib/primitives.v \
    lib/gf180mcu_fd_sc_mcu7t5v0.v \
    netlist/ula8_180nm.v \
    tb/ula8_tb.sv \
    -top ula8_tb -access +rwc \
    -l logs/simulacao_180nm.log
```

A macro `FUNCTIONAL` desabilita os blocos `specify` protegidos por essa condição nos modelos GF180MCU. O arquivo `primitives.v` fornece as primitivas utilizadas pelos modelos das células.

### 7.2. basicCells — 45 nm

```bash
xrun -64bit -sv \
    lib/slow_vdd1v0_basicCells.v \
    netlist/ula8_45nm.v \
    tb/ula8_tb.sv \
    -top ula8_tb -access +rwc \
    -l logs/simulacao_45nm.log
```

O modelo Verilog basicCells inclui suas próprias primitivas, dispensando o arquivo `primitives.v` da GF180MCU. Não foi necessária a macro `FUNCTIONAL` nessa simulação.

As duas simulações são funcionais, sem anotação de atrasos por SDF. Portanto, não validam o atraso de propagação físico do circuito.

## 8. Verificação dos resultados das simulações

Em uma execução bem-sucedida, cada teste imprime `[PASS]` seguido da operação, dos operandos, dos sinais de controle e da saída. Uma divergência imprime `[FAIL]`, a saída obtida e o resultado esperado.

O relatório final esperado em cada uma das três simulações é:

```text
--------------------------------
RELATORIO FINAL
Total de testes : 96
Testes aprovados: 96
Testes reprovados: 0
--------------------------------
VERIFICACAO APROVADA
```

Para consultar os resumos e localizar eventuais falhas:

```bash
for log in simulacao_rtl.log logs/simulacao_180nm.log logs/simulacao_45nm.log; do
    echo "=== $log ==="
    tail -n 12 "$log"
    grep -nF '[FAIL]' "$log"
done
```

A ausência de linhas `[FAIL]`, isoladamente, não comprova aprovação: confirme também que o log contém o relatório final com 96 testes aprovados, zero reprovados e que não houve erros de compilação, elaboração ou execução. O testbench termina normalmente com `$finish` em caso de sucesso e com `$fatal(1, ...)` em caso de reprovação.

Para comparar as linhas de aprovação entre RTL e netlists (em Bash):

```bash
diff -u <(grep '^\[PASS\]' simulacao_rtl.log) \
        <(grep '^\[PASS\]' logs/simulacao_180nm.log)
diff -u <(grep '^\[PASS\]' simulacao_rtl.log) \
        <(grep '^\[PASS\]' logs/simulacao_45nm.log)
```

Nenhuma saída do `diff` indica que as linhas comparadas são iguais.

O testbench também solicita a geração do arquivo de formas de onda `ula8.vcd`. Como o nome é fixo, preserve uma cópia com outro nome após cada execução se desejar manter as formas de onda das três simulações. Por exemplo, após a simulação RTL: `cp ula8.vcd logs/ula8_rtl.vcd`.

### 8.1. Resultados obtidos

| Simulação | Executados | Aprovados | Reprovados | Tempo simulado |
| --- | ---: | ---: | ---: | ---: |
| RTL | 96 | 96 | 0 | 480 ns |
| GLS — 180 nm | 96 | 96 | 0 | 480 ns |
| GLS — 45 nm | 96 | 96 | 0 | 480 ns |
| **Total** | **288** | **288** | **0** | — |

As três execuções de referência, realizadas em 04/12/2026, apresentaram as mesmas 96 linhas de aprovação, inclusive o teste de divisão por zero. São 96 estímulos distintos aplicados a cada uma das três implementações, não 288 estímulos distintos.

## 9. Comparação dos resultados de síntese

Os valores abaixo foram obtidos dos relatórios finais após `syn_opt`, gerados em 04/12/2026. A área é a soma das áreas das células da biblioteca; a potência foi estimada pelo Genus/Joules no modo vectorless.

| Métrica | GF180MCU — 180 nm | basicCells — 45 nm |
| --- | ---: | ---: |
| Quantidade de células | 373 | 325 |
| Área de células (µm², unidade usual das bibliotecas) | 8.177,120 | 675,108 |
| Potência interna (µW) | 193,646 | 8,036 |
| Potência de chaveamento (µW) | 192,000 | 3,045 |
| Potência de fuga (nW) | 6,098 | 12,744 |
| Potência total (µW) | 385,651 | 11,094 |
| Tensão nominal (V) | 1,8 | 0,9 |
| Temperatura (°C) | 25 | 125 |
| Aprovação funcional pós-síntese | 96/96 | 96/96 |

Em relação à implementação de 180 nm, a implementação basicCells apresentou redução de 12,87% na quantidade de células, 91,74% na área de células e 97,12% na potência total estimada. Por outro lado, sua potência de fuga foi aproximadamente 109% maior.

### 9.1. Limitações da comparação

- As bibliotecas utilizam condições distintas de processo, tensão e temperatura (PVT). As diferenças observadas não podem ser atribuídas exclusivamente ao nó tecnológico.
- A análise vectorless estima a atividade dos sinais; não utiliza diretamente o VCD produzido pelo testbench. Os resultados de potência não representam consumo medido em hardware.
- A área reportada corresponde às células, antes do posicionamento e roteamento físico. O valor zero de `Net Area` nos relatórios não significa que as interconexões físicas não ocupem espaço.
- Não foram definidas restrições temporais explícitas, nem efetuada simulação com SDF. Não há, portanto, uma comparação conclusiva de desempenho ou frequência máxima.
- Os testes dirigidos verificam as 16 operações nos casos selecionados, mas não representam verificação exaustiva das entradas ou prova formal de equivalência.

## 10. Conclusão

A ULA de 8 bits foi implementada, sintetizada para duas bibliotecas tecnológicas e validada funcionalmente com o mesmo testbench. As três simulações obtiveram 96 aprovações e nenhuma falha, demonstrando a consistência dos resultados para os estímulos aplicados.

Os scripts TCL permitem repetir o fluxo de síntese e gerar as netlists e os relatórios de área e potência. A comparação evidenciou menor área e potência total estimada na implementação basicCells, respeitadas as limitações das condições de análise utilizadas.