vlib work
vmap work work

vlog -sv -work work -f files.f +define+SIM +cover=sbceft

vsim -voptargs="+acc" -onfinish stop work.top -classdebug -uvmcontrol=all -coverage +UVM_TESTNAME=axi4_delay_test

if {![batch_mode]} {
    add wave /top/clk
    add wave /top/vif/*
    add wave /top/mem_if/*
}

run -all
coverage save axi4_delay_top.ucdb
vcover report -output axi4_delay_coverage_report.txt -details axi4_delay_top.ucdb
