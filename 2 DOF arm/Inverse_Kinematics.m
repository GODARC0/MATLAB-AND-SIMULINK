
clc;
clear;
close all;

%% Link lengths
L1 = 5;
L2 = 4;

%% Target position
x = input('Enter target X position: ');
y = input('Enter target Y position: ');

%% Check reachability
D = (x^2 + y^2 - L1^2 - L2^2)/(2*L1*L2);

if abs(D) > 1
    disp('Target is OUT OF REACH!');
    return;
end

%% Calculate both configurations
% Elbow-up
theta2_up = atan2(sqrt(1-D^2), D);

theta1_up = atan2(y,x) - ...
    atan2(L2*sin(theta2_up), ...
    L1 + L2*cos(theta2_up));

% Elbow-down
theta2_down = atan2(-sqrt(1-D^2), D);

theta1_down = atan2(y,x) - ...
    atan2(L2*sin(theta2_down), ...
    L1 + L2*cos(theta2_down));

%% Convert angles to degrees
angles = rad2deg([theta1_up, theta2_up;
                  theta1_down, theta2_down]);

fprintf('\nELBOW-UP CONFIGURATION\n');
fprintf('Theta 1 = %.2f degrees\n', angles(1,1));
fprintf('Theta 2 = %.2f degrees\n', angles(1,2));

fprintf('\nELBOW-DOWN CONFIGURATION\n');
fprintf('Theta 1 = %.2f degrees\n', angles(2,1));
fprintf('Theta 2 = %.2f degrees\n', angles(2,2));

%% Calculate joint positions for both arms
x1_up = L1*cos(theta1_up);
y1_up = L1*sin(theta1_up);

x2_up = x1_up + L2*cos(theta1_up+theta2_up);
y2_up = y1_up + L2*sin(theta1_up+theta2_up);

x1_down = L1*cos(theta1_down);
y1_down = L1*sin(theta1_down);

x2_down = x1_down + L2*cos(theta1_down+theta2_down);
y2_down = y1_down + L2*sin(theta1_down+theta2_down);

%% Plot both configurations
figure('Color','w');

plot([0 x1_up x2_up], [0 y1_up y2_up], ...
    '-o','LineWidth',3,'MarkerSize',8);
hold on;

plot([0 x1_down x2_down], [0 y1_down y2_down], ...
    '-s','LineWidth',3,'MarkerSize',8);

plot(x,y,'kp','MarkerFaceColor','y','MarkerSize',13);

text(x1_up,y1_up,'  Elbow-up');
text(x1_down,y1_down,'  Elbow-down');
text(x,y,'  Target');

xlabel('X Position');
ylabel('Y Position');

title('Inverse Kinematics - Two Configurations');

legend('Elbow-up','Elbow-down','Target');
grid on;
axis equal;

xlim([-10 10]);
ylim([-10 10]);
