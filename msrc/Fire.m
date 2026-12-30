classdef (Abstract) Fire < handle
    properties (Dependent) % dependent on the environment
        dx
        dt
        xWind
        yWind
        fuelStrength
        r0
    end
    properties
        type             enumFireType
        spatialScheme    enumSpatialScheme
        environment      Environment
        initialCondition InitialCondition
        spreadModel=enumSpreadModel.entropyCondition
    end
    properties
        xFront = [];
        yFront = [];
        time = 0;

        UI
    end
    properties (Dependent)
        front
    end
    methods (Abstract)
        reset(this)        % set type + whatever state the scheme marches
        changeFront(this)  % advance the front by one dt
    end
    methods
        function this = Fire(initialCondition)
            % the IC owns the environment; Fire just reads it
            arguments
                initialCondition InitialCondition {mustBeNonempty}
            end
            if isempty(initialCondition.environment)
                error('Fire:noEnvironment', ...
                    'InitialCondition needs an Environment (InitialCondition.setEnvironment).');
            end
            this.initialCondition = initialCondition;
            this.environment = initialCondition.environment;
            this.spatialScheme = this.initialCondition.spatialScheme;
            % this.spreadModel = this.initialCondition.spreadModel;
            this.reset();
        end

        function dx = get.dx(this)
            dx = this.environment.dx;
        end
        function dt = get.dt(this)
            dt = this.environment.dt;
        end
        function xWind = get.xWind(this)
            xWind = this.environment.xWind;
        end
        function yWind = get.yWind(this)
            yWind = this.environment.yWind;
        end
        function f = get.fuelStrength(this)
            f = this.environment.fuelStrength;
        end
        function r0 = get.r0(this)
            r0 = this.initialCondition.r0;
        end

        function frontLine = get.front(this)
           frontLine = [this.xFront this.yFront];
        end

        function [cfl, msg] = getCFLCondition(this)
            
        end
    end
    methods (Static)
        function fire = initiate(type, ic)
            if ~isa(type, 'enumFireType')
                type = enumFireType.(type);
            end
            switch type
                case enumFireType.levelSet
                    fire = LevelSetFire(ic);
                case enumFireType.marker
                    fire = MarkerFire(ic);
                otherwise
                    error('Unknown Fire type')
            end
        end

        function fire = animate(numSteps, fire)
            % march any concrete Fire, drawing as it goes
            Fire.showFront(fire, 'on');
            pause(0.05)
            for iT = 0:numSteps
                fire.changeFront();
                Fire.showFront(fire, 'on');
                pause(0.01)
            end
        end

        function showFront(fire, visible)
            if isempty(fire.UI)
                d = [fire.environment.X fire.environment.Y];

                fire.UI.fig = uifigure(Visible='off');
                fire.UI.ax  = axes(fire.UI.fig);
                fire.UI.ax.Color =   [0.00 0.27 0.13];
                hold(fire.UI.ax, 'on');

                xlim(fire.UI.ax, d(1:2));
                ylim(fire.UI.ax, d(3:4));
                daspect(fire.UI.ax, [1 1 1]);      % equal scaling without changing the limits
                grid(fire.UI.ax, 'on');
                fire.UI.ax.XLimMode = 'manual';
                fire.UI.ax.YLimMode = 'manual';

                fire.UI.line = plot(fire.UI.ax, NaN, NaN, ...
                    'LineWidth', 3, ...
                    'Color', [1 0.5 0]);
            end
            set(fire.UI.fig, 'Visible', visible)

            if strcmp(visible, 'on')
                set(fire.UI.line, 'XData', [fire.xFront; fire.xFront(1)], ...
                    'YData', [fire.yFront; fire.yFront(1)]);
                title(fire.UI.ax, sprintf('t = %.2f', fire.time));
                drawnow limitrate;
            end
        end

    end
end
