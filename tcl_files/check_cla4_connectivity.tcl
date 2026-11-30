# ================================================================
# CLA4 CONNECTIVITY CHECKER FOR MAGIC
# ================================================================
# This script does NOT change the layout.
# It runs extraction, parses cla4_core.ext, builds the connectivity
# graph from "merge" and "equiv" statements, and checks expected
# logical connections.
#
# Run from Magic with cla4_core loaded:
#     source check_cla4_connectivity.tcl
#
# Output:
#     console
#     cla4_connectivity_report.txt
# ================================================================

set TOP "cla4_core"
set REPORT "cla4_connectivity_report.txt"

extract all

if {![file exists "${TOP}.ext"]} {
    puts "ERROR: ${TOP}.ext was not created."
    puts "Make sure the edit/top cell is named ${TOP}."
    return
}

array set ::ufparent {}
array set ::allnames {}

proc uf_init {x} {
    if {![info exists ::ufparent($x)]} {
        set ::ufparent($x) $x
    }
    set ::allnames($x) 1
}

proc uf_find {x} {
    uf_init $x
    if {$::ufparent($x) ne $x} {
        set ::ufparent($x) [uf_find $::ufparent($x)]
    }
    return $::ufparent($x)
}

proc uf_union {a b} {
    set ra [uf_find $a]
    set rb [uf_find $b]
    if {$ra ne $rb} {
        set ::ufparent($rb) $ra
    }
}

set fh [open "${TOP}.ext" r]
set extdata [read $fh]
close $fh

foreach line [split $extdata "\n"] {
    if {[regexp {^node\s+"([^"]+)"} $line -> a]} {
        uf_init $a
    }
    if {[regexp {^(merge|equiv)\s+"([^"]+)"\s+"([^"]+)"} $line -> cmd a b]} {
        uf_union $a $b
    }
}

proc resolve {candidates} {
    foreach c $candidates {
        if {[info exists ::allnames($c)]} {
            return $c
        }
    }
    foreach c $candidates {
        foreach n [array names ::allnames] {
            if {[string equal -nocase $c $n]} {
                return $n
            }
        }
    }
    return [lindex $candidates 0]
}

proc same_nodes {alist blist} {
    set a [resolve $alist]
    set b [resolve $blist]
    return [expr {[uf_find $a] eq [uf_find $b]}]
}

set ::rf [open $REPORT w]
set ::pass 0
set ::fail 0

proc out {s} {
    puts $s
    puts $::rf $s
}

proc check_pair {desc left right} {
    if {[same_nodes $left $right]} {
        incr ::pass
        out [format "PASS  %-34s  %s <-> %s" $desc [resolve $left] [resolve $right]]
        return 1
    } else {
        incr ::fail
        out [format "FAIL  %-34s  %s !<-> %s" $desc [resolve $left] [resolve $right]]
        return 0
    }
}

proc check_inputs {desc pins expected_lists} {
    set ok 1

    for {set i 0} {$i < [llength $expected_lists]} {incr i} {
        for {set j [expr {$i + 1}]} {$j < [llength $expected_lists]} {incr j} {
            if {[same_nodes [lindex $expected_lists $i] [lindex $expected_lists $j]]} {
                out "      SHORT: [resolve [lindex $expected_lists $i]] and [resolve [lindex $expected_lists $j]] are the same extracted node"
                set ok 0
            }
        }
    }

    foreach expected $expected_lists {
        set found 0
        foreach p $pins {
            if {[same_nodes [list $p] $expected]} {
                out "      [resolve $expected] -> $p"
                set found 1
                break
            }
        }
        if {!$found} {
            out "      MISSING: [resolve $expected] reaches none of: $pins"
            set ok 0
        }
    }

    if {$ok} {
        incr ::pass
        out "PASS  $desc"
    } else {
        incr ::fail
        out "FAIL  $desc"
    }
    return $ok
}

out "============================================================"
out "4-BIT CLA EXTRACTED CONNECTIVITY REPORT"
out "Source: ${TOP}.ext"
out "============================================================"
out ""

out "---- PROPAGATE XORs ----"
check_inputs "P0 XOR inputs" {xor2_0/a xor2_0/b} {{A0} {B0}}
check_pair   "P0 XOR output" {xor2_0/y} {P0}
check_inputs "P1 XOR inputs" {xor2_2/a xor2_2/b} {{A1} {B1}}
check_pair   "P1 XOR output" {xor2_2/y} {P1}
check_inputs "P2 XOR inputs" {xor2_4/a xor2_4/b} {{A2} {B2}}
check_pair   "P2 XOR output" {xor2_4/y} {P2}
check_inputs "P3 XOR inputs" {xor2_6/a xor2_6/b} {{A3} {B3}}
check_pair   "P3 XOR output" {xor2_6/y} {P3}

out ""
out "---- GENERATE NANDs ----"
check_inputs "Gc0 NAND inputs" {nand2_0/a nand2_0/b} {{A0} {B0}}
check_pair   "Gc0 output" {nand2_0/y} {G_c0 Gc0}
check_inputs "Gc1 NAND inputs" {nand2_3/a nand2_3/b} {{A1} {B1}}
check_pair   "Gc1 output" {nand2_3/y} {G_c1 Gc1}
check_inputs "Gc2 NAND inputs" {nand2_5/a nand2_5/b} {{A2} {B2}}
check_pair   "Gc2 output" {nand2_5/y} {G_c2 Gc2}
check_inputs "Gc3 NAND inputs" {nand2_7/a nand2_7/b} {{A3} {B3}}
check_pair   "Gc3 output" {nand2_7/y} {G_c3 Gc3}

out ""
out "---- GENERATE INVERTERS ----"
check_pair "G0 inverter input"  {inverter_0/a} {G_c0 Gc0}
check_pair "G0 inverter output" {inverter_0/y} {G0}
check_pair "G1 inverter input"  {inverter_1/a} {G_c1 Gc1}
check_pair "G1 inverter output" {inverter_1/y} {G1}
check_pair "G2 inverter input"  {inverter_2/a} {G_c2 Gc2}
check_pair "G2 inverter output" {inverter_2/y} {G2}

out ""
out "---- CARRY C1 ----"
check_inputs "k0 NAND inputs" {nand2_1/a nand2_1/b} {{P0} {cin Cin CIN}}
check_pair   "k0 output" {nand2_1/y} {k0 K0}
check_inputs "C1 NAND inputs" {nand2_2/a nand2_2/b} {{G_c0 Gc0} {k0 K0}}
check_pair   "C1 output" {nand2_2/y} {C1 c1}

out ""
out "---- CARRY C2 ----"
check_inputs "k11 NAND inputs" {nand2_4/a nand2_4/b} {{P1} {G0}}
check_pair   "k11 output" {nand2_4/y} {k11 K11}
check_inputs "k12 NAND3 inputs" {nand3_0/a nand3_0/b nand3_0/c} {{P1} {P0} {cin Cin CIN}}
check_pair   "k12 output" {nand3_0/y} {k12 K12}
check_inputs "C2 NAND3 inputs" {nand3_1/a nand3_1/b nand3_1/c} {{G_c1 Gc1} {k11 K11} {k12 K12}}
check_pair   "C2 output" {nand3_1/y} {C2 c2}

if {[info exists ::allnames(C2_SRC)]} {
    if {[same_nodes {C2_SRC} {C2 c2}]} {
        out "PASS  C2_SRC has merged into C2"
    } else {
        incr ::fail
        out "FAIL  C2_SRC is still physically separate from C2"
    }
}

out ""
out "---- CARRY C3 ----"
check_inputs "k21 NAND inputs" {nand2_6/a nand2_6/b} {{P2} {G1}}
check_pair   "k21 output" {nand2_6/y} {k21 K21}
check_inputs "k22 NAND3 inputs" {nand3_2/a nand3_2/b nand3_2/c} {{P2} {P1} {G0}}
check_pair   "k22 output" {nand3_2/y} {k22 K22}

if {[info exists ::allnames(k22_SRC)]} {
    if {[same_nodes {k22_SRC} {k22 K22}]} {
        out "PASS  k22_SRC has merged into k22"
    } else {
        incr ::fail
        out "FAIL  k22_SRC is still physically separate from k22"
    }
}

check_inputs "k23 NAND4 inputs" {nand4_0/a nand4_0/b nand4_0/c nand4_0/d} {{P2} {P1} {P0} {cin Cin CIN}}
check_pair   "k23 output" {nand4_0/y} {k23 K23}
check_inputs "C3 NAND4 inputs" {nand4_1/a nand4_1/b nand4_1/c nand4_1/d} {{G_c2 Gc2} {k21 K21} {k22 K22} {k23 K23}}
check_pair   "C3 output" {nand4_1/y} {C3 c3}

out ""
out "---- CARRY C4 ----"
check_inputs "k31 NAND inputs" {nand2_8/a nand2_8/b} {{P3} {G2}}
check_pair   "k31 output" {nand2_8/y} {k31 K31}
check_inputs "k32 NAND3 inputs" {nand3_3/a nand3_3/b nand3_3/c} {{P3} {P2} {G1}}
check_pair   "k32 output" {nand3_3/y} {k32 K32}
check_inputs "k33 NAND4 inputs" {nand4_2/a nand4_2/b nand4_2/c nand4_2/d} {{P3} {P2} {P1} {G0}}
check_pair   "k33 output" {nand4_2/y} {k33 K33}
check_inputs "k34 NAND5 inputs" {nand5_0/a nand5_0/b nand5_0/c nand5_0/d nand5_0/e} {{P3} {P2} {P1} {P0} {cin Cin CIN}}
check_pair   "k34 output" {nand5_0/y} {k34 K34}
check_inputs "C4 NAND5 inputs" {nand5_1/a nand5_1/b nand5_1/c nand5_1/d nand5_1/e} {{G_c3 Gc3} {k31 K31} {k32 K32} {k33 K33} {k34 K34}}
check_pair   "C4 output" {nand5_1/y} {C4 c4 Cout cout}

out ""
out "---- SUM XORs ----"
check_inputs "S0 XOR inputs" {xor2_1/a xor2_1/b} {{P0} {cin Cin CIN}}
check_pair   "S0 output" {xor2_1/y} {S0 s0}
check_inputs "S1 XOR inputs" {xor2_3/a xor2_3/b} {{P1} {C1 c1}}
check_pair   "S1 output" {xor2_3/y} {S1 s1}
check_inputs "S2 XOR inputs" {xor2_5/a xor2_5/b} {{P2} {C2 c2}}
check_pair   "S2 output" {xor2_5/y} {S2 s2}
check_inputs "S3 XOR inputs" {xor2_7/a xor2_7/b} {{P3} {C3 c3}}
check_pair   "S3 output" {xor2_7/y} {S3 s3}

out ""
out "---- POWER (informational until rails are finished) ----"
foreach inst {xor2_0 xor2_1 xor2_2 xor2_3 xor2_4 xor2_5 xor2_6 xor2_7} {
    check_pair "$inst VDD" [list "$inst/vdd"] {vdd Vdd VDD}
    check_pair "$inst GND" [list "$inst/gnd"] {gnd Gnd GND}
}

out ""
out "============================================================"
out "SUMMARY"
out "PASS checks = $::pass"
out "FAIL checks = $::fail"
out "============================================================"
out "NOTE: Power failures are expected until parent power rails are connected."

close $::rf
puts ""
puts "Connectivity report written to: $REPORT"
