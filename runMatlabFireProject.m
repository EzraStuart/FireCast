function gui = runMatlabFireProject
    mkdir('msrc/localData')
    addpath(genpath("msrc\"))
    gui = GUI.start();
end

