# Merge the coverage of every vManager regression run in sim/regression into cov_work/scope/all.
#   imc -exec merge.tcl
merge regression/*/chain_0/all_tests/run_*/cov_work/scope/* -out all -overwrite
exit
