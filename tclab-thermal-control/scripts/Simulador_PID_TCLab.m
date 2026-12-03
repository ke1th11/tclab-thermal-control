%% Simulador_PID_TCLab.m
% Ferramenta Interativa de Sintonização para Relatório
close all; 

% --- Parâmetros Físicos Identificados ---
K = 0.7971; L = 28.20; T = 163.08;
dt = 2; t = 0:dt:1000; n = length(t);
delay_samples = round(L/dt); 

% Pré-cálculo da planta (Discreto)
a = exp(-dt/T); b = K * (1 - a);

% --- Interface Gráfica ---
fig = uifigure('Name', 'Dashboard TCLab: Ajuste PID', 'Position', [200 200 850 450], 'Color', [0.94 0.94 0.94]);
gl = uigridlayout(fig, [1 2]); gl.ColumnWidth = {240, '1x'};

% Painel de Controlos
pnl = uipanel(gl, 'Title', 'Ganhos de Ziegler-Nichols', 'FontSize', 11, 'FontWeight', 'bold');
uilabel(pnl, 'Text', 'Kp (Proporcional):', 'Position', [20 380 150 20]);
sldKp = uislider(pnl, 'Limits', [0.1 20], 'Value', 6.94, 'Position', [20 360 200 3]);
uilabel(pnl, 'Text', 'Ti (Integral):', 'Position', [20 280 150 20]);
sldTi = uislider(pnl, 'Limits', [1 200], 'Value', 56.4, 'Position', [20 260 200 3]);
uilabel(pnl, 'Text', 'Td (Derivativo):', 'Position', [20 180 150 20]);
sldTd = uislider(pnl, 'Limits', [0 50], 'Value', 14.1, 'Position', [20 160 200 3]);

% Área do Gráfico
ax = uiaxes(gl); grid(ax, 'on'); hold(ax, 'on');
hLine = plot(ax, t, zeros(1,n)+24, 'LineWidth', 2.5, 'Color', [0 0.44 0.74]);
yline(ax, 50, '--r', 'Setpoint (50ºC)', 'LineWidth', 1.5);
ylim(ax, [20 75]); xlim(ax, [0 1000]);
title(ax, 'Emulação de Resposta em Tempo Real (Z-N 1º Método)');
ylabel(ax, 'Temperatura (ºC)'); xlabel(ax, 'Tempo (s)');

% Funções de atualização
f_sim = @(src, event) run_sim(hLine, n, delay_samples, a, b, sldKp.Value, sldTi.Value, sldTd.Value, dt);
sldKp.ValueChangingFcn = f_sim;
sldTi.ValueChangingFcn = f_sim;
sldTd.ValueChangingFcn = f_sim;

% Execução inicial
run_sim(hLine, n, delay_samples, a, b, 6.94, 56.4, 14.1, dt);

function run_sim(line, n, delay, a, b, Kp, Ti, Td, dt)
y = zeros(1, n); u = zeros(1, n); e = zeros(1, n); SP = 26;
q0 = Kp * (1 + dt/Ti + Td/dt);
q1 = -Kp * (1 + 2*Td/dt);
q2 = (Kp * Td) / dt;
for k = 3:n
    e(k) = SP - y(k-1);
    u(k) = u(k-1) + q0*e(k) + q1*e(k-1) + q2*e(k-2);
    if u(k) > 100, u(k) = 100; elseif u(k) < 0, u(k) = 0; end
    if k > delay + 1, y(k) = a*y(k-1) + b*u(k-delay-1); else, y(k) = a*y(k-1); end
end
line.YData = y + 24;
drawnow limitrate;
end
