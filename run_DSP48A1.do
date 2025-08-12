vlib work
vlog DSP.v test.v
vsim -voptargs=+acc work.DSP48A1_tb
add wave *
run -all
#quit -sim