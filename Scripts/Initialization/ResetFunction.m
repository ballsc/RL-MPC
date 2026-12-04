% Reset function to randomize starting scenario, position, and angle from
% driving scenario. Also, assigns max time based on scenario
%
% scenario        - scenario randomly chosen from all scenarios
% initialPosition - random position within chosen scenario
% initialAngle    - random angle based on random position in the lane
% max_time        - time taken to get to the end of the lane
%
function [initialPosition, initialAngle, scenario, max_time, initialVehicleVelocity] = ResetFunction()
    % set initial velocity between 25 and 35 mph
    % initialVehicleVelocity = 6.7*rand + 8.9;
    initialVehicleVelocity = 8.9; % 25 mph
    
    % scenarios = {@small_OvalTrack, @large_OvalTrack, @longStraight, ...
    %             @multiCurv, @leftCurv, @rightCurv};
    % scenarios = {@large_OvalTrack, @leftCurv, @rightCurv};
    % scenarios = {@leftCurv, @rightCurv};
    scenarios = {@large_OvalTrack};

    % find random scenario
    random_number = randi(numel(scenarios));
    [scenario_data, scenario] = scenarios{random_number}();
    % get max_time
    % max_time = roadLength/initialVehicleVelocity;
    % max_time = 390;% one loop around track
    max_time = 100; % 500 SAC timesteps

    % select random initial position
    random_starting_position = randi(4);
    initialPosition = scenario_data.ActorPoses(random_starting_position).Position;
    initialAngle = scenario_data.ActorPoses(random_starting_position).Yaw;

    % add noise to initial position/angle
    % position noise between -max_pos and max_pos meters
    max_pos = 0;
    position_noise = [2*max_pos*rand - max_pos, ...
                      2*max_pos*rand - max_pos, 0];
    initialPosition = initialPosition + position_noise;
    % angle noise between -max_ang and max_ang degrees
    max_ang = 0;
    angle_noise = 2*max_ang*rand - max_ang;
    initialAngle = initialAngle + angle_noise;
end