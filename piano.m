clc; clear; close all;
%% Chosen key
key = "C4";

%% Key parameters
switch key
    case "C4"
        f  = 261.63;    %[Hz]   Frequency
        mu = 6.25e-3;   %[kg/m] Linear mass density
        d  = 1e-3;      %[m]    String diameter
    case "D4"
        f  = 293.66;
        mu = 5.94e-3;
        d  = 0.975e-3;
    case "E4"
        f  = 329.63;
        mu = 5.94e-3;
        d  = 0.975e-3;
    case "F4"
        f  = 349.23;
        mu = 5.94e-3;
        d  = 0.975e-3;
    case "G4"
        f  = 392.00;
        mu = 5.64e-3;
        d  = 0.950e-3;
end

%% Reference string (C4)
L_ref = 0.665; 
f_ref = 261.63;

%% Derived string properties
L = L_ref*f_ref/f;  % [m]     Estimated string length
T = mu*(f*2*L)^2;   % [N]     String tension
c = sqrt(T/mu);     % [m/s]   Propagation speed
w = 2*pi*f;         % [rad/s] Angular frequency

%% Simulation parameters
Fs = 44100;

dx = 1e-4;         % Spatial step [m]
dt = 1e-4;         % Time step [s]
duration = 1e-2;   % Simulation duration [s]

x = 0:dx:L;
t = 0:dt:duration;

%% Spatial and temporal grid
[X,Tgrid] = meshgrid(x,t);
u = zeros(size(Tgrid)); % Initialize empty displacement model (zero-filled matrix)

%% Audio parameters
durationAudio = 3;    % Audio duration [s]
dtAudio = 1/Fs;       % Audio time step [s]
xAudio = 0.95*L;      % Audio observation position [m]

tAudio = (0:dtAudio:durationAudio-dtAudio)';
y = zeros(size(tAudio));

%% Hammer parameters
J = 0.01; % Hammer impulse [Newton-seconds]
xh = L/7; % Hammer impact position [m]

%% Damping parameters
alphaFundamental = 2; % Fundamental decay rate [1/s]
beta = 0.0625;        % Frequency-dependent damping factor [1/s]

%% Harmonic synthesis
N = 15; % Number of harmonics

for n = 1:N
    Cn = 0;
    wn = n*pi*c/L;
    Dn = (2*J/(mu*L*wn))*sin(n*pi*xh/L);

    % Temporal oscillation
    temporal = Cn.*cos(wn.*Tgrid) + Dn.*sin(wn.*Tgrid);

    % Spatial standing wave shape
    spatial = sin(n.*pi.*X./L);

    % Harmonic displacement matrix
    harmonic = temporal.*spatial;

    % Superposition
    u = u + harmonic;

    % Temporal oscillation for audio
    temporalAudio = Cn.*cos(wn.*tAudio) + Dn.*sin(wn.*tAudio);

    % Spatial displacement at the observation position
    spatialAudio = sin(n*pi*xAudio/L);

    % Frequency-dependent damping
    alpha_n = alphaFundamental + beta*(n^2-1);
    dampingAudio = exp(-alpha_n*tAudio);

    % Audio superposition
    y = y + temporalAudio.*spatialAudio.*dampingAudio;
end

%% String animation
figure;
stringPlot = plot(x,u(1,:));
grid on;
ylim([min(min(u)) max(max(u))]);

for i = 1:size(u,1)
    set(stringPlot,'YData',u(i,:));
    drawnow;
end

%% Audio playback
y = y/max(abs(y)); % Normalization
sound(y,Fs);

%% Audio visualization
figure;
plot(tAudio,y);
xlabel('Time [s]');
ylabel('Amplitude');
title('Generated audio signal');
grid on;