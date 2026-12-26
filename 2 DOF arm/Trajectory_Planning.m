
clc;
clear;
close all;

%% Robot parameters
L1 = 5;
L2 = 4;

%% Initial and final joint angles (degrees)
theta_start = [30 30];
theta_end   = [60 -30];

%% Simulation parameters
T = 5;              % Total time (seconds)
dt = 0.05;          % Time step
t = 0:dt:T;

%% Convert angles to radians
q0 = deg2rad(theta_start);
qf = deg2rad(theta_end);

%% Cubic interpolation
% Zero initial and final velocity
s = 3*(t/T).^2 - 2*(t/T).^3;

q1 = q0(1) + (qf(1)-q0(1))*s;
q2 = q0(2) + (qf(2)-q0(2))*s;

%% Calculate velocity
dq1 = gradient(q1,dt);
dq2 = gradient(q2,dt);

%% Calculate acceleration
ddq1 = gradient(dq1,dt);
ddq2 = gradient(dq2,dt);

%% Create figure
figure('Color','w');

for k = 1:length(t)

    % Forward kinematics
    x1 = L1*cos(q1(k));
    y1 = L1*sin(q1(k));

    x2 = x1 + L2*cos(q1(k)+q2(k));
    y2 = y1 + L2*sin(q1(k)+q2(k));

    % Draw robot
    clf;

    plot([0 x1 x2],[0 y1 y2], ...
        '-o','LineWidth',4,'MarkerSize',9);

    hold on;

    plot(x2,y2,'ro','MarkerFaceColor','r');

    xlabel('X Position');
    ylabel('Y Position');

    title(sprintf('Robot Trajectory | Time = %.2f s',t(k)));

    grid on;
    axis equal;
    xlim([-10 10]);
    ylim([-10 10]);

    drawnow;
    pause(0.02);

end

%% Plot joint position profiles
figure('Color','w');

plot(t,rad2deg(q1),'LineWidth',2);
hold on;
plot(t,rad2deg(q2),'LineWidth',2);

xlabel('Time (seconds)');
ylabel('Joint angle (degrees)');
title('Joint Position vs Time');
legend('Joint 1','Joint 2');
grid on;

%% Plot joint velocities
figure('Color','w');

plot(t,rad2deg(dq1),'LineWidth',2);
hold on;
plot(t,rad2deg(dq2),'LineWidth',2);

xlabel('Time (seconds)');
ylabel('Angular velocity (degrees/second)');
title('Joint Velocity vs Time');
legend('Joint 1','Joint 2');
grid on;

%% Plot joint accelerations
figure('Color','w');

plot(t,rad2deg(ddq1),'LineWidth',2);
hold on;
plot(t,rad2deg(ddq2),'LineWidth',2);

xlabel('Time (seconds)');
ylabel('Angular acceleration (degrees/second^2)');
title('Joint Acceleration vs Time');
legend('Joint 1','Joint 2');
grid on;
