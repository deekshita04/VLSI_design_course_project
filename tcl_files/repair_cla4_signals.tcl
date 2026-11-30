# CLA4 signal repair script
# Run with cla4_core loaded as the edit cell.
# This script does NOT save automatically.

proc rfix {desc src dst} {
    puts ""
    puts "Repair: $desc"
    if {[catch {iroute route -slabel $src -dlabel $dst -timeout 5} msg]} {
        puts "FAILED: $msg"
    } else {
        puts "ROUTED: $desc"
    }
}

# Inverter inputs: input pin is x
rfix "Gc0 -> inverter_0/x" G_c0 inverter_0/x
rfix "Gc1 -> inverter_1/x" G_c1 inverter_1/x
rfix "Gc2 -> inverter_2/x" G_c2 inverter_2/x

# k11: G0 is already on nand2_4/a, so P1 goes to b
rfix "P1 -> nand2_4/b" P1 nand2_4/b

# C2 source to downstream C2 network
rfix "nand3_1/y -> C2" nand3_1/y C2

# k22 source to downstream k22 network
rfix "nand3_2/y -> k22" nand3_2/y k22

# k31: G2 already on a, so P3 goes to b
rfix "P3 -> nand2_8/b" P3 nand2_8/b

# k32: P3=a, P2=b, missing G1=c
rfix "G1 -> nand3_3/c" G1 nand3_3/c

# k34: P3=a, P2=b, P1=c, cin=e, missing P0=d
rfix "P0 -> nand5_0/d" P0 nand5_0/d

# S0: cin already on xor2_1/a, missing P0=b
rfix "P0 -> xor2_1/b" P0 xor2_1/b

# S3 output: route xor2_7/y to the existing right-side output stub
puts ""
puts "Repair: xor2_7/y -> S3 output stub"
if {[catch {
    iroute route -slabel xor2_7/y -drect 2480 1480 2604 1485 -dlayers metal1 -timeout 5
} msg]} {
    puts "FAILED: $msg"
} else {
    box values 2520 1480 2530 1485 -edit
    label S3 center metal1
    puts "ROUTED and labeled S3"
}

drc check
drc catchup
drc count

puts ""
puts "Repairs are in memory only."
puts "Run: source check_cla4_connectivity.tcl"
puts "If all signal checks pass and DRC=0, then save."
