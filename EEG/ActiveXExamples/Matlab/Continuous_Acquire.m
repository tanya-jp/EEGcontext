% One-channel continuous acquire example using a serial buffer
% This program writes to the buffer once it has cyled halfway through
% (double-buffering)

close all; clear all; clc;

% filePath - set this to wherever the examples are stored
filePath = 'C:\TDT\ActiveX\ActXExamples\Matlab\';

TDT = TDTRP('C:\TDT\ActiveX\ActXExamples\RP_files\Continuous_Acquire.rcx', 'RZ6');

RUNTIME = 9000; %set runtime value in ms

points = TDT.write('RunTime',RUNTIME);

% size of the entire serial buffer
npts = TDT.read('buffsize');

% serial buffer will be divided into two buffers A & B
bufpts = npts/2; 

filePath = strcat(filePath, 'fnoise.F32');
fnoise = fopen(filePath,'w');
    
% begin acquiring
TDT.trg(1);
curindex = TDT.read('index');
disp(['Current buffer index: ' num2str(curindex)]);

% main looping section
bDone = 0;
while 1

    % wait until done writing A
    while(curindex < bufpts)
        curindex = TDT.read('index');
        pause(.05);
        if TDT.read('stop') == 0 
            bDone = 1;
            startRead = 0;
            nRead = curindex;
            break
        end
    end
    if bDone
        break
    end
    
    % read segment A
    noise = TDT.read('dataout', 'OFFSET', 0, 'SIZE', bufpts);
    disp(['Wrote ' num2str(fwrite(fnoise,noise,'float32')) ' points to file']);

    % checks to see if the data transfer rate is fast enough
    curindex = TDT.read('index');
    disp(['Current buffer index: ' num2str(curindex)]);
    
    if(curindex < bufpts)
        warning('Transfer rate is too slow');
    end

    % wait until start writing A 
    while(curindex > bufpts)
        curindex = TDT.read('index');
        pause(.05);
        if TDT.read('stop') == 0 
            bDone = 1;
            startRead = bufpts;
            nRead = curindex - bufpts;
            break
        end
    end
    
    if bDone
        break
    end
    % read segment B
    noise = TDT.read('dataout', 'OFFSET', bufpts, 'SIZE', bufpts);
    disp(['Wrote ' num2str(fwrite(fnoise,noise,'float32')) ' points to file']);

    % make sure we're still playing A 
    curindex = TDT.read('index');
    disp(['Current index: ' num2str(curindex)]);
    if(curindex > bufpts)
        warning('Transfer rate too slow');
    end
end

noise = TDT.read('dataout', 'OFFSET', startRead, 'SIZE', nRead);
disp(['Final write ' num2str(fwrite(fnoise,noise,'float32')) ' points to file']);
t=(1:nRead)/TDT.FS;
            
fclose(fnoise);

% stop acquiring
TDT.halt();

% plots the last npts data points
plot(t,noise);
axis tight;