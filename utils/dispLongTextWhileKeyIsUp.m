function [keyIsDown, secs, keyCode, deltaSecs] = dispLongTextWhileKeyIsUp(window, text, boundaryBox)
keyIsDown = 0;
while ~keyIsDown
  % Calculate font size based on text width
  DrawFormattedText(window, text, 'center', 'center', [1 1 1], ...
      80, [], [], [], [], boundaryBox);

  Screen('Flip', window);
  [keyIsDown, secs, keyCode, deltaSecs] = KbCheck(); % check for key press
end

end