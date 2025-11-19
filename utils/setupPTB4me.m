function [window, ifi, boundaryBox] = setupPTB4me(init_font_size)

% Check if the system is learning on PTB-3
AssertOpenGL;

%% Setup Screen
% Here we call some default settings for setting up Psychtoolbox
PsychDefaultSetup(2);

% Get the screen numbers
screens = Screen('Screens');

% Select the external screen if it is present, else revert to the native
% screen
screenNumber = max(screens);

% Define black, white and grey
black = BlackIndex(screenNumber);
white = WhiteIndex(screenNumber);
grey = white / 2;

% Open an on screen window and color it grey
[window, windowRect] = PsychImaging('OpenWindow', screenNumber, grey);

% Query the frame duration
ifi = Screen('GetFlipInterval', window);

% Set the text size
Screen('TextSize', window, init_font_size);

% Find text wrap boundary
text_margin = 0.1 * windowRect(3); % 80% of the screen width
text_boundaryLeft = text_margin;
text_boundaryRight = windowRect(3)-text_margin;
boundaryBox = [text_boundaryLeft, windowRect(2), text_boundaryRight, windowRect(4)];

% Ignore keyboard input except for subject response
ListenChar(2);
end