clear; clc; close all;

%% ---------- PART A: Fuzzy controller ----------
fis = mamfis('Name','charger');

fis = addInput(fis,[0 100],'Name','SOC');
fis = addMF(fis,'SOC','trapmf',[0 0 20 40],'Name','Low');
fis = addMF(fis,'SOC','trimf',[20 50 80],'Name','Medium');
fis = addMF(fis,'SOC','trimf',[60 80 95],'Name','High');
fis = addMF(fis,'SOC','trapmf',[90 97 100 100],'Name','Full');

fis = addInput(fis,[0 60],'Name','Temp');
fis = addMF(fis,'Temp','trapmf',[0 0 25 35],'Name','Normal');
fis = addMF(fis,'Temp','trimf',[30 40 50],'Name','Warm');
fis = addMF(fis,'Temp','trapmf',[45 50 60 60],'Name','Hot');

fis = addOutput(fis,[0 3],'Name','Iref');
fis = addMF(fis,'Iref','trimf',[0 0 0.5],'Name','VeryLow');
fis = addMF(fis,'Iref','trimf',[0.3 0.8 1.5],'Name','Low');
fis = addMF(fis,'Iref','trimf',[1 1.8 2.5],'Name','Medium');
fis = addMF(fis,'Iref','trapmf',[2 2.7 3 3],'Name','High');

rules = [
 "SOC==Low & Temp==Normal => Iref==High"
 "SOC==Low & Temp==Warm => Iref==Medium"
 "SOC==Medium & Temp==Normal => Iref==High"
 "SOC==Medium & Temp==Warm => Iref==Medium"
 "SOC==High & Temp==Normal => Iref==Low"
 "SOC==High & Temp==Warm => Iref==VeryLow"
 "SOC==Full => Iref==VeryLow"
 "Temp==Hot => Iref==VeryLow"
];
fis = addRule(fis,rules);

% Screenshots for the report
figure; plotfis(fis);
figure; plotmf(fis,'input',1); title('SOC membership functions');
figure; plotmf(fis,'input',2); title('Temperature membership functions');
figure; plotmf(fis,'output',1); title('Iref membership functions');
figure; gensurf(fis); title('Fuzzy rule surface');

%% ---------- PART B: Run 3 cases ----------
cases = [0.2 25; 0.5 25; 0.2 40];          % [start SOC, ambient temp]
names = {'20% SOC, 25 C','50% SOC, 25 C','20% SOC, 40 C'};
Vin = 24;

for c = 1:3
    SOC0 = cases(c,1); Tamb = cases(c,2);
    [t,S1,T1,I1,V1] = sim_charger(1,fis,SOC0,Tamb);   % normal CC-CV
    [~,S2,T2,I2,V2] = sim_charger(2,fis,SOC0,Tamb);   % fuzzy
    D1 = V1/Vin;  D2 = V2/Vin;                        % duty cycle

    figure('Name',names{c});
    subplot(4,1,1); plot(t,S1*100,t,S2*100); ylabel('SOC (%)'); title(names{c}); legend('CC-CV','Fuzzy'); grid on
    subplot(4,1,2); plot(t,I1,t,I2); ylabel('Current (A)'); grid on
    subplot(4,1,3); plot(t,T1,t,T2); ylabel('Temp (C)'); grid on
    subplot(4,1,4); plot(t,D1,t,D2); ylabel('Duty D'); xlabel('Time (s)'); grid on

    a = find(S1>=0.95,1); if isempty(a), a = NaN; end
    b = find(S2>=0.95,1); if isempty(b), b = NaN; end

    fprintf('\n=== %s ===\n',names{c});
    fprintf('                 CC-CV     Fuzzy\n');
    fprintf('Time to 95%% (s): %6.0f    %6.0f\n',a,b);
    fprintf('Peak temp (C):   %6.1f    %6.1f\n',max(T1),max(T2));
    fprintf('Peak current(A): %6.2f    %6.2f\n',max(I1),max(I2));
    fprintf('Peak duty:       %6.3f    %6.3f\n',max(D1),max(D2));
    fprintf('Avg duty:        %6.3f    %6.3f\n',mean(D1),mean(D2));
end

%% ---------- PART C: Battery + buck model ----------
function [t,SOC,T,I,V] = sim_charger(mode,fis,SOC0,Tamb)
    Q = 0.5*3600; Rint = 0.1; Cth = 60; Rth = 15;   % capacity (C), resistance, thermal
    N = 6000; dt = 1;
    t = (0:N-1)'; SOC = zeros(N,1); T = SOC; I = SOC; V = SOC;
    s = SOC0; temp = Tamb;
    for k = 1:N
        Voc = 9.9 + 2.7*s;                          % open-circuit voltage
        if mode == 1
            i = min(3,(12.6-Voc)/Rint);             % CC then CV at 12.6 V
        else
            i = evalfis(fis,[s*100 temp]);          % fuzzy decides current
            i = min(i,(12.6-Voc)/Rint);             % never exceed 12.6 V
        end
        i = max(i,0);
        SOC(k) = s; T(k) = temp; I(k) = i; V(k) = Voc + i*Rint;
        s = min(s + i*dt/Q, 1);
        temp = temp + dt*(i^2*Rint - (temp-Tamb)/Rth)/Cth;
    end
end
