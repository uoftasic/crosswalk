v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
T {~clock & ~b
~(clock + b)} 540 -330 0 0 0.4 0.4 {}
T {~(~clock & b)} 1250 -350 0 0 0.4 0.4 {}
T {GND Switch - on when b = 0} 320 -600 0 0 0.4 0.4 {}
T {VCC Switch - on when b = 1} 1020 -590 0 0 0.4 0.4 {}
T {Vin switch} 1640 -580 0 0 0.4 0.4 {}
T {NOR gate for GND} 250 -210 0 0 0.4 0.4 {}
N 1310 -410 1310 -390 {lab=bot}
N 1310 -490 1310 -470 {lab=vdd}
N 1620 -450 1770 -450 {lab=bot}
N 1690 -450 1690 -430 {lab=bot}
N 1620 -480 1670 -480 {lab=gnd}
N 1750 -480 1770 -480 {lab=vdd}
N 1310 -440 1330 -440 {lab=vdd}
N 1330 -480 1330 -440 {lab=vdd}
N 1310 -480 1330 -480 {lab=vdd}
N 600 -440 620 -440 {lab=gnd}
N 620 -440 620 -410 {lab=gnd}
N 600 -410 620 -410 {lab=gnd}
N 350 -450 350 -430 {lab=#net1}
N 350 -370 350 -340 {lab=gndb}
N 300 -340 350 -340 {lab=gndb}
N 350 -480 360 -480 {lab=vdd}
N 360 -510 360 -480 {lab=vdd}
N 350 -510 360 -510 {lab=vdd}
N 350 -340 410 -340 {lab=gndb}
N 260 -480 260 -310 {lab=clock}
N 300 -280 410 -280 {lab=gnd}
N 350 -360 380 -360 {lab=gndb}
N 1010 -340 1010 -310 {lab=#net2}
N 300 -310 310 -310 {lab=gnd}
N 310 -310 310 -280 {lab=gnd}
N 400 -310 410 -310 {lab=gnd}
N 400 -310 400 -280 {lab=gnd}
N 350 -400 410 -400 {lab=vdd}
N 1010 -250 1010 -240 {lab=gnd}
N 1010 -280 1030 -280 {lab=gnd}
N 1030 -280 1030 -240 {lab=gnd}
N 1010 -240 1030 -240 {lab=gnd}
N 1010 -370 1070 -370 {lab=gnd}
N 930 -440 1090 -440 {lab=vddb}
N 1010 -440 1010 -400 {lab=vddb}
N 1010 -420 1040 -420 {lab=vddb}
N 930 -500 1090 -500 {lab=vdd}
N 1010 -520 1010 -500 {lab=vdd}
N 930 -470 1010 -470 {lab=vdd}
N 1010 -500 1010 -470 {lab=vdd}
N 1010 -470 1090 -470 {lab=vdd}
N 880 -470 880 -370 {lab=b}
N 880 -370 970 -370 {lab=b}
N 220 -480 310 -480 {lab=clock}
N 1560 -480 1580 -480 {lab=clock}
N 1810 -480 1830 -480 {lab=~clock}
N 1320 -400 1320 -380 {lab=#net3}
N 1620 -510 1700 -510 {lab=vin}
N 1700 -510 1770 -510 {lab=vin}
N 300 -400 310 -400 {lab=b}
N 870 -470 890 -470 {lab=b}
N 350 -280 350 -260 {lab=gnd}
C {sky130_fd_pr/nfet_01v8.sym} 580 -440 0 0 {name=M89
W=1
L=0.15
nf=1 
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet_01v8.sym} 1290 -440 0 0 {name=M90
W=2.5
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {gnd.sym} 600 -410 0 0 {name=l49 lab=gnd}
C {lab_pin.sym} 560 -440 3 0 {name=p217 sig_type=std_logic lab=gndb}
C {lab_pin.sym} 1270 -440 1 0 {name=p218 sig_type=std_logic lab=vddb}
C {sky130_fd_pr/nfet_01v8.sym} 1600 -480 0 0 {name=M91
W=1
L=0.15
nf=1 
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet_01v8.sym} 1790 -480 2 0 {name=M92
W=2.5
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {lab_pin.sym} 1690 -430 2 0 {name=p220 sig_type=std_logic lab=bot}
C {lab_pin.sym} 1310 -390 2 0 {name=p221 sig_type=std_logic lab=bot}
C {gnd.sym} 1670 -480 0 0 {name=l50 lab=gnd}
C {lab_pin.sym} 1750 -480 0 0 {name=p223 sig_type=std_logic lab=vdd}
C {lab_pin.sym} 1310 -490 2 0 {name=p224 sig_type=std_logic lab=vdd}
C {sky130_fd_pr/nfet_01v8.sym} 280 -310 0 0 {name=M93
W=1
L=0.15
nf=1 
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8.sym} 430 -310 0 1 {name=M94
W=1
L=0.15
nf=1 
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet_01v8.sym} 330 -480 0 0 {name=M95
W=2.5
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet_01v8.sym} 330 -400 0 0 {name=M96
W=2.5
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {lab_pin.sym} 380 -360 2 0 {name=p231 sig_type=std_logic lab=gndb}
C {sky130_fd_pr/pfet_01v8.sym} 910 -470 0 0 {name=M98
W=2.5
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet_01v8.sym} 1110 -470 0 1 {name=M99
W=2.5
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8.sym} 990 -370 0 0 {name=M97
W=1
L=0.15
nf=1 
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8.sym} 990 -280 0 0 {name=M100
W=1
L=0.15
nf=1 
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {lab_pin.sym} 410 -400 2 0 {name=p232 sig_type=std_logic lab=vdd}
C {gnd.sym} 1010 -240 0 0 {name=l52 lab=gnd}
C {gnd.sym} 1070 -370 0 0 {name=l53 lab=gnd}
C {lab_pin.sym} 1040 -420 2 0 {name=p233 sig_type=std_logic lab=vddb}
C {lab_pin.sym} 1010 -520 1 0 {name=p235 sig_type=std_logic lab=vdd}
C {ipin.sym} 220 -480 0 0 {name=p1 lab=clock}
C {ipin.sym} 1130 -470 2 0 {name=p5 lab=~clock}
C {ipin.sym} 1700 -510 1 0 {name=p6 lab=vin}
C {ipin.sym} 300 -400 0 0 {name=p7 lab=b}
C {lab_pin.sym} 450 -310 2 0 {name=p10 sig_type=std_logic lab=b}
C {lab_pin.sym} 870 -470 0 0 {name=p8 sig_type=std_logic lab=b}
C {lab_pin.sym} 1830 -480 2 0 {name=p3 sig_type=std_logic lab=~clock}
C {lab_pin.sym} 1560 -480 0 0 {name=p4 sig_type=std_logic lab=clock}
C {iopin.sym} 350 -510 3 0 {name=p2 lab=vdd}
C {iopin.sym} 350 -260 1 0 {name=p11 lab=gnd}
C {iopin.sym} 600 -470 3 0 {name=p12 lab=bot}
C {lab_pin.sym} 970 -280 0 0 {name=p13 sig_type=std_logic lab=~clock}
