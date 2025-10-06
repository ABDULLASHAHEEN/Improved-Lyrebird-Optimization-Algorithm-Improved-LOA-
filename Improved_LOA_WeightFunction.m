
%--------------------------------------------------------------------------------------------------------------------------------------------------------
% Main Paper
% A. Khaled, M. Gafar, S. Sarhan, A. M. Shaheen, and A. S. Alwakeel, 
% “A lyrebird optimizer with mimicry and territory protection mechanisms for spectrum sharing MIMO system with intelligent reflecting surface,”
% Results in Engineering, vol. 26, p. 105519, Jun. 2025, doi: 10.1016/j.rineng.2025.105519.
%--------------------------------------------------------------------------------------------------------------------------------------------------------

% Improved_Lyrebird Optimization Algorithm (LOA) for solving Weight Minimization of
% a Speed Reducer as a Mechanical Engineering Problem

function LOA_WeightFunction()
    % Parameters
    numBirds = 50; % Population size (number of lyrebirds)
    numIterations = 500; % Maximum number of iterations
    dim = 7; % Number of dimensions
    lb = [ 2.6 0.7  17   7.3  7.3  2.9  5]; % Lower bound of search space
    ub = [ 3.6 0.8   28  8.3  8.3  3.9  5.5]; % Upper bound of search space

    P_m = 0.2; % Probability of memory-based search (Mimicry)
    gamma = 0.1; % Repulsion coefficient for Territory Protection   
  
    % Initialize population
    X = lb.*ones(numBirds,1) + rand(numBirds, dim).*(ub.*ones(numBirds,1) - lb.*ones(numBirds,1)); % Random initial positions
    for ii=1:numBirds
    fitness(ii) = WeightFunction(X(ii,:)); % Evaluate initial fitness
    end
    memory = X; % Initialize memory for mimicry

    % Identify the best bird
    [bestFitness, bestIndex] = min(fitness);
    bestPosition = X(bestIndex, :);

    % Main loop
    for t = 1:numIterations
        D_max = max(pdist(X)); % Compute maximum observed distance

        for i = 1:numBirds
            rp = rand(); % Random number to decide phase

            if rp <= 0.5 % Phase 1: Escaping (Exploration)
                % Identify safe areas (better positions)
                safeAreas = X(fitness < fitness(i), :);

                if ~isempty(safeAreas) % Ensure there are better positions
                    safeArea = safeAreas(randi(size(safeAreas, 1)), :);
                    r1 = rand(1, dim);
                    I = randi([1, 2], 1, dim);
                    X_new = X(i, :) + r1 .* (safeArea - I .* X(i, :));
                else
                    X_new = X(i, :); % No update if no safe areas
                end
                if rand() <= P_m*t/numIterations % Mimicry Mechanism (Memory-Based Search)
                M_r1 = memory(randi(numBirds), :);
                M_r2 = memory(randi(numBirds), :);
%                 if rand<It/MaxIt
                X_new = bestPosition+ rand(1,dim).* (M_r1-X(i, :));
%             else
%                 X_new = X(ii, :) + rand(1,dim).*(M_r1-X(ii, :));
%             end
        end
            else % Phase 2: Hiding (Exploitation)
                r2 = rand(1, dim);
                X_new = X(i, :) + (1 - 2 * r2) .* ((ub - lb) / t);
                D_i = mean(pdist2(X(ii, :), X)); % Compute crowding index
                if D_i < gamma*D_max   % Territory Protection (Diversity Maintenance)
                X_j = X(randi(numBirds), :);
%                X_new = X(ii, :) +  rand(1,dim).*(X(ii, :) - X_j);
                 X_new = bestPosition + gamma * rand(1,dim).*(X(i, :) - X_j);
%               X_new = X(ii, :) + gamma *rand(1,dim).* (X(ii, :) - X_j);
                end 
            end

            % Enforce boundaries
            X_new = max(min(X_new, ub), lb);

            % Evaluate new fitness
            newFitness = WeightFunction(X_new);

            % Update position if fitness improves
            if newFitness < fitness(i)
                X(i, :) = X_new;
                fitness(i) = newFitness;
                memory(i, :) = X_new; % Update memory
            end
        end

        % Update the best position and fitness
        [currentBestFitness, bestIndex] = min(fitness);
        if currentBestFitness < bestFitness
            bestFitness = currentBestFitness;
            bestPosition = X(bestIndex, :);
        end

        % Display progress
        fprintf('Iteration %d: Best Fitness = %.6f\n', t, bestFitness);
    end

    % Final result
    fprintf('Optimal solution found:\n');
    disp(bestPosition);
    fprintf('Minimum fitness value: %.6f\n', bestFitness);
end

