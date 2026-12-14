classdef InitialCondition < handle
    properties
        shape enumFrontShape = enumFrontShape.Spark
        fireType enumFireType = enumFireType.levelSet
        spatialScheme enumSpatialScheme = enumSpatialScheme.upWind

        r0       double = 0.1       % spark radius
        centre   double = [0 0]
        nMarkers double = 400      % front resolution (count, not a spacing)

        environment Environment
    end

    methods
        function this = InitialCondition(varargin)
            for iArg = 1:2:numel(varargin)
                this.(varargin{iArg}) = varargin{iArg+1};
            end
        end

        function setEnvironment(this, environment)
            this.environment = environment;
        end

        function [xFront, yFront, s] = getFront(this)
            s = false;
            switch this.fireType
                case enumFireType.marker
                    [xFront, yFront] = this.getMarkerFront();
                case enumFireType.levelSet
                    [~, xFront, yFront] = this.getFireSurface();
            end
        end

        function [xFront, yFront] = getMarkerFront(this)
            switch this.shape
                case enumFrontShape.Spark
                    s = linspace(-pi, pi, this.nMarkers + 1);  s(end) = [];
                    xFront = this.centre(1) + this.r0 * cos(s)';
                    yFront = this.centre(2) + this.r0 * sin(s)';

                otherwise
                    error('InitialCondition:notImplemented', ...
                        'front not implemented for %s.', string(this.shape));
            end
        end

        function [fireSurface, xFront, yFront] = getFireSurface(this)
            switch this.shape
                case enumFrontShape.Spark
                    mesh = this.environment.mesh;
                    xMesh = mesh(:,:,1); yMesh = mesh(:,:,2);
                    
                    fireSurface = xMesh.^2 + yMesh.^2 - this.r0^2;
                otherwise
                    error('InitialCondition:notImplemented', ...
                        'level set not implemented for %s.', string(this.shape));
            end

            if nargout > 1
                contourMat = contourc(this.environment.x, this.environment.y, fireSurface,[0 0]);

            if isempty(contourMat)
                error('No more fire!!')
            end
                xFront = contourMat(1,2:end)';
                yFront = contourMat(2,2:end)';
            end
        end
    end
    methods (Static)

        function ic = plotFromGUI(gui)
            ic = InitialCondition.fromGUI(gui);
            gui.out(sprintf('Initial condition: %s, r0 = %g, dx = %g', ...
                string(ic.shape), ic.r0, ic.environment.dx));

            front = ic.getFront();
            PlotFire.show(ic, gui.ax_)
        end
    end
end
