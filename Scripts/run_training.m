%% Reinforcement Learning Training Script

numWorkers = 8;

%% Check Agent and Load Environment
assert(exist('a','var') == 1, ...
    'Agent "a" is not defined.');

if a.ActionInfo.Dimension(1) == 2
    load("RL_Environments\reduced_env.mat");
elseif a.ActionInfo.Dimension(1) == 4
    load("RL_Environments\full_env.mat");
else
    assert(exist('env','var') == 1, ...
        'Environment "env" is not defined.');
end

if gpuDeviceCount > 0
    a.UseGPUForLearning = "on";
else
    a.UseGPUForLearning = "off";
end

% Avoid recompiling between episodes
env.UseFastRestart = "on";

%% Initialize Parallel Workers
pool = gcp('nocreate');

if isempty(pool)
    parpool('local', numWorkers);
elseif pool.NumWorkers ~= numWorkers
    delete(pool);
    parpool('local', numWorkers);
end

%% Training Options
trainOpts = rlTrainingOptions( ...
    'MaxEpisodes', 1000, ...
    'MaxStepsPerEpisode', 8000, ...
    'ScoreAveragingWindowLength', 10, ...
    'StopTrainingCriteria', 'AverageSteps', ... %AverageSteps, AverageReward
    'StopTrainingValue', 500, ...
    'Verbose', true, ...
    'Plots', 'training-progress');

% Parallel environment simulations
trainOpts.UseParallel = "on";

% Asynchronous experience collection
trainOpts.ParallelizationOptions.Mode = "async";

% Don't save simulation data
trainOpts.SimulationStorageType = "none";

%% Start Training
[~] = train(a, env, trainOpts);

%% Save Trained Agent
% Close parallel workers
delete(gcp('nocreate'));

% Unique filename
filename = ['trainedAgent_' ...
    datestr(now, 'yyyymmdd_HHMMSS') '.mat'];

% Save using MAT-file v7.3
a.UseGPUForLearning = "off";
save(filename, 'a', '-v7.3');

fprintf('Agent saved to: %s\n', filename);

disp('Training complete. Agent saved.');
