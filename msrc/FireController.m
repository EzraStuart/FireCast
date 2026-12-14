classdef FireController
    properties
        UI GUI
    end

    methods
        function this = FireController(gui)
            this.UI = gui;
        end
    end
    methods (Static)
        function [s, msg] = handleAction(action, gui)
            s = false; msg = '';
            try
                switch action
                    case enumActionType.plotInitialCondition
                        FireController.plotInitialCondition(gui);
                    case enumActionType.runFire
                        FireController.runFire(gui);
                    case enumActionType.plotFireSimulation
                        FireController.plotFireSimulation(gui);
                end
            catch ME
                msg = ME.message;
                % gui.out(ME.stack)
                gui.out(['Error: ' ME.message]);
                rethrow(ME)
            end
            s = true;
        end
        function plotInitialCondition(gui)
                % Make intial condition from gui fields
                inp = gui.getInputs();
                ic = FireController.makeInitialCondition(inp);

                % stdOut
                gui.outInitialCondition(ic)

                % Pass to plotData
                PlotFire.show(ic, gui.ax_);
        end
        
        function runFire(gui)
            gui.out('Starting Fire Simulation...')
            ic = FireController.makeInitialCondition(gui); 
            gui.outInitialCondition(ic);

            fire = Fire.initiate(gui.inputs.fireType.Value, ic);
            
            T = gui.inputs.T.Value; nSteps = T / ic.environment.dt;
            xFronts = cell(nSteps, 1); yFronts = xFronts; times = nan(nSteps, 1);
            for iTS = 1:nSteps
                fire.changeFront
                xFronts{iTS} = fire.xFront; yFronts{iTS} = fire.yFront;
                times(iTS) = fire.time;
            end

            if times(end) < T
                dt = ic.environment.dt;
                ic.environment.dt = T - fire.time;
                fire.changeFront
                xFronts =[xFronts; {fire.xFront}]; 
                yFronts = [yFronts; {fire.yFront}];
                times(end + 1) = T;
                ic.environment.dt = dt;
            end
            s.xFronts = xFronts; s.yFronts = yFronts; s.times = times; s.initialCondition = ic;
            
            name = inputdlg('Enter name to save simualtion set', 'Sims Name');
            if isempty(name)
                return
            end
            save(['msrc/localData/' name{1}], 's','-mat');
        end

        function plotFireSimulation(gui)
            name = gui.getSimName();
            s = load(name, '-mat');
            s = s.s;
            
            ic = s.initialCondition;
            gui.setInputsToIC(ic);

            PlotFire.show(ic, gui.ax_);

            for iT = 1:numel(s.times)
                PlotFire.show({s.xFronts{iT} s.yFronts{iT} s.times(iT)}, gui.ax_)
                pause(ic.environment.dt)
            end
        end

        function ic = makeInitialCondition(inp)
            if isa(inp, 'GUI')
                inp = inp.getInputs();
            end

            env = FireController.makeEnvironment(inp);
            ic = InitialCondition(shape = inp.frontShape, ...
                fireType = inp.fireType, spatialScheme = inp.spatialScheme);
            ic.setEnvironment(env);
        end

        function env = makeEnvironment(inp)
            if isa(inp, 'GUI')
                inp = inp.getInputs();
            end
            env = Environment.fromStruct(inp);
        end

        function doSimulation(fire)

        end

        function fireList = getSavedFires()
            path = mfilename('fullpath');
            localFires = getFires('local');
            shareFires = getFires('share');

            fireList = [localFires shareFires];
            function fires = getFires(where)
                fullDir = dir([path filesep '..' filesep where 'Data']);
                fires = {fullDir(~[fullDir.isdir]).name};
            end
        end
    end
end