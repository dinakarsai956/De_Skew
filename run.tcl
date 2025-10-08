vlog -sv -cover bces de_skew_fsm.sv 
vsim -gui -coverage -assertdebug -voptargs=+acc -onfinish stop tb
run -all
coverage save -assert -directive -cvg -codeAll cov.ucdb
vcover report -html -output covhtmlreport -details -assert -directive -cvg -code bcefst -threshL 50 -threshH 90 cov.ucdb
firefox covhtmlreport/index.html &

