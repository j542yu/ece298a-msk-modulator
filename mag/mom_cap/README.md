## extresist
### extresist off
If I extract the parasitics using this script:
```
extract all
ext2sim labels on
ext2sim
extresist tolerance 10
extresist
ext2spice lvs
ext2spice cthresh 0
ext2spice extresist off
```

The result is
```
C0 top bot 1.56753p
C1 bot VSUBS 55.226f
C2 top VSUBS 67.0641f
```

### extresist on
For some reason, if I instead extract the parasitics using this script:
```
extract all
ext2sim labels on
ext2sim
extresist tolerance 10
extresist
ext2spice lvs
ext2spice cthresh 0
ext2spice extresist on
```
where the only change is enabling extresist, there is now a lot more capacitance to VSUBS:
```
R0 bot.n750 bot 14.3108
R1 bot.n608 bot 13.9505
R2 bot.n1056 bot 13.5905
R3 bot.n1207 bot 13.2305
R4 bot.n556 bot 12.8705
R5 bot.n1470 bot 12.5105
R6 bot.n504 bot 12.1505
R7 bot.n1733 bot 11.7905
R8 bot.n1734 bot 11.4305
R9 bot.n495 bot 11.0705
R10 bot.n2191 bot 10.7105
# ... more resistances omitted
R22104 top.n2917 top.n2916 0.000783019
R22105 top.n3048 top.n3047 0.000783019
R22106 top.n3047 top.n2782 0.000783019
C0 top bot 1.56753p
C1 bot VSUBS -0.79824p
C2 top VSUBS -1.50848p
C3 top.n0 VSUBS 0.08854f
C4 top.n1 VSUBS 0.23611f
C5 top.n2 VSUBS 0.23611f
C6 top.n3 VSUBS 0.3453f
C7 top.n4 VSUBS 0.29513f
C8 top.n5 VSUBS 0.29513f
C9 top.n6 VSUBS 0.29513f
C10 top.n7 VSUBS 0.29513f
# ... more capacitances omitted
C12519 bot.n6218 VSUBS 0.24209f
C12520 bot.n6219 VSUBS 0.24209f
C12521 bot.n6220 VSUBS 0.24209f
C12522 bot.n6221 VSUBS 0.24209f
C12523 bot.n6222 VSUBS 0.22696f
```

If the capacitance of each of these little "sub-nodes" (bot and top are split into many nodes as seen above) is added together and printed to the console using this command:
```
awk 'toupper(substr($1,1,1))=="C" {
  v=$4; m=1
  if (v ~ /a$/) m=1e-18; else if (v ~ /f$/) m=1e-15
  else if (v ~ /p$/) m=1e-12; else if (v ~ /n$/) m=1e-9
  sub(/[afpn]$/,"",v)
  split($2,a,"."); split($3,b,".")
  k = (a[1] < b[1]) ? a[1]" -- "b[1] : b[1]" -- "a[1]
  c[k] += v*m }
END { for (k in c) printf "%-40s %8.3f pF\n", k, c[k]*1e12 }' ../spice/momcap_1p5_parax.spice | sort -k4 -g -r | head -25
```
then the result is:
```
VSUBS -- top                                1.635 pF
VSUBS -- bot                                1.623 pF
bot -- top                                  1.568 pF
```

So it seems like the capacitance is double counted after `extresist` is enabled :/ This doesn't make physical sense since considering the parasitic resistance shouldn't magically increase the capacitance by this significant of an amount, and that amount just so happens to be identical to the expected capacitance.

A hand-wavy way to correct this is to compare the capacitance to ground for each net between the `extresist on` vs `extresist off` netlist. This script is in `../scripts/fix_extresist_caps.py`. Should probably actually figure out why this is more thoroughly but the TinyTapeout deadline is chasing me! Either way, even with the extra capacitance with `extresist on`, the only real significant change is the phase margin decreases by about 20 deg but still sufficient (>60 deg in typical corner).

```
j542yu@ecetesla0:~/Documents/ece298a-msk-modulator/mag$ python3 scripts/fix_extresist_caps.py spice/buffer_parax.spice spice/buffer_parax_c_only.spice -o spice/buffer_fixed_parax.spice
net                               RC (pF)  C-only (pF)    scale
VOUT                                2.028        0.088    0.044
LOOP_1                              1.627        0.060    0.037
VDD                                 0.726        0.303    0.417
Vb                                  0.659        0.024    0.037
tail                                0.265        0.100    0.378
n1                                  0.182        0.075    0.411

note: 2 net(s) only in the RC netlist were left unchanged (e.g. a_6672_13712, a_14812_13620)

wrote spice/buffer_fixed_parax.spice
j542yu@ecetesla0:~/Documents/ece298a-msk-modulator/mag$ for n in VOUT LOOP_1 VPLUS VMINUS Rz_Cc; do
  printf "%-8s %s\n" $n $(grep -oE "\b$n\.[nt][0-9]+" ./spice/buffer_parax.spice | sort -u | wc -l)
done
VOUT     6423
LOOP_1   6226
VPLUS    12663
VMINUS   0
Rz_Cc    0
j542yu@ecetesla0:~/Documents/ece298a-msk-modulator/mag$ awk 'toupper(substr($1,1,1))=="C" {
  v=$4; m=1
  if (v ~ /a$/) m=1e-18; else if (v ~ /f$/) m=1e-15
  else if (v ~ /p$/) m=1e-12; else if (v ~ /n$/) m=1e-9
  sub(/[afpn]$/,"",v)
  split($2,a,"."); split($3,b,".")
  k = (a[1] < b[1]) ? a[1]" -- "b[1] : b[1]" -- "a[1]
  c[k] += v*m }
END { for (k in c) printf "%-40s %8.3f pF\n", k, c[k]*1e12 }' ./spice/buffer_parax.spice | sort -k4 -g -r | head -25
VPLUS -- VSS                                3.361 pF
VOUT -- VSS                                 2.028 pF
LOOP_1 -- VSS                               1.627 pF
Rz_Cc -- VOUT                               1.569 pF
LOOP_1 -- VMINUS                            1.568 pF
VDD -- VSS                                  0.726 pF
VSS -- Vb                                   0.659 pF
VDD -- Vb                                   0.340 pF
VSS -- tail                                 0.265 pF
VOUT -- Vb                                  0.245 pF
VSS -- n1                                   0.182 pF
VMINUS -- VSS                               0.083 pF
VDD -- VOUT                                 0.069 pF
Rz_Cc -- VSS                                0.064 pF
VOUT -- n1                                  0.057 pF
VPLUS -- tail                               0.049 pF
Vb -- tail                                  0.049 pF
VMINUS -- tail                              0.048 pF
VMINUS -- n2                                0.043 pF
VPLUS -- n1                                 0.042 pF
VSS -- n2                                   0.023 pF
VDD -- tail                                 0.014 pF
n1 -- n2                                    0.009 pF
VSS -- a_14812_13620                        0.005 pF
VSS -- a_6672_13712                         0.004 pF
j542yu@ecetesla0:~/Documents/ece298a-msk-modulator/mag$ for n in VOUT LOOP_1 VPLUS VMINUS Rz_Cc; do   printf "%-8s %s\n" $n $(grep -oE "\b$n\.[nt][0-9]+" ./spice/buffer_parax_c_only.spice | sort -u | wc -l); done
VOUT     0
LOOP_1   0
VPLUS    0
VMINUS   0
Rz_Cc    0
j542yu@ecetesla0:~/Documents/ece298a-msk-modulator/mag$ awk 'toupper(substr($1,1,1))=="C" {
  v=$4; m=1                                                                                      
  if (v ~ /a$/) m=1e-18; else if (v ~ /f$/) m=1e-15
  else if (v ~ /p$/) m=1e-12; else if (v ~ /n$/) m=1e-9
  sub(/[afpn]$/,"",v)
  split($2,a,"."); split($3,b,".")
  k = (a[1] < b[1]) ? a[1]" -- "b[1] : b[1]" -- "a[1]
  c[k] += v*m }
END { for (k in c) printf "%-40s %8.3f pF\n", k, c[k]*1e12 }' ./spice/buffer_parax_c_only.spice | sort -k4 -g -r | head -25
VPLUS -- VSS                                3.267 pF
Rz_Cc -- VOUT                               1.569 pF
LOOP_1 -- VMINUS                            1.568 pF
VDD -- Vb                                   0.340 pF
VDD -- VSS                                  0.303 pF
VOUT -- Vb                                  0.245 pF
VSS -- tail                                 0.100 pF
VOUT -- VSS                                 0.088 pF
VMINUS -- VSS                               0.083 pF
VSS -- n1                                   0.075 pF
VDD -- VOUT                                 0.069 pF
Rz_Cc -- VSS                                0.064 pF
LOOP_1 -- VSS                               0.060 pF
VOUT -- n1                                  0.057 pF
VPLUS -- tail                               0.049 pF
Vb -- tail                                  0.049 pF
VMINUS -- tail                              0.048 pF
VMINUS -- n2                                0.043 pF
VPLUS -- n1                                 0.042 pF
VSS -- Vb                                   0.024 pF
VSS -- n2                                   0.023 pF
VDD -- tail                                 0.014 pF
n1 -- n2                                    0.009 pF
VMINUS -- VPLUS                             0.003 pF
a_14812_13620# -- n2                        0.003 pF
j542yu@ecetesla0:~/Documents/ece298a-msk-modulator/mag$ awk 'toupper(substr($1,1,1))=="C" {
  v=$4; m=1
  if (v ~ /a$/) m=1e-18; else if (v ~ /f$/) m=1e-15
  else if (v ~ /p$/) m=1e-12; else if (v ~ /n$/) m=1e-9
  sub(/[afpn]$/,"",v)
  split($2,a,"."); split($3,b,".")
  k = (a[1] < b[1]) ? a[1]" -- "b[1] : b[1]" -- "a[1]
  c[k] += v*m }
END { for (k in c) printf "%-40s %8.3f pF\n", k, c[k]*1e12 }' ./spice/buffer_fixed_parax.spice | sort -k4 -g -r | head -25
VPLUS -- VSS                                3.267 pF
Rz_Cc -- VOUT                               1.569 pF
LOOP_1 -- VMINUS                            1.568 pF
VDD -- Vb                                   0.340 pF
VDD -- VSS                                  0.303 pF
VOUT -- Vb                                  0.245 pF
VSS -- tail                                 0.100 pF
VOUT -- VSS                                 0.088 pF
VMINUS -- VSS                               0.083 pF
VSS -- n1                                   0.075 pF
VDD -- VOUT                                 0.069 pF
Rz_Cc -- VSS                                0.064 pF
LOOP_1 -- VSS                               0.060 pF
VOUT -- n1                                  0.057 pF
VPLUS -- tail                               0.049 pF
Vb -- tail                                  0.049 pF
VMINUS -- tail                              0.048 pF
VMINUS -- n2                                0.043 pF
VPLUS -- n1                                 0.042 pF
VSS -- Vb                                   0.024 pF
VSS -- n2                                   0.023 pF
VDD -- tail                                 0.014 pF
n1 -- n2                                    0.009 pF
VSS -- a_14812_13620                        0.005 pF
VSS -- a_6672_13712                         0.004 pF
```
