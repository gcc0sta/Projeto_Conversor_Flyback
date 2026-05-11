clear; clc;

% CNY17-1
CTR_min = 0.4;
V_cesat = 0.25;
V_led = 1.39;
I_cesat = 2.5e-3;
C_opto = 5.2e-12;

% TLV431
V_ref = 1.24;

E = 90;
D = 0.45;
L1 = 200e-6;
fs = 50e3;
Vo = 19.5;
Ro = 5.85;
C_out = 330e-6;
V_dd = 5;

R_bias = 680;
I_bias = V_led/R_bias;

R_pullupmin = (V_dd-V_cesat)/I_cesat;
R_ledmax = ((Vo-V_led-V_ref)*R_pullupmin*CTR_min)/(V_dd-V_cesat+I_bias*R_pullupmin*CTR_min);

j1 = E*D/(L1*fs);
r1 = (2*L1*fs)/D^2;
j2 = E^2*D/(L1*fs*Vo);
g2 = E*D^2/(L1*fs*Vo);
r2 = 2*L1*fs*Vo^2/(E^2*D^2);
    
paralelo = Ro*r2/(Ro + r2);

s = tf('s');
Gvd = tf([0 paralelo*j2], [C_out*paralelo 1]);
Gdilp = tf([0 L1*fs], [0 E]);

% projeto controle

f_cros = 10e3;
mf = 90;
Rs = 3*0.22;
G_planta = Gvd*Gdilp/Rs;
bode(G_planta);
grid on;

G_m = -0.585;
P_m = -83.3;

ang_boost = mf - P_m - 90;
G = 1/(10^(G_m/20));
K = tand(ang_boost/2 + 45);
fz = f_cros/K;
fp = f_cros*K;

R1 = 10e3;
R2 = K^2*G*R1/(K^2-1);
C1 = (K^2-1)/(2*pi*f_cros*G*R1*K);
C2 = 1/(2*pi*f_cros*G*R1*K);
Rb = V_ref*R1/(Vo - V_ref);

% valores comerciais escolhidos
Rpullup_c = 6.8e3;
Rled_c = 180;
R1_c = 10e3;
R2_c = 11e3;
C1_c = 25e-9;
C2_c = 82e-12;
Rb_c = 680;

C_comp = (1/(2*pi*R2_c*3*f_cros)) - C_opto;
Go = CTR_min*Rpullup_c/Rled_c;
