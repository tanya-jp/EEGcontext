function [blocks_randomized, stimfiles_randomized] = ...
  randomizeBlockFiles(blocks, stimfiles, stimtype, rngseed)
%% Randomize stimulus file names based on the stimulus type
blocks_elem = [blocks{:}];
blocks_elem = [blocks_elem{:}];
n_block = length(blocks_elem);
n_trial = length(stimfiles)*2;
n_trialperblock = n_trial/n_block;

rng(rngseed);
blockorder = randperm(length(blocks));
blocks_randomized = [blocks{blockorder}];
blocks_randomized = [blocks_randomized{:}];

rng(rngseed+1);
if round(rand(1))
  blocks_randomized = strrep(blocks_randomized, 'left', 'tmp');
  blocks_randomized = strrep(blocks_randomized, 'right', 'left');
  blocks_randomized = strrep(blocks_randomized, 'tmp', 'right');
end

% get the both or not index
isBoth = cellfun(@(x) strcmp(x, 'both'), blocks_randomized, 'UniformOutput',false);
isBoth = repelem([isBoth{:}], n_trialperblock);  

if stimtype=="s"
  stimfiles_randomized_both = stimfiles(randperm(length(stimfiles)));
  stimfiles_randomized_nonboth = stimfiles(randperm(length(stimfiles)))

  while all([stimfiles_randomized_both{:}] == [stimfiles_randomized_nonboth{:}]) 
    % not same with _both
    stimfiles_randomized_nonboth = stimfiles(randperm(length(stimfiles)));
  end

elseif stimtype=="m"

  stimfiles_randomized_both = stimfiles(randperm(length(stimfiles)));
  while true % no consecutive music seeds
    stimfiles_randomized_both = stimfiles(randperm(length(stimfiles)));
    stimfiles_split = split(stimfiles_randomized_both, {'_', '.'});
    if all(diff(cellfun(@(x) str2num(x), stimfiles_split(:, 1))))
      break
    end
  end

  while true % no consecutive music seeds and not same with _both
    stimfiles_randomized_nonboth = stimfiles(randperm(length(stimfiles)));
    stimfiles_split = split(stimfiles_randomized_nonboth, {'_', '.'});
    if all(diff(cellfun(@(x) str2num(x), stimfiles_split(:, 1)))) & ...
        ~all([stimfiles_randomized_both{:}] == [stimfiles_randomized_nonboth{:}])
      break
    end
  end
end

stimfiles_randomized = cell(1, n_trial);
stimfiles_randomized(isBoth) = stimfiles_randomized_both;
stimfiles_randomized(~isBoth) = stimfiles_randomized_nonboth;

end