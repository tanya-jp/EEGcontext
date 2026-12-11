function rating = getRating(window, questionText, boundaryBox)
% Show a 1–9 rating scale and return the chosen number

    % Clear screen
    Screen('FillRect', window, 0);
    
    % Draw question near top
    DrawFormattedText(window, questionText, 'center', boundaryBox(4)*0.25, [1 1 1], ...
        [], [], [], [], [], boundaryBox);

    % Scale text (centered)
    scaleNumbers = '1   2   3   4   5   6   7   8   9';
    DrawFormattedText(window, scaleNumbers, 'center', 'center', [1 1 1], ...
        [], [], [], [], [], boundaryBox);

    % Optional anchors
    DrawFormattedText(window, 'Not at all', boundaryBox(1)+50, 'center', [1 1 1]);
    DrawFormattedText(window, 'Extremely', boundaryBox(3)-250, 'center', [1 1 1]);

    Screen('Flip', window);

    % Wait for all keys up first
    KbReleaseWait;

    % Accept keys 1–9
    validKeys = KbName({'1!','2@','3#','4$','5%','6^','7&','8*','9('});
    rating = NaN;

    while isnan(rating)
        [keyIsDown, ~, keyCode] = KbCheck;
        if keyIsDown
            idx = find(keyCode(validKeys), 1);
            if ~isempty(idx)
                rating = idx;   % 1..9
            end
            KbReleaseWait;      % wait until key is released
        end
    end

    % Optionally clear screen after choice
    Screen('FillRect', window, 0);
    Screen('Flip', window);
end
