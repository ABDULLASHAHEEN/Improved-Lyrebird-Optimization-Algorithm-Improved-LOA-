
% Lyrebird Optimization Algorithm (LOA) for solving Weight Minimization of
% a Speed Reducer as a Mechanical Engineering Problem

function LOA_WeightFunction()
    % Parameters
    numBirds = 50; % Population size (number of lyrebirds)
    numIterations = 500; % Maximum number of iterations
    dim = 7; % Number of dimensions
    lb = [ 2.6 0.7  17   7.3  7.3  2.9  5]; % Lower bound of search space
    ub = [ 3.6 0.8   28  8.3  8.3  3.9  5.5]; % Upper bound of search space

    % Initialize population
    X = lb.*ones(numBirds,1) + rand(numBirds, dim).*(ub.*ones(numBirds,1) - lb.*ones(numBirds,1)); % Random initial positions
    for ii=1:numBirds
    fitness(ii) = WeightFunction(X(ii,:)); % Evaluate initial fitness
    end
    % Identify the best bird
    [bestFitness, bestIndex] = min(fitness);
    bestPosition = X(bestIndex, :);

    % Main loop
    for t = 1:numIterations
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
            else % Phase 2: Hiding (Exploitation)
                r2 = rand(1, dim);
                X_new = X(i, :) + (1 - 2 * r2) .* ((ub - lb) / t);
            end

            % Enforce boundaries
            X_new = max(min(X_new, ub), lb);

            % Evaluate new fitness
            newFitness = WeightFunction(X_new);

            % Update position if fitness improves
            if newFitness < fitness(i)
                X(i, :) = X_new;
                fitness(i) = newFitness;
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

