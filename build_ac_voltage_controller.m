%% build_ac_voltage_controller.m
% Single-phase AC Voltage Controller (thyristor phase control)
% Based on "Simulation of AC Voltage Controller using MATLAB.pdf"
% GMRIT augmented experiment, B. Ashish (20341A0207) et al.
% Antiparallel SCRs T1/T2, firing-angle control, R load.
% Change alpha_deg below (0-180) and rerun to see RMS change.
% Base Simulink only (no Simscape Electrical needed).
clear; clc;
Vs_rms = 230; f = 50; R_load = 23; alpha_deg = 90;
Vm = Vs_rms*sqrt(2); alpha = alpha_deg*pi/180;
Vrms = Vs_rms*sqrt(1-alpha/pi+sin(2*alpha)/(2*pi));
fprintf('alpha=%g deg  Vrms=%.2f V  Irms=%.2f A  P=%.1f W\n',alpha_deg,Vrms,Vrms/R_load,Vrms^2/R_load);

mdl='ACVoltageController';
if bdIsLoaded(mdl), close_system(mdl,0); end
new_system(mdl); open_system(mdl);
set_param(mdl,'StopTime','0.04','Solver','ode45','MaxStep','1e-5');
add=@(lib,name,pos) add_block(lib,[mdl '/' name],'Position',pos);
line=@(a,b) add_line(mdl,a,b,'autorouting','on');

% AC source vs = Vm*sin(2*pi*f*t)
add('simulink/Sources/Sine Wave','AC_Source_vs',[30 60 90 110]);
set_param([mdl '/AC_Source_vs'],'Amplitude',num2str(Vm),'Frequency',num2str(2*pi*f),'Phase','0');

% Gate pulses T1/T2 combined: period = half cycle, delay = alpha/(2*pi*f)
% width percent of half-cycle period = (180-alpha_deg)/180*100
add('simulink/Sources/Pulse Generator','Gate_T1_T2',[30 180 110 230]);
set_param([mdl '/Gate_T1_T2'],'Period','0.01','PulseWidth',num2str((180-alpha_deg)/180*100), ...
  'PhaseDelay',num2str(alpha/(2*pi*f)),'Amplitude','1');

% vo = vs * gate (ideal thyristor conduction, R load)
add('simulink/Math Operations/Product','Thyristor_T1_T2_vo',[220 70 260 120]);
line('AC_Source_vs/1','Thyristor_T1_T2_vo/1');
line('Gate_T1_T2/1','Thyristor_T1_T2_vo/2');

% io = vo/R
add('simulink/Math Operations/Gain','Load_R_io',[340 80 410 110]);
set_param([mdl '/Load_R_io'],'Gain',num2str(1/R_load));
line('Thyristor_T1_T2_vo/1','Load_R_io/1');

% RMS display (analytic, R load)
add('simulink/Sources/Constant','Vrms_analytic',[340 180 430 210]);
set_param([mdl '/Vrms_analytic'],'Value',num2str(Vrms));
add('simulink/Sinks/Display','Display_Vrms',[480 180 560 210]);
line('Vrms_analytic/1','Display_Vrms/1');
add('simulink/Sources/Constant','Alpha_deg',[340 240 430 270]);
set_param([mdl '/Alpha_deg'],'Value',num2str(alpha_deg));
add('simulink/Sinks/Display','Display_alpha',[480 240 560 270]);
line('Alpha_deg/1','Display_alpha/1');

% Scope: vs, gate x100, vo, io x20
add('simulink/Math Operations/Gain','Gate_x100',[220 180 290 210]);
set_param([mdl '/Gate_x100'],'Gain','100'); line('Gate_T1_T2/1','Gate_x100/1');
add('simulink/Math Operations/Gain','Io_x20',[480 80 550 110]);
set_param([mdl '/Io_x20'],'Gain','20'); line('Load_R_io/1','Io_x20/1');
add('simulink/Signal Routing/Mux','Mux_scope',[620 60 625 220]);
set_param([mdl '/Mux_scope'],'Inputs','4');
line('AC_Source_vs/1','Mux_scope/1'); line('Gate_x100/1','Mux_scope/2');
line('Thyristor_T1_T2_vo/1','Mux_scope/3'); line('Io_x20/1','Mux_scope/4');
add('simulink/Sinks/Scope','Scope_vs_gate_vo_io',[680 90 740 190]);
line('Mux_scope/1','Scope_vs_gate_vo_io/1');

% Logging
names={'vs_log','vo_log','io_log'}; src={'AC_Source_vs/1','Thyristor_T1_T2_vo/1','Load_R_io/1'};
for k=1:3
  add('simulink/Sinks/To Workspace',names{k},[620 260+50*k 720 290+50*k]);
  set_param([mdl '/' names{k}],'VariableName',names{k},'SaveFormat','Timeseries');
  line(src{k},[names{k} '/1']);
end

save_system(mdl); fprintf('Saved %s.slx\n',mdl);
out=sim(mdl);
figure; plot(out.vo_log.Time*1000,out.vs_log.Data,'--',out.vo_log.Time*1000,out.vo_log.Data); grid on;
xlabel('time (ms)'); ylabel('voltage (V)'); legend('vs','vo');
title(sprintf('AC voltage controller alpha=%g deg Vrms=%.1f V',alpha_deg,Vrms));
% RMS vs alpha curve
a=linspace(0,pi,181); vr=Vs_rms*sqrt(1-a/pi+sin(2*a)/(2*pi));
figure; plot(a*180/pi,vr); grid on; xlabel('alpha (deg)'); ylabel('Vrms (V)');
title('Output RMS vs firing angle (R load)');
