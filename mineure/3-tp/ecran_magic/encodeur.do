quit -sim

vlib work

vcom bascule_d.vhd
vcom encodeur.vhd
vcom encodeur_tb.vhd

vsim -c work.encodeur_tb

# INPUTS
add wave -divider Inputs:
add wave -color yellow uut/i_clk
add wave -color yellow uut/i_en
add wave -color yellow uut/i_rst
add wave -color green uut/i_ch_a
add wave -color green uut/i_ch_b

# OUTPUTS
add wave -divider Outputs:
add wave -color blue uut/o_int
add wave -color purple tb_o_int_expected

run -all