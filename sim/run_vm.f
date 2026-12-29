// xrun arguments for runs launched by vManager from run_vm.vsif
    +access+rwc
    -timescale 1ns/1ps
    -coverage A                                  // record "all" coverage
    -covoverwrite
    -covfile ./cov_conf.ccf
    -covworkdir ${BRUN_RUN_DIR}/cov_work         // each run writes its coverage into its own run directory
    -svseed random                               // a new seed on every run; the log prints it
    -uvmhome $UVMHOME
    +UVM_VERBOSITY=UVM_LOW
    -f file_list.f
