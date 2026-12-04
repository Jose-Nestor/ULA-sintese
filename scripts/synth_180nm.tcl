# ==========================================
# Sintese logica da ULA de 8 bits
# Tecnologia: GF180MCU - 180nm
# ==========================================

# Configuracoes
set TOP ula8
set TECH 180nm
set RTL rtl/ula8.sv
set LIB lib/gf180mcu_fd_sc_mcu7t5v0__tt_025C_1v80.lib

# Diretorios de saida
set REPORT_DIR reports/$TECH
set NETLIST_DIR netlist

file mkdir $REPORT_DIR
file mkdir $NETLIST_DIR

# Carregamento da biblioteca
read_lib $LIB

# Leitura do RTL
read_hdl -sv $RTL

# Elaboracao
elaborate $TOP

# Verificacao estrutural
check_design -unresolved

# Sintese logica
syn_gen
syn_map
syn_opt

# Verificacao pos-sintese
check_design -unresolved

# Relatorios
report gates  > $REPORT_DIR/gates.txt
report area   > $REPORT_DIR/area.txt
report power  > $REPORT_DIR/power.txt
report timing -unconstrained > $REPORT_DIR/timing.txt

# Exportacao da netlist
write_hdl > $NETLIST_DIR/${TOP}_${TECH}.v

puts "======================================"
puts "SINTESE CONCLUIDA - $TECH"
puts "======================================"
