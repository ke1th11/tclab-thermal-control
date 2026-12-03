%% setup.m - project setup for the TCLab thermal control repository
% Run this once from the repository root before opening any model:
%
%   >> setup
%
% It (1) adds every project folder to the MATLAB path and (2) defines the
% physical parameters of the TCLab heater used by the theoretical models
% (models/01_open_loop/DiagramaDeBlocos.slx and models/02_onoff/On_Off_Ideal.slx).

root = fileparts(mfilename('fullpath'));
addpath(genpath(root));

% --- Physical parameters of the heater (see report, section 1) ---
M     = 0.004;    % mass of the heater assembly            [kg]
A     = 0.0012;   % convection area                         [m^2]
Cp    = 500;      % specific heat capacity                  [J/(kg.K)]
Ta    = 23;       % ambient temperature                     [degC]
U     = 10;       % natural-convection heat-transfer coeff. [W/(m^2.K)]
alpha = 0.01;     % heater power per % of command           [W/%]

% --- Identified FOPDT model G(s) = K*exp(-L*s)/(T*s+1) (report, section 9.1) ---
K_estatico    = 0.7971;   % static gain                      [degC/%]
L_identificado = 28.20;   % dead time                        [s]
T_identificado = 163.08;  % time constant                    [s]

% --- Ziegler-Nichols (1st method) PID used in the experiments ---
Kp = 6.94;  Ti = 56.40;  Td = 14.10;

fprintf('TCLab project ready. Parameters loaded into the base workspace.\n');
