function [keyIsDown, secs, keyCode, deltaSecs] = dispTextWhileKeyIsUp(window, text, boundaryBox)
keyIsDown = 0;
while ~keyIsDown
  % Calculate font size based on text width
  DrawFormattedText(window, text, 'center', 'center', [1 1 1], ...
      [], [], [], [], [], boundaryBox);

  Screen('Flip', window);
  [keyIsDown, secs, keyCode, deltaSecs] = KbCheck(); % check for key press
end

end