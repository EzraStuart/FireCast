classdef ConvergenceTest
    methods (Static)
        
        function runCircleTest()
            ic = ConvergenceTest.setUpCircle();
            ConvergenceTest.runSimulations(ic);
        end

        function ic = setUpCircle()
            ic = InitialCondition();
            ic.r0 = 0.5; ic.shape = enumFrontShape.Spark;

            env = Environment();
            env.setWind([0 0]);
            env.fuelStrength = 1;
            ic.setEnvironment(env);
        end

        function runSimulations(ic)
            env = ic.environment;

            dx = [0.05 0.025 0.0125 0.00625];
            band = 0.15;
            accL1 = [];
            accLInf = [];
            for iDx = dx
                env.dx = iDx;
                env.dt = 0.45*iDx;

                disp(['New Fire' newline 'dx: ' num2str(iDx) newline 'dt: ' num2str(env.dt)])
                iFireExact = hypot(env.mesh(:,:,1), env.mesh(:,:,2)) - 1.5;
                
                iFire = LevelSetFire(ic);

                for iTS = 1:(1 / env.dt)
                    iFire.moveFireSurfaceUW();
                end
                env.dt = 1 - iFire.time;
                iFire.moveFireSurfaceUW();

                iTotalError = abs(iFireExact - iFire.fireSurface);
                iErrorInBand = iTotalError(abs(iFireExact) < band);

                iFront = iFire.front;
                iDiff = zeros(size(iFront, 1),1);
                for iR = 1:size(iFront, 1)
                    iNorm = norm(iFront(iR,:));

                    iDiff(iR) = abs(1.5 - iNorm);
                end
                iMean = mean(iErrorInBand); iMax = max(iErrorInBand);

                disp(['Mean Diff: ' num2str(iMean)])
                disp(['Max Diff: ' num2str(iMax)])
                disp(['Min Diff: ' num2str(min(iErrorInBand))])
                disp(newline)

                if ~isempty(accLInf)
                    disp(['Order of accuracy L1: ' num2str(log2(accL1 / iMean))])
                    disp(['Order of accuracy LInf: ' num2str(log2(accLInf / iMax))])
                end
                accL1 = iMean; accLInf = iMax;
                disp([newline newline])

                % Fire.showFront(iFire, 'on');
            end
        end
    end
end