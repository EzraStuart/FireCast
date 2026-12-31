function gui = runMatlabFireProject
    mkdir(['msrc' filesep 'localData'])
    addpath(genpath('msrc'))
    gui = GUI.start();
end

