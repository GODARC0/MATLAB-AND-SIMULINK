
clc;
clear;
close all;

%% 1. Robot dimensions
L1 = 1.2;
L2 = 0.9;

%% 2. Initial joint angles
q1_start = deg2rad(-30);
q2_start = deg2rad(30);

%% 3. Desired end-effector position
x_target = 1.4;
y_target = 0.8;

%% 4. Inverse Kinematics
D = (x_target^2 + y_target^2 - L1^2 - L2^2) ...
    / (2*L1*L2);

if abs(D) > 1
    error('Target is outside the robot workspace.');
end

q2_goal = acos(D);  % Elbow-down solution

q1_goal = atan2(y_target, x_target) ...
    - atan2(L2*sin(q2_goal), L1 + L2*cos(q2_goal));

%% 5. Smooth trajectory generation
T = 5;
dt = 0.03;
t = 0:dt:T;

tau = t/T;

% Cubic time scaling: starts and stops smoothly
s = 3*tau.^2 - 2*tau.^3;

q1 = q1_start + (q1_goal-q1_start).*s;
q2 = q2_start + (q2_goal-q2_start).*s;

%% 6. Animate the robot
figure('Color','w');

for k = 1:length(t)

    % Joint positions
    x0 = 0; y0 = 0;

    x1 = L1*cos(q1(k));
    y1 = L1*sin(q1(k));

    x2 = x1 + L2*cos(q1(k)+q2(k));
    y2 = y1 + L2*sin(q1(k)+q2(k));

    clf;

    plot([x0 x1 x2], [y0 y1 y2], ...
        '-o','LineWidth',5,'MarkerSize',10);

    hold on;

    plot(x_target,y_target,'rx','MarkerSize',15, ...
        'LineWidth',3);

    plot(x2,y2,'ko','MarkerFaceColor','k');

    grid on;
    axis equal;
    axis([-2.2 2.2 -2.2 2.2]);

    xlabel('X position');
    ylabel('Y position');
    title(sprintf('Robot Motion | Time = %.2f s',t(k)));

    legend('Robot arm','Target','End-effector', ...
        'Location','northeast');

    drawnow;
    pause(0.02);

end

%% 7. Plot joint trajectories
figure('Color','w');

subplot(2,1,1);
plot(t,rad2deg(q1),'LineWidth',2);
grid on;
ylabel('Joint 1 (degrees)');
title('Joint Position vs Time');

subplot(2,1,2);
plot(t,rad2deg(q2),'LineWidth',2);
grid on;
xlabel('Time (seconds)');
ylabel('Joint 2 (degrees)');
