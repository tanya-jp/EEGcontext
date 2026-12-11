
sca; close all; clear all;

% Set this value to 1, 2, or 3 based on which stimulus set is being used
which_set = 1;  

% If you need to restart the experiment midway, set starting_stim to the
% index of the stimulus you want to begin with; 1 to start from the
% beginning
starting_stim = 1;


addpath(fullfile(fileparts(mfilename('fullpath')), 'utils'));
%% Init setup with TDTRP

addpath(fullfile(fileparts(mfilename('fullpath')), 'ActiveXExamples', 'Matlab'));
circuit = fullfile(fileparts(mfilename('fullpath')), 'playSound_dynamic_extended.rcx');
TDT = setupTDT(circuit);
Fs_tdt = round(TDT.FS);
npts = TDT.RP.GetTagSize('wav_data_left');

%% Variables
% Build paths from this script's location, so it works whatever MATLAB's
% current folder is.
codedir = fileparts(mfilename('fullpath'));
stimroot = fullfile(codedir, '..', 'stimulus');

stimNames_path = fullfile(codedir, 'stimNames.csv');
stimFileNames = table2array(rows2vars(...
  readtable(stimNames_path, 'Delimiter', ','),...
  'VariableNamesSource', 'textName'));
stimfiles = stimFileNames(:,which_set+1);

% Ask for the subject ID until it matches a folder in ../stimulus/
% (a numeric ID like 1 is also tried zero-padded, i.e. 01)
while true
    subjid = strtrim(input("ID of the subject?: ", "s"));
    if ~isnan(str2double(subjid)) && ~isfolder(fullfile(stimroot, subjid))
        subjid = sprintf('%02d', str2double(subjid));
    end
    if isfolder(fullfile(stimroot, subjid))
        break
    end
    avail = dir(stimroot);
    avail = {avail([avail.isdir] & ~startsWith({avail.name}, '.')).name};
    fprintf('No folder "%s" in %s\nAvailable IDs: %s\n', ...
        subjid, stimroot, strjoin(avail, ', '));
end
stimdir = fullfile(stimroot, subjid);

% Check every stimulus of this set exists BEFORE the screen opens
stimpaths = fullfile(stimdir, strcat(stimfiles, '.wav'));
missing = stimpaths(~cellfun(@isfile, stimpaths));
if ~isempty(missing)
    error('Missing stimulus file(s):\n  %s', strjoin(missing, '\n  '));
end
fprintf('Subject %s, set %d: all %d stimulus files found.\n', ...
    subjid, which_set, numel(stimpaths));

%savedir = '../data/test/';
%stimtargets = stimFileNames(:,which_set + 3);

%savefile = ['subj' subjid '_.mat'];
%savepath = [savedir savefile];


instructionText_path = fullfile(codedir, 'instructions.csv');
instructionTexts = rows2vars(...
  readtable(instructionText_path, 'Delimiter', ','),...
  'VariableNamesSource', 'textName');


questionText_path = fullfile(codedir, 'questions.csv');
questionTexts = rows2vars(...
  readtable(questionText_path, 'Delimiter', ','),...
  'VariableNamesSource', 'textName');

ratingQuestionText_path = fullfile(codedir, 'ratingQuestions.csv');
ratingQuestionTexts = rows2vars(...
  readtable(ratingQuestionText_path, 'Delimiter', ','),...
  'VariableNamesSource', 'textName');

%% Audio and visual variable
Fs_orig = 44100;
n_chan = 2;


% Define initial font size and maximum text width for Screen
font_size = 40;



%% Setup PTB
try 

Screen('Preference', 'SkipSyncTests', 1);
[window, ifi, boundaryBox] = setupPTB4me(font_size);
%Priority(MaxPriority(window));


%% EXPERIMENT STARTS HERE %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Give instructions at the beginning of experiment
textInstruction = 'Welcome';
dispLongTextWhileKeyIsUp(window, textInstruction, boundaryBox);

WaitSecs(1);


for i = 1:3
    instruct_i = ['instruct_',num2str(i)];
    textInstruction = instructionTexts.(instruct_i){1};
    dispLongTextWhileKeyIsUp(window, eval(textInstruction) , boundaryBox);
    WaitSecs(0.5);
end

trial_i = ['trial_c',num2str(which_set)];
trialInstruct = instructionTexts.(trial_i){1};
dispLongTextWhileKeyIsUp(window, eval(trialInstruct) , boundaryBox);
WaitSecs(0.5);
    

n_trial = length(stimfiles);
responses = struct;
for i_trial = starting_stim:n_trial
%% Record condition and information

    stimfile = stimfiles{i_trial};
    %stimtarget = stimtargets{i_trial};
    stimpath = stimpaths{i_trial};
    
    dispLongTextWhileKeyIsUp(window, ['Press any key to begin Sound ',num2str(i_trial)], boundaryBox);
    
    
    %% Buffer sound
    % Fill the audio playback buffer with the audio data 'wavedata':
    [wav_orig, Fs_orig] = audioread(stimpath);
    aInfo = audioinfo(stimpath);
    wavLenSec = aInfo.Duration;
    
    tStart = GetSecs;
    

    TDT.load(circuit);
    TDT.run;

    time2wait = 3;
    tEnd = GetSecs;
    if tEnd-tStart > time2wait
        WaitSecs(time2wait-(tEnd-tStart));
    end
    
    DrawFormattedText(window, '+' , 'center', 'center', [1 1 1], ...
      [], [], [], [], [], boundaryBox);

    Screen('Flip', window);

    loadLongSoundToTDT(TDT,wav_orig,Fs_orig,Fs_tdt,window,boundaryBox,which_set);

    for i = 1:2   
      textQuestion = [questionTexts.(stimfile){i}];
      disp(textQuestion);  
      [keyIsDown, secs, keyCode, deltaSecs] = dispLongTextWhileKeyIsUp(window, textQuestion , boundaryBox);
      WaitSecs(2);
    end

    for i = 1:2
      ratingQuestion_i = ['q_',num2str(i)];
      textRatingQuestion = ratingQuestionTexts.(ratingQuestion_i){1};

      rating = getRating(window, textRatingQuestion, boundaryBox);

      % store response 
      responses.rating_trial(i_trial, i) = rating;
      % dispLongTextWhileKeyIsUp(window, eval(textRatingQuestion) , boundaryBox);
      % WaitSecs(0.5);
    end

    TDT.halt;
    
end

if which_set == 3
    ratingInstruct = instructionTexts.('rating'){1};
    dispLongTextWhileKeyIsUp(window, eval(ratingInstruct) , boundaryBox);
    WaitSecs(0.5);
    for i = 3:4
      ratingQuestion_i = ['q_',num2str(i)];
      textRatingQuestion = ratingQuestionTexts.(ratingQuestion_i){1};
      % dispLongTextWhileKeyIsUp(window, eval(textRatingQuestion) , boundaryBox);
      % WaitSecs(0.5);

      rating = getRating(window, textRatingQuestion, boundaryBox);

      % store response 
      responses.rating_trial(i_trial, i) = rating;
    end
end

%% Save ratings a csv file

% Number of trials
n_trial = length(stimfiles);

% Column 1: set number (same for all trials this run)
setnumber_col = repmat(which_set, n_trial, 1);

% Column 2: stimulus name (use the existing cell array)
stimuli_name_col = stimfiles;   % stimfiles is already a cell array of strings/chars

% Columns 3–6: q1–q4 answers from responses.rating_trial
q1_ans = responses.rating_trial(:, 1);
q2_ans = responses.rating_trial(:, 2);

if size(responses.rating_trial, 2) >= 3
    q3_ans = responses.rating_trial(:, 3);
else
    q3_ans = NaN(n_trial, 1);
end

if size(responses.rating_trial, 2) >= 4
    q4_ans = responses.rating_trial(:, 4);
else
    q4_ans = NaN(n_trial, 1);
end

% Build table
T = table(setnumber_col, stimuli_name_col, q1_ans, q2_ans, q3_ans, q4_ans, ...
    'VariableNames', {'setnumber','stimuli_name','q1_ans','q2_ans','q3_ans','q4_ans'});

outfile = fullfile(codedir, 'ratingFeedback.csv');

% Check if file exists (use exist for compatibility)
file_exists = exist(outfile, 'file') == 2;

if ~file_exists
    % First time: create file with header using writetable
    writetable(T, outfile);
else
    % Append rows manually using fprintf
    fid = fopen(outfile, 'a');   % 'a' = append
    if fid == -1
        error('Could not open %s for appending.', outfile);
    end

    % Append each row: setnumber,stimuli_name,q1,q2,q3,q4
    for r = 1:height(T)
        fprintf(fid, '%d,%s,%g,%g,%g,%g\n', ...
            T.setnumber(r), ...
            T.stimuli_name{r}, ...   % cell -> char
            T.q1_ans(r), ...
            T.q2_ans(r), ...
            T.q3_ans(r), ...
            T.q4_ans(r));
    end

    fclose(fid);
end


  
%% End experiment
sca; close all;
%% Don't ignore keyboard input except for subject response
ListenChar(0);
%% Lower priority
Priority(0);
catch

    %% Clean up
psychrethrow(psychlasterror);
sca; close all;
ListenChar(0);
end
