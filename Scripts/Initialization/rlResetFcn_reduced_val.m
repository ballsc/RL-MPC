function in = rlResetFcn_reduced_val(in)

    [initialPosition, initialAngle, scenario, max_time, initialVehicleVelocity] = ...
        valReset();

    mdl = "SAC_MPC_angle_reduced";

    in = setVariable(in, "max_time", max_time, Workspace=mdl);
    in = setVariable(in, "initialPosition", initialPosition, Workspace=mdl);
    in = setVariable(in, "initialAngle", initialAngle, Workspace="Plant_angle");
    in = setVariable(in, "scenario", scenario, Workspace=mdl);
    in = setVariable(in, "initialVehicleVelocity", initialVehicleVelocity, Workspace=mdl);
    in = setVariable(in, "initialVehicleVelocity", initialVehicleVelocity, Workspace="Plant_angle");
    in = setVariable(in, "simStepSize", 0.05, Workspace=mdl);
    in = setVariable(in, "simStepSize", 0.05, Workspace="Plant_angle");

end

function [initialPosition, initialAngle, scenario, max_time, initialVehicleVelocity] = valReset()
    % set initial velocity between 25 and 35 mph
    % initialVehicleVelocity = 6.7*rand + 8.9;
    initialVehicleVelocity = 8.9; % 25 mph
    
    % val_scenarios = {@oval, @straight_left, @straight_left_multi, ... 
    %                 @straight_right, @straight_right_multi};
    val_scenarios = {@straight_right};
    
    % find random scenario
    random_number = randi(numel(val_scenarios));
    [scenario, road_length] = val_scenarios{random_number}();
    % get max_time
    max_time = road_length/initialVehicleVelocity;
    
    % select random initial position
    random_starting_position = randi(numel(scenario.Actors));
    initialPosition = scenario.Actors(random_starting_position).Position;
    initialAngle = scenario.Actors(random_starting_position).Yaw;
    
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