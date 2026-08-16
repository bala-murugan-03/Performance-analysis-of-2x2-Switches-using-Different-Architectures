#!/bin/bash

set -e

echo "Cleaning old files..."
rm -f *.o *.cf *.ghw

echo "Analyzing VHDL files..."

ghdl -a queuebase.vhdl
ghdl -a input_thread.vhdl
ghdl -a output_fsm.vhdl
ghdl -a output_thread.vhdl
ghdl -a switch_2x2.vhdl
ghdl -a tb_switch_2x2.vhdl

echo "Elaborating testbench..."

ghdl -e tb_switch_2x2

echo "Running simulation..."

ghdl -r tb_switch_2x2 --wave=wave.ghw --stop-time=5us

echo "Simulation done"

echo "Opening GTKWave..."

gtkwave wave.ghw
