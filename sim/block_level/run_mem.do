vlib work
vmap work work

vlog -sv -work work -f files.f +cover=sbcet

vsim -coverage -voptargs="+acc" -onfinish stop work.top +UVM_TESTNAME=mem_test

if {![batch_mode]} {
    add wave -position insertpoint sim:/top/clk
    add wave -position insertpoint sim:/top/mem_if/*
}

run -all
coverage save mem_top.ucdb
vcover report -output mem_coverage_report.txt -details mem_top.ucdb
