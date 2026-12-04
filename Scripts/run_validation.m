%% Reinforcement Learning Validation Script

numWorkers = 8;
numEpisodes = 100;

max_steps = struct('oval', 770, ...
                   'straight_right', 398, ...
                   'straight_right_multi', 642, ...
                   'straight_left', 398, ...
                   'straight_left_multi', 642);

maxSteps = max_steps.straight_right;
targetSteps = maxSteps - 50;

rng(42, 'twister');

%% Load Most Recently Trained Agent
if ~exist('a', 'var')
    files = dir('trainedAgent_*.mat');
    
    assert(~isempty(files), ...
        'No trained agent files found.');
    
    [~, idx] = max([files.datenum]);
    agentFile = files(idx).name;
    
    load(agentFile, 'a');
    
    fprintf('Loaded agent: %s\n', agentFile);
end

%% Disable Exploration and GPU Learning
if isprop(a, 'UseExplorationPolicy')
    a.UseExplorationPolicy = false;
end

if isprop(a, 'UseGPUForLearning')
    a.UseGPUForLearning = "off";
end

%% Load Corresponding Environment
numActions = prod(a.ActionInfo.Dimension);

if numActions == 2
    load("RL_Environments\reduced_env.mat");
    env.ResetFcn = @(in)rlResetFcn_reduced_val(in);
elseif numActions == 4
    load("RL_Environments\full_env.mat");
    env.ResetFcn = @(in)rlResetFcn_val(in);
else
    assert(exist('env','var') == 1, ...
        'Environment "env" is not defined.');
end

env.UseFastRestart = "on";

%% Initialize Parallel Workers
pool = gcp('nocreate');

if isempty(pool)
    parpool('local', numWorkers);
elseif pool.NumWorkers ~= numWorkers
    delete(pool);
    parpool('local', numWorkers);
end

%% Validation Options
simOpts = rlSimulationOptions( ...
    'MaxSteps', maxSteps, ...
    'NumSimulations', numEpisodes, ...
    'StopOnError', 'on', ...
    'UseParallel', true);

%% Run Validation
disp('Starting agent validation...');

tic;
out = sim(env, a, simOpts);
validationTime = toc;

%% define output data structure
out_struct = struct('swAngleDeg', [], ...
    'lateralJerk', [], ...
    'lateralAcceleration', [], ...
    'midOffset', []);

out_data = repmat(out_struct, numEpisodes, 1);

%% Extract Episode Statistics
episodeRewards = zeros(numEpisodes, 1);
episodeSteps = zeros(numEpisodes, 1);

for i = 1:numEpisodes

    rewards = out(i).Reward.Data;

    episodeRewards(i) = sum(rewards(:));
    episodeSteps(i) = numel(rewards);

    % gather required output data
    sim_info = out(i).SimulationInfo(1);
    out_data(i).swAngleDeg = squeeze(find(sim_info.logsout, 'swAngleDeg').Values.Data);
    out_data(i).lateralJerk = squeeze(find(sim_info.logsout, 'lateralJerk').Values.Data);
    out_data(i).lateralAcceleration = squeeze(find(sim_info.logsout, 'lateralAcceleration').Values.Data);
    out_data(i).midOffset = squeeze(find(sim_info.logsout, 'midOffset').Values.Data);

end

%% Calculate Validation Metrics
averageReward = mean(episodeRewards);
stdReward = std(episodeRewards);

averageSteps = mean(episodeSteps);
stdSteps = std(episodeSteps);

successRate = 100 * mean(episodeSteps >= targetSteps);
completionRate = 100 * mean(episodeSteps >= maxSteps);

%% Display Validation Results
fprintf('\n===== Validation Results =====\n');
fprintf('Number of episodes: %d\n', numEpisodes);
fprintf('Average reward: %.2f\n', averageReward);
fprintf('Reward standard deviation: %.2f\n', stdReward);
fprintf('Average steps: %.2f\n', averageSteps);
fprintf('Steps standard deviation: %.2f\n', stdSteps);
fprintf('Minimum steps: %d\n', min(episodeSteps));
fprintf('Maximum steps: %d\n', max(episodeSteps));
fprintf('Target success rate: %.2f%%\n', successRate);
fprintf('Full completion rate: %.2f%%\n', completionRate);
fprintf('Validation time: %.2f seconds\n', validationTime);

%% Plot Validation Performance
figure('Name', 'RL Agent Validation', ...
    'Color', 'w');

tiledlayout(2,2);

nexttile;
plot(episodeRewards, 'LineWidth', 1);
yline(averageReward, '--r', 'Average');
xlabel('Episode');
ylabel('Total Reward');
title('Episode Rewards');
grid on;

nexttile;
plot(episodeSteps, 'LineWidth', 1);
yline(targetSteps, '--r', 'Target');
yline(averageSteps, '--k', 'Average');
xlabel('Episode');
ylabel('Steps');
title('Episode Duration');
grid on;

nexttile;
histogram(episodeRewards);
xlabel('Total Reward');
ylabel('Frequency');
title('Reward Distribution');
grid on;

nexttile;
histogram(episodeSteps);
xline(targetSteps, '--r', 'Target');
xlabel('Steps');
ylabel('Frequency');
title('Episode Duration Distribution');
grid on;

%% Save Validation Results
results = table( ...
    (1:numEpisodes)', ...
    episodeRewards, ...
    episodeSteps, ...
    episodeSteps >= targetSteps, ...
    'VariableNames', ...
    {'Episode', 'Reward', 'Steps', 'Success'});

filename = ['validationResults_' ...
    datestr(now, 'yyyymmdd_HHMMSS')];

save([filename '.mat'], ...
    'results', ...
    'agentFile', ...
    'averageReward', ...
    'stdReward', ...
    'averageSteps', ...
    'stdSteps', ...
    'successRate', ...
    'completionRate', ...
    'validationTime', ...
    'out_data');

savefig([filename '.fig']);

%% Close Parallel Workers
delete(gcp('nocreate'));

disp('Validation complete. Results saved.');