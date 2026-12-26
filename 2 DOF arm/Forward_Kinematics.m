
clc;
clear;
close all;

%% Link lengths
L1 = 5;
L2 = 4;

%% Take joint angles from user
theta1 = input('Enter Joint 1 angle (degrees): ');
theta2 = input('Enter Joint 2 angle (degrees): ');

%% Convert degrees to radians
t1 = deg2rad(theta1);
t2 = deg2rad(theta2);

%% Forward Kinematics
x1 = L1*cos(t1);
y1 = L1*sin(t1);

x2 = x1 + L2*cos(t1+t2);
y2 = y1 + L2*sin(t1+t2);

%% Display end-effector position
fprintf('\nEnd-Effector Position:\n');
fprintf('X = %.2f units\n', x2);
fprintf('Y = %.2f units\n', y2);

%% Plot robotic arm
figure('Color','w');

plot([0 x1 x2], [0 y1 y2], ...
    '-o','LineWidth',4,'MarkerSize',9);

hold on;

% Mark joints
plot(0,0,'ks','MarkerFaceColor','k');
plot(x1,y1,'bo','MarkerFaceColor','b');
plot(x2,y2,'ro','MarkerFaceColor','r');

% Labels
text(x1,y1,'  Joint 2');
text(x2,y2,'  End Effector');

xlabel('X Position');
ylabel('Y Position');
title('2-Link Robot - Forward Kinematics');

grid on;
axis equal;

xlim([-10 10]);
ylim([-10 10]);

