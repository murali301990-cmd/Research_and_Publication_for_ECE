function c = aux_circuits(id)
%AUX_CIRCUITS Netlists for circuits 001-017 (values = default settings of the HTML labs).
%  Element row : {type, name, node1, node2, value, initial}
%     R ohm | C farad, v0 = v(node1)-v(node2) | L henry, i0 from node1 to node2
%     V volts or [t v] table | I amps or [t i] table, node1 -> node2 through the source
%     S gate [t 0/1] table | D value [Vf Ron], node1 = anode
%  Check row  : {label, 'eq' (lab/hand formula) or 'max' (limit), expected, @(t,P) measured, unit}
c.id = id;  D = [0.8 0.02];  e = {};  pr = {};  chk = {};
switch id
case '001'
    c.title = 'RC snubber';  c.tstop = 200e-9;
    e = {'V','Vin','s','0',[0 0; 20e-9 0; 28e-9 300; 200e-9 300],0
         'L','L_loop','s','a',45e-9,0
         'R','R_par','a','sw',0.5,0
         'C','C_oss','sw','0',450e-12,0
         'R','R_snub','sw','m',10,0
         'C','C_snub','m','0',2.2e-9,0};
    pr = {'V_DS','sw','0'; 'V_Csnub','m','0'};
    chk = {'Peak V_DS (lab limit: 30% overshoot)','max',390, @(t,P) max(P(:,1)), 'V'};
case '002'
    c.title = 'RCD clamp';  c.tstop = 300e-9;
    Vin=320; Vr=120; Llk=3.5e-6; Ipk=2.4; Rc=47e3; Cc=4.7e-9; fsw=100e3;
    Vc = fzero(@(v) v^2/Rc - 0.5*Llk*Ipk^2*fsw*v/(v-Vr), [Vr+1 2000]);   % steady clamp voltage
    e = {'V','Vin','in','0',Vin,0
         'V','V_reflected','s','in',Vr,0
         'L','L_lk','s','d',Llk,Ipk
         'C','C_oss','d','0',180e-12,Vin+Vr
         'D','D_clamp','d','cl',D,0
         'C','C_clamp','cl','in',Cc,Vc
         'R','R_clamp','cl','in',Rc,0};
    pr = {'V_DS','d','0'; 'V_clamp','cl','in'};
    chk = {'Peak V_DS = V_in + V_clamp','eq',Vin+Vc, @(t,P) max(P(:,1)), 'V'};
case '003'
    c.title = 'C snubber';  c.tstop = 150e-9;
    L=12e-9; Co=350e-12; I=18;
    e = {'V','V_bus','b','0',400,0
         'L','L_feed','b','f',100e-9,0
         'R','R_feed','f','p',0.05,0
         'C','C_snub','p','x',100e-9,400
         'R','ESR','x','0',0.015,0
         'L','L_loop','m','p',L,0
         'D','D_high','d','m',D,0
         'I','I_load','0','d',I,0
         'C','C_oss','d','0',Co,0
         'S','Q_low','d','0',[0 1; 10e-9 1; 10.1e-9 0],0};
    pr = {'V_DS','d','0'; 'V_snub','p','0'};
    chk = {'Peak V_DS = V_bus + I*sqrt(L/C_oss)','eq',400+I*sqrt(L/Co), @(t,P) max(P(:,1)), 'V'
           'Ringing frequency (C_oss in series with C_snub)','eq',1/(2*pi*sqrt(L*Co*100e-9/(Co+100e-9)))/1e6, @(t,P) ringf(t,P(:,1),30e-9)/1e6, 'MHz'};
case '004'
    c.title = 'Energy-recovery LCD snubber';  c.tstop = 6e-6;
    Vb=400; I=20; Cs=22e-9; Ls=4.5e-6; Lr=15e-6;
    e = {'V','V_bus','p','0',Vb,0
         'I','I_load','p','x',I,0
         'D','D_fw','x','p',D,0
         'R','R_iLs','x','y',1e-3,0
         'L','L_s','y','c',Ls,I
         'C','C_oss','c','0',200e-12,0
         'S','Q','c','0',[0 1; 0.5e-6 1; 0.501e-6 0; 3e-6 0; 3.001e-6 1],0
         'C','C_s','c','n',Cs,-Vb
         'D','D_c','n','p',D,0
         'D','D_r','p','q',D,0
         'L','L_r','q','n',Lr,0};
    pr = {'V_CE','c','0'; 'I_Ls_mV','x','y'};
    chk = {'Turn-off dv/dt = I/C_s','eq',I/Cs/1e6, @(t,P) slope(t,P(:,1),40,360,0.5e-6)/1e6, 'V/us'
           'Turn-on di/dt = V/L_s','eq',Vb/Ls/1e6, @(t,P) slope(t,P(:,2)/1e-3,2,12,3e-6)/1e6, 'A/us'
           'Peak V_CE below 1200 V rating','max',1200, @(t,P) max(P(:,1)), 'V'};
case '005'
    c.title = 'Active clamp';  T = 10e-6;  c.tstop = 3*T;
    Vin=230; Du=0.45; L=404.5e-6; td=120e-9;  Vc = Vin*Du/(1-Du);
    e = {'V','Vin','in','0',Vin,0
         'L','L_mag','in','d',L,-Vin*Du*T/L/2
         'S','Q_main','d','0',pwm(T,3,0,Du*T),0
         'D','D_main','0','d',D,0
         'S','Q_aux','d','cl',pwm(T,3,Du*T+td,T-td),0
         'D','D_aux','d','cl',D,0
         'C','C_clamp','cl','in',68e-9,Vc
         'C','C_oss','d','0',200e-12,0};
    pr = {'V_DS','d','0'; 'V_clamp','cl','in'};
    chk = {'Mean clamp voltage = V_in*D/(1-D)','eq',Vc, @(t,P) tmean(t,P(:,2),2*T), 'V'
           'Peak V_DS = V_in + V_clamp','eq',Vin+Vc, @(t,P) max(P(:,1)), 'V'};
case '006'
    c.title = 'Two-switch forward clamp';  T = 10e-6;  c.tstop = 3*T;
    Vin=380; Du=0.42; L=424e-6;  g = pwm(T,3,0,Du*T);
    e = {'V','Vin','in','0',Vin,0
         'S','Q_high','in','a',g,0
         'S','Q_low','b','0',g,0
         'R','R_imag','a','r',1e-3,0
         'L','L_mag','r','b',L,0
         'I','I_load','a','b',[g(:,1) 1.6*g(:,2)],0
         'D','D1','0','a',D,0
         'D','D2','b','in',D,0
         'C','C_high','in','a',100e-12,0
         'C','C_low','b','0',100e-12,0};
    pr = {'V_DS_low','b','0'; 'I_mag_mV','a','r'};
    chk = {'Peak V_DS = V_in + V_f','eq',Vin+0.8, @(t,P) max(P(:,1)), 'V'
           'Peak magnetizing current = V_in*D*T/L','eq',Vin*Du*T/L, @(t,P) max(P(:,2))/1e-3, 'A'};
case '007'
    c.title = 'Tertiary reset winding';  T = 10e-6;  c.tstop = 3*T;
    Vin=320; Du=0.40; L=710e-6; ratio=1;     % reset winding referred to the primary
    e = {'V','Vin','in','0',Vin,0
         'R','R_imag','in','r',1e-3,0
         'L','L_mag','r','d',L,0
         'S','Q','d','0',pwm(T,3,0,Du*T),0
         'D','D_reset','d','k',D,0
         'V','V_reset_level','k','0',Vin*(1+ratio),0
         'C','C_oss','d','0',100e-12,0};
    pr = {'V_DS','d','0'; 'I_mag_mV','in','r'};
    chk = {'Peak V_DS = V_in(1+Np/Nr)','eq',Vin*(1+ratio), @(t,P) max(P(:,1)), 'V'
           'Peak magnetizing current = V_in*D*T/L','eq',Vin*Du*T/L, @(t,P) max(P(:,2))/1e-3, 'A'};
case '008'
    c.title = 'TVS clamp';  c.tstop = 200e-9;
    Vin=200; Vbr=380; L=5e-6; Ipp=3.2; Rd=10.9;
    e = [{'V','Vin','in','0',Vin,0
          'R','R_ilk','in','r',1e-3,0
          'L','L_lk','r','d',L,Ipp
          'C','C_oss','d','0',150e-12,Vin}; zener('TVS','0','d',Vbr,Rd)];
    pr = {'V_DS','d','0'; 'I_lk_mV','in','r'};
    chk = {'Clamp voltage = V_BR + I_PP*R_dyn','eq',Vbr+Ipp*Rd, @(t,P) max(P(:,1)), 'V'
           'Clamp time = L*I/(V_clamp-V_in)','eq',L*Ipp/(Vbr+Ipp*Rd-Vin)*1e9, @(t,P) firstbelow(t,P(:,2),0)*1e9, 'ns'};
case '009'
    c.title = 'Zener clamp';  c.tstop = 200e-9;
    Vin=320; Vz=200; L=5e-6; Iz=2.1; Rz=0.5;
    e = [{'V','Vin','in','0',Vin,0
          'R','R_ilk','in','r',1e-3,0
          'L','L_lk','r','d',L,Iz
          'C','C_oss','d','0',150e-12,Vin
          'D','D_block','d','z',D,0}; zener('Z','in','z',Vz,Rz)];
    pr = {'V_DS','d','0'; 'I_lk_mV','in','r'};
    chk = {'Peak V_DS = V_in + V_Z + I*R_Z','eq',Vin+Vz+Iz*Rz, @(t,P) max(P(:,1)), 'V'
           'Clamp time = L*I/V_Z','eq',L*Iz/Vz*1e9, @(t,P) firstbelow(t,P(:,2),0)*1e9, 'ns'};
case '010'
    c.title = 'RC Zobel network';  c.tstop = 4e-6;
    R=50; L=25e-6; Cz=10e-9; I=6.4;
    e = {'I','I_drive','0','o',[0 0; 0.5e-6 0; 0.6e-6 I; 4e-6 I],0
         'R','R_load','o','m',R,0
         'L','L_load','m','0',L,0
         'R','R_z','o','z',R,0
         'C','C_z','z','0',Cz,0};
    pr = {'V_load','o','0'; 'V_Cz','z','0'};
    chk = {'Terminal voltage stays at I*R (no inductive spike)','eq',I*R, @(t,P) max(P(:,1)), 'V'};
case '011'
    c.title = 'Turn-off RCD snubber';  c.tstop = 25.6e-6;
    Vb=400; I=10; Cs=56e-9; Rs=105;
    e = {'V','V_bus','p','0',Vb,0
         'I','I_load','p','c',I,0
         'D','D_fw','c','p',D,0
         'S','Q','c','0',[0 1; 1e-6 1; 1.001e-6 0; 8e-6 0; 8.001e-6 1],0
         'D','D_s','c','s',D,0
         'C','C_s','s','0',Cs,0
         'R','R_s','s','c',Rs,0
         'C','C_oss','c','0',200e-12,0};
    pr = {'V_CE','c','0'; 'V_Cs','s','0'};
    chk = {'Turn-off dv/dt = I/C_s','eq',I/Cs/1e6, @(t,P) slope(t,P(:,1),40,360,1e-6)/1e6, 'V/us'
           'C_s left at end of on-time (5% of bus)','max',0.06*Vb, @(t,P) P(end,2), 'V'};
case '012'
    c.title = 'Turn-on RLD snubber';  c.tstop = 15.6e-6;
    Vb=380; I=8.5; Ls=32e-6; Rs=10;
    e = {'V','V_bus','p','0',Vb,0
         'I','I_load','p','x',I,0
         'D','D_fw','x','p',D,0
         'R','R_iLs','x','y',1e-3,0
         'L','L_s','y','c',Ls,0
         'D','D_r','c','r',D,0
         'R','R_s','r','x',Rs,0
         'S','Q','c','0',[0 0; 0.5e-6 0; 0.501e-6 1; 6e-6 1; 6.001e-6 0],0
         'C','C_oss','c','0',200e-12,Vb};
    pr = {'V_CE','c','0'; 'I_Ls_mV','x','y'};
    chk = {'Turn-on di/dt = V/L_s','eq',Vb/Ls/1e6, @(t,P) slope(t,P(:,2)/1e-3,1,7,0.5e-6)/1e6, 'A/us'
           'Turn-off peak = V_bus + I*R_s','eq',Vb+I*Rs, @(t,P) max(P(t>6e-6,1)), 'V'};
case {'013','015'}
    I=24.5; Vb=400;
    if strcmp(id,'013'), c.title='Undeland snubber'; Ls=28.5e-6; Cs=129e-9; Rs=15;
    else,                c.title='Marquardt snubber'; Ls=33.3e-6; Cs=140e-9; Rs=1000; end
    c.tstop = 25e-6;  g = [0 1; 1e-6 1; 1.001e-6 0; 21e-6 0; 21.001e-6 1];
    % clamp capacitor starts at its running level: bus + dV, dV^2/Rs = 0.5*Ls*I^2*fsw (20 kHz)
    dV = sqrt(0.5*28.5e-6*I^2*20e3*15);
    e = {'V','V_bus','p0','0',Vb,0
         'R','R_iLs','p0','y',1e-3,0
         'L','L_s','y','p',Ls,0
         'D','D_fw','mid','p',D,0
         'I','I_load','p0','mid',I,0
         'S','Q','mid','sn',g,0
         'R','R_iQ','sn','0',1e-3,0
         'D','D_cs','mid','s',D,0
         'C','C_s','s','0',Cs,0
         'D','D_ov','s','ov',D,0
         'C','C_ov','ov','0',10e-6,Vb+dV
         'R','R_s','ov','p0',Rs,0
         'C','C_oss','mid','0',300e-12,0};
    pr = {'V_CE','mid','0'; 'I_Ls_mV','p0','y'};
    chk = {'Turn-off dv/dt = I/C_s','eq',I/Cs/1e6, @(t,P) slope(t,P(:,1),40,360,1e-6)/1e6, 'V/us'
           'Turn-on di/dt = V/L_s','eq',Vb/Ls/1e6, @(t,P) slope(t,P(:,2)/1e-3,-20,-4,21e-6)/1e6, 'A/us'
           'Peak V_CE below 1200 V rating','max',1200, @(t,P) max(P(:,1)), 'V'};
    if strcmp(id,'015')     % recovery resonant loop (stand-alone, gated with the turn-on)
        Lr=15e-6; Cr=68e-9;
        e = [e; {'C','C_r','cr','0',Cr,Vb
                 'S','S_rec','cr','a',[0 0; 21e-6 0; 21.001e-6 1],0
                 'L','L_r','a','b',Lr,0
                 'D','D_rec','b','k',D,0
                 'R','R_irec','k','0',1e-3,0}];
        pr(end+1,:) = {'I_rec_mV','k','0'};
        chk(end+1,:) = {'Recovery peak current = V*sqrt(C_r/L_r)','eq',Vb*sqrt(Cr/Lr), @(t,P) max(P(:,3))/1e-3, 'A'};
    end
case '014'
    c.title = 'McMurray commutation';  c.tstop = 49e-6;
    Vb=390; I=85; Lc=36e-6; Cc=5.6e-6;  Ip = Vb*sqrt(Cc/Lc);
    e = {'V','V_bus','vb','0',Vb,0
         'D','T1','vb','out',[1.5 0.005],0
         'D','D1','out','w',[0.8 0.005],0
         'R','R_iD1','w','vb',1e-3,0
         'I','I_load','out','0',I,0
         'C','C_c','k','vb',Cc,Vb
         'L','L_c','k','j',Lc,0
         'S','T_aux','j','out',[0 0; 2e-6 0; 2.001e-6 1],0};
    pr = {'V_T1','vb','out'; 'I_D1_mV','w','vb'};
    chk = {'Peak commutation current - load = current in D1','eq',Ip-I, @(t,P) max(P(:,2))/1e-3, 'A'
           'Turn-off time t_q = 2*sqrt(LC)*acos(I/Ipk)','eq',2*sqrt(Lc*Cc)*acos(I/Ip)*1e6, @(t,P) dur(t,P(:,2)>1e-3)*1e6, 'us'};
case '016'
    c.title = 'DC-link busbar snubber';  c.tstop = 100e-9;
    Vb=600; I=60; didt=5.8e9; Ll=3.8e-9;
    e = {'V','V_bus','b','0',Vb,0
         'L','L_bus','b','f',35e-9,0
         'R','R_bus','f','p',0.05,0
         'C','C_snub','p','x',470e-9,Vb
         'R','ESR','x','0',0.005,0
         'L','L_loop','m','p',Ll,0
         'D','D_high','d','m',D,0
         'I','I_load','0','d',I,0
         'I','I_switch','d','0',[0 I; 10e-9 I; 10e-9+I/didt 0; 100e-9 0],0
         'C','C_oss','d','0',500e-12,0};
    pr = {'V_DS','d','0'; 'V_snub','p','0'};
    chk = {'Peak V_DS = V_bus + L_loop*di/dt','eq',Vb+Ll*didt, @(t,P) max(P(:,1)), 'V'};
case '017'
    c.title = 'Rectifier commutation snubber';  c.tstop = 12e-6;
    V=325; L=100e-6; Irr=2.8; R=82; C=15e-9;
    e = {'V','V_line','s','0',V,0
         'L','L_line','s','a',L,Irr
         'C','C_j','a','0',100e-12,V
         'R','R_snub','a','m',R,0
         'C','C_snub','m','0',C,V};
    pr = {'V_diode','a','0'; 'V_Csnub','m','0'};
    chk = {'Peak voltage (no snubber would give about 3.1 kV)','max',800, @(t,P) max(P(:,1)), 'V'};
otherwise
    error('Unknown circuit id %s', id);
end
c.els = e;  c.probes = pr;  c.checks = chk;
end

function g = pwm(T, n, ton, toff)
tr = 2e-9;  g = [0 double(ton == 0)];
for k = 0:n-1
    a = k*T + ton;  b = k*T + toff;
    if a > 0, g = [g; a 0; a+tr 1]; end %#ok<AGROW>
    g = [g; b 1; b+tr 0]; %#ok<AGROW>
end
end

function e = zener(name, anode, cathode, Vz, Rz)
m = [name '_m'];
e = {'D',[name '_fwd'],anode,cathode,[0.8 0.02],0
     'D',[name '_brk'],cathode,m,[1e-3 Rz],0
     'V',[name '_Vz'],m,anode,Vz,0};
end

function s = slope(t, v, lo, hi, after)
k = t >= after;  t = t(k);  v = v(k);
i1 = find(v >= lo, 1);  i2 = find(v >= hi, 1);
if isempty(i1) || isempty(i2) || i2 <= i1, s = NaN; return, end
s = (v(i2)-v(i1))/(t(i2)-t(i1));
end

function f = ringf(t, v, after)
k = t >= after;  t = t(k);  v = v(k) - mean(v(k));
i = find(v(1:end-1) < 0 & v(2:end) >= 0);
if numel(i) < 3, f = NaN; else, f = (numel(i)-1)/(t(i(end))-t(i(1))); end
end

function m = tmean(t, v, after)
k = t >= after;  m = trapz(t(k), v(k))/(t(find(k,1,'last')) - t(find(k,1)));
end

function x = firstbelow(t, v, th)
i = find(v <= th, 1);  if isempty(i), x = NaN; else, x = t(i); end
end

function d = dur(t, on)
d = trapz(t, double(on));
end
