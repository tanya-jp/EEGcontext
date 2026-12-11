% One-channel continuous play example using a serial buffer
% This program writes to the buffer once it has cyled halfway through
% (double-buffering)

close all; clear all; clc;

TDT = TDTRP('C:\TDT\ActiveX\ActXExamples\RP_files\Continuous_Play.rcx', 'RZ6');

% size of the entire serial buffer
npts = TDT.RP.GetTagSize('datain');  

% serial buffer will be divided into two buffers A & B
bufpts = npts/2; 

% create one 5-second chirp
duration = 5;
t = 0:1/TDT.FS:5;
s1 = chirp(t, 1000, 5, 10000);

% load up entire buffer with segments A and B
TDT.write('datain', s1(1:npts));
index = npts+1;

% start playing
TDT.trg(1);
curindex = TDT.read('index');
disp(['Current buffer index: ' num2str(curindex)]);

% main looping section
sz = length(s1);
while index < sz

    % wait until done playing A
    while(curindex < bufpts)
        curindex = TDT.read('index');
        pause(.05);
    end

    % load the next signal segment
    top = min(index+bufpts, sz);
    TDT.write('datain', s1(index:top));
    index = top;

    % checks to see if the data transfer rate is fast enough
    curindex = TDT.read('index');
    disp(['Current buffer index: ' num2str(curindex)]);
    if(curindex < bufpts)
        warning('Transfer rate is too slow');
    end

    % wait until start playing A 
    while(curindex > bufpts)
        curindex = TDT.read('index');
        pause(.05);
    end

    % load segment B
    top = min(index+bufpts, sz);
    TDT.write('datain', s1(index:top), 'OFFSET', bufpts);
    index = top;

    % make sure we're still playing A 
    curindex = TDT.read('index');
    disp(['Current index: ' num2str(curindex)]);
    if(curindex > bufpts)
        warning('Transfer rate too slow');
    end

end

% stop playing
TDT.trg(2);
TDT.halt;