classdef PlotFire < handle
    methods (Static)
        function show(inp, ax)
            d = [inp.environment.X inp.environment.Y];
            if isa(inp, 'InitialCondition')
                xlim(ax, d(1:2));
                ylim(ax, d(3:4));
                
                daspect(ax, [1 1 1]);      % equal scaling without changing the limits
                grid(ax, 'on');
                
                ax.XLimMode = 'manual';
                ax.YLimMode = 'manual';

                [xFront, yFront] = inp.getFront();
                set(ax.Children, 'XData', [xFront; xFront(1)], ...
                    'YData', [yFront; yFront(1)]);
                title(ax, sprintf('t = %.2f', 0));
                drawnow limitrate;
                

            elseif isa(inp, 'Fire')
                for iF = 1:numel(Fire)
                    pause(iFire.dt)
                    iFire = inp(iF);

                    set(iFire.UI.fireView, 'XData', [iFire(iF).xFront; iFire(iF).xFront(1)], ...
                    'YData', [iFire.yFront; iFire.yFront(1)]);
                    title(iFire.UI.ax, sprintf('t = %.2f', iFire.time));
                end
                
            end
        end
    end
end