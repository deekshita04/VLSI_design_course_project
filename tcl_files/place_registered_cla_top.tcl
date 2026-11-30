# ================================================================
# Registered 4-bit CLA top-level placement
# Places:
#   - 8 input DFFs: A[3:0], B[3:0]
#   - 1 cla4_core
#   - 4 output DFFs: S[3:0]
#   - 1 output DFF: Cout
#
# Based on the uploaded cells:
#   cla4_core bbox ~= 2834 x 1876 lambda
#   dff bbox       ~=  670 x  339 lambda
#
# IMPORTANT:
# Put these cell files in the MAGIC working directory as:
#     cla4_core.mag
#     dff.mag
#
# Run this script ONCE in a fresh top-level cell.
# It only places hierarchy; it does not route signals or power.
# ================================================================

# ---------- New top-level cell ----------
load cla4_registered_top

# ---------- Main CLA ----------
# Align CLA bounding-box lower-left to parent (0,0)
getcell cla4_core child ll parent 0 0
identify CLA4

# ================================================================
# INPUT DFFs
#
# CLA external input-pin y positions after the CLA bbox is placed
# at parent lower-left (0,0) are approximately:
#
#   A0 = 302     B0 = 488
#   A1 = 725     B1 = 930
#   A2 = 1194    B2 = 1382
#   A3 = 1658    B3 = 1869
#
# DFF q pin is approximately 247 lambda above the DFF bbox LL.
# Therefore y_DFF = y_target - 247 aligns q horizontally to input.
#
# Two input columns are used so DFFs do not overlap.
# ================================================================

set XA -1600
set XB  -850

# A input registers
getcell dff child ll parent $XA 55
identify DFF_A0

getcell dff child ll parent $XA 478
identify DFF_A1

getcell dff child ll parent $XA 947
identify DFF_A2

getcell dff child ll parent $XA 1411
identify DFF_A3

# B input registers
getcell dff child ll parent $XB 241
identify DFF_B0

getcell dff child ll parent $XB 683
identify DFF_B1

getcell dff child ll parent $XB 1135
identify DFF_B2

getcell dff child ll parent $XB 1622
identify DFF_B3

# ================================================================
# OUTPUT DFFs
#
# CLA output y positions after placement:
#   S0   ~= 414
#   S1   ~= 877
#   S2   ~= 1322
#   S3   ~= 1827
#   Cout ~= 1781
#
# DFF d_in pin is approximately 101 lambda above DFF bbox LL.
# Hence y_DFF = y_target - 101 for S0..S3.
#
# Cout DFF is placed above the sum-register column to avoid overlap
# with the S3 register.
# ================================================================

set XOUT 3300

getcell dff child ll parent $XOUT 313
identify DFF_S0

getcell dff child ll parent $XOUT 776
identify DFF_S1

getcell dff child ll parent $XOUT 1221
identify DFF_S2

getcell dff child ll parent $XOUT 1726
identify DFF_S3

getcell dff child ll parent $XOUT 2150
identify DFF_COUT

# ---------- Display ----------
expand
view

puts "=================================================="
puts "Placement complete: cla4_registered_top"
puts ""
puts "Instance plan:"
puts "  DFF_A0..DFF_A3  -> CLA A0..A3"
puts "  DFF_B0..DFF_B3  -> CLA B0..B3"
puts "  CLA S0..S3       -> DFF_S0..DFF_S3"
puts "  CLA Cout         -> DFF_COUT"
puts ""
puts "cin remains a direct CLA input unless you choose to register it."
puts "All DFF clk pins should later share one common clock rail."
puts "VDD/GND rails should be routed globally after signal placement."
puts "=================================================="

# Deliberately no 'save' here:
# inspect the floorplan first, then save manually if satisfied.
