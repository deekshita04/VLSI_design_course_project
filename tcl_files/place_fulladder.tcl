# ============================================================
# 1-bit full-adder hierarchical placement for MAGIC
#
# Cell library expected in MAGIC search path:
#   nand2.mag
#   xor2.mag
#
# Logic:
#   G_c  = NAND(A, B)
#   P    = XOR(A, B)
#   k    = NAND(P, cin)
#   S    = XOR(cin, P)
#   Cout = NAND(G_c, k)
#
# Placement philosophy:
#
#        N_GC          N_K          N_COUT
#       NAND2         NAND2         NAND2
#
#        X_P                         X_S
#       XOR2                         XOR2
#
# This leaves a routing channel between the two rows.
# ============================================================

# Create/load the parent cell
load fulladder1 -silent

# ------------------------------------------------------------
# Bottom row
# ------------------------------------------------------------

# P = A XOR B
# Current xor2 bounding box is about 339 x 261 lambda.
getcell xor2 child ll parent 0 0

# S = cin XOR P
# 51 lambda horizontal channel from X_P.
getcell xor2 child ll parent 390 0

# ------------------------------------------------------------
# Top row
# ------------------------------------------------------------

# G_c = NAND(A,B)
# Placed above/right of X_P so A/B routing stays local.
getcell nand2 child ll parent 220 340

# k = NAND(P,cin)
# Placed above the inter-XOR routing channel.
getcell nand2 child ll parent 390 340

# Cout = NAND(G_c,k)
# Placed directly to the right of the two carry NANDs.
getcell nand2 child ll parent 540 340

# ------------------------------------------------------------
# Optional instance renaming.
# These default instance names are valid for a NEW empty parent.
# If fulladder1 already contained instances, skip these lines
# and rename interactively instead.
# ------------------------------------------------------------

select clear
select cell xor2_0
identify X_P

select clear
select cell xor2_1
identify X_S

select clear
select cell nand2_0
identify N_GC

select clear
select cell nand2_1
identify N_K

select clear
select cell nand2_2
identify N_COUT

select clear

# Save placement before manual routing
save fulladder1

# ------------------------------------------------------------
# Recommended net assignment during routing
#
# X_P:
#     a=A, b=B, y=P
#
# N_GC:
#     a=A, b=B, y=G_c
#
# N_K:
#     a=P, b=cin, y=k
#
# X_S:
#     a=cin, b=P, y=S
#
# N_COUT:
#     a=G_c, b=k, y=Cout
#
# Suggested routing:
#   A,B   : vertical/shared trunks between X_P and N_GC
#   P     : horizontal M2 from X_P.y toward X_S.b;
#           branch upward to N_K.a
#   cin   : vertical M3 trunk between the two XORs;
#           branch to X_S.a and N_K.b
#   G_c   : top-row M2 from N_GC.y to N_COUT.a
#   k     : top-row M2 from N_K.y to N_COUT.b
#   S     : take directly right from X_S.y
#   Cout  : take directly right from N_COUT.y
#
# Power:
#   tie both XOR VDD rails together;
#   tie all NAND VDD rails together;
#   connect the two VDD rows with one vertical trunk.
#   Do the same for GND.
# ------------------------------------------------------------
