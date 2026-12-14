classdef MarkerFire < Fire
    properties
        normalVector = [];
    end

    methods
        function this = MarkerFire(environment, initialCondition)
            % Fire() uses the defaults; pass either object to override.
            if nargin < 1, environment = []; end
            if nargin < 2, initialCondition = []; end
            this = this@Fire(environment, initialCondition);
        end

        function reset(this)
            this.type = enumFireType.marker;
            [this.xFront, this.yFront] = this.initialCondition.getMarkerFront();
            this.normalVector = [];
            this.time = 0;
        end

        function changeFront(this, dt)
           if nargin < 2
               dt = this.dt;
           end
           fFront = this.front;
           this.setNormalVector();

           % Wind Movement = (wind dot normal ) * normal
           windMovX = this.xWind .* this.normalVector(:,1);
           windMovY = this.yWind .* this.normalVector(:,2);

           windMovement = (windMovX + windMovY) .* this.normalVector;
           fuelMovement =  this.fuelStrength .* this.normalVector;

           frontMovement = windMovement + fuelMovement;

           frontMovement(sum(frontMovement .* this.normalVector, 2) < 0, :) = 0;
           fFront = fFront + dt * frontMovement;

           [this.xFront, this.yFront] = deal(fFront(:,1),fFront(:,2));
           this.time = this.time + dt;
        end

        function normal = setNormalVector(this)
            % Is there some clever recusrisive way to go through rest of
            % taylor expansion ?
            deriv_XbyS = circshift(this.xFront, -1) - circshift(this.xFront, 1);
            deriv_YbyS = circshift(this.yFront, -1) - circshift(this.yFront, 1);

            scale = 1 ./ (deriv_XbyS.^2 +deriv_YbyS.^2).^(1/2);
            this.normalVector = scale .* [deriv_YbyS, -deriv_XbyS]; normal = this.normalVector;
        end
    end
    methods (Static)
        function fire = simulate(numSteps, fire)
            if nargin < 1
                numSteps = 200;
            end
            if nargin < 2
                fire = MarkerFire();
            end
            fire = Fire.animate(numSteps, fire);
        end

        function demonstrateInstability()
            % Marker spacing on the spark is r0 * ds, NOT ds: radius and
            % parametric step are not interchangeable (as I originally
            % assumed by using one parameter for both).
            ic = InitialCondition(r0 = 1e-6, nMarkers = 1e6);
            ds = 2*pi / ic.nMarkers;

            disp('distance = angle * radius')
            disp(['distance = ds * r0 = ' num2str(ds) ' * ' num2str(ic.r0)])
            disp(['distance = ' num2str(ds * ic.r0) '   (eps = ' num2str(eps) ')'])

            % The normals survive even this spacing: on an exact circle the
            % sin(ds) factor cancels in the normalisation, so the central
            % difference returns the radial direction for any ds. What this
            % scheme actually lacks is marker redistribution - spacing only
            % bites once markers drift together off a circle.
        end
    end
end
