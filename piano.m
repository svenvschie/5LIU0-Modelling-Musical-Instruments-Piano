clc; clear; close all;
%% Chosen key
key = "C4";

%% Key parameters from database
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

%% String constants
LC4 = 0.665; fC4 = 261.63;
Fs = 44100;
L = LC4*fC4/f;      % [m]     Estimated string length
T = mu*(f*2*L)^2;   % [N]     String tension
c = sqrt(T/mu);     % [m/s]   Propagation speed
w = 2*pi*f;         % [rad/s] Angular velocity
x = 0:1e-4:L;
t = 0:1e-4:1e-2;

[X,T] = meshgrid(x,t);
u = zeros(size(T));
J = 0.01;          % Hammer impulse [Ns]
xh = L/7;          % Hammer impact position

for n = 1:15
    Cn = 0;
    wn = n*pi*c/L;
    Dn = (2*J/(mu*L*wn))*sin(n*pi*xh/L);
    u = u+(Cn.*cos(n.*pi.*c./L.*T)+Dn.*sin(n.*pi.*c./L.*T)).* sin(n.*pi.*X./L);
end

figure;
h = plot(x,u(1,:));
grid on;
ylim([min(min(u)) max(max(u))])
for i = 1:size(u,1)
    set(h,'YData',u(i,:));
    drawnow;
end

% Add damping
u = u.*exp(-2*T);
% Normalize
u = u/max(abs(u));
% Play piano sound
sound(u,Fs);