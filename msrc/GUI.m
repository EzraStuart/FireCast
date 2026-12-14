classdef GUI < handle
    properties
        fig matlab.ui.Figure
        topGrid matlab.ui.container.GridLayout

        % panels, numbered as in addToPanel
        inputPanel matlab.ui.container.Panel        % 2 inputs
        controlPanel matlab.ui.container.GridLayout   % 4 control

        inputGrid matlab.ui.container.GridLayout

        ax_ matlab.ui.control.UIAxes         % 1 view, PlotData draws in here
        fireView
        textOut matlab.ui.control.TextArea       % 3 text output

        inputs  struct = struct()            % input field handles
        controls struct = struct()           % control button handles
    end

    methods
        function this = GUI()
            this.fig = uifigure(Name='FireCast');
        end

        function makeComponents(this)
            this.topGrid = uigridlayout(Parent=this.fig);
            this.topGrid.ColumnWidth={'5x', '3x'};
            this.topGrid.RowHeight={'6x', '2x'};

            this.makeViewPanel()
            this.makeInputsPanel()
            this.makeTextOutput()
            this.makeControlPanel()
        end

        function makeViewPanel(this)
            this.ax_ = uiaxes(Parent=this.topGrid);
            GUI.addToPanel(this.ax_, 1)

            this.ax_.Color = [0.00 0.27 0.13];   % as Fire.showFront
            daspect(this.ax_, [1 1 1]);
            grid(this.ax_, 'on');
            hold(this.ax_, 'on');
            this.fireView = plot(this.ax_, NaN, NaN, ...
                    'LineWidth', 3, ...
                    'Color', [1 0.5 0]);
        end
        function fv = getFireView(this)
            fv = this.ax_.Children;
        end

        function makeInputsPanel(this)
            this.inputPanel = uipanel(Parent=this.topGrid);
            GUI.addToPanel(this.inputPanel, 2)

            this.inputGrid = uigridlayout(this.inputPanel, [10 3]);
            this.inputGrid.ColumnWidth = {'fit', '1x', '1x'};
            this.inputGrid.RowHeight = repmat({'fit'}, 1, 10);

            env = Environment();  % defaults only, not kept
            iL = 1;

            iL = GUI.addLabel(this.inputGrid, 'Fire Type', iL);
            this.inputs.fireType = GUI.addDropDown(...
                this.inputGrid, iL-1, string(enumeration('enumFireType')));

            iL = GUI.addLabel(this.inputGrid, 'Spatial Scheme', iL);
            this.inputs.spatialScheme = GUI.addDropDown(...
                this.inputGrid, iL-1, string(enumeration('enumSpatialScheme')));

            iL = GUI.addLabel(this.inputGrid, 'Front Shape', iL);
            this.inputs.frontShape = GUI.addDropDown(...
                this.inputGrid, iL-1, string(enumeration('enumFrontShape')));

            iL = GUI.addLabel(this.inputGrid, 'dx, dy', iL);
            this.inputs.dx = GUI.addField(this.inputGrid, iL-1, 2, env.dx);
            this.inputs.dy = GUI.addField(this.inputGrid, iL-1, 3, env.dx);

            iL = GUI.addLabel(this.inputGrid, 'dt, T', iL);
            this.inputs.dt = GUI.addField(this.inputGrid, iL-1, 2, env.dt);
            this.inputs.T = GUI.addField(this.inputGrid, iL-1, 3, 10);

            iL = GUI.addLabel(this.inputGrid, 'Area X', iL);
            this.inputs.xMin = GUI.addField(this.inputGrid, iL-1, 2, env.X(1));
            this.inputs.xMax = GUI.addField(this.inputGrid, iL-1, 3, env.X(2));

            iL = GUI.addLabel(this.inputGrid, 'Area Y', iL);
            this.inputs.yMin = GUI.addField(this.inputGrid, iL-1, 2, env.Y(1));
            this.inputs.yMax = GUI.addField(this.inputGrid, iL-1, 3, env.Y(2));

            iL = GUI.addLabel(this.inputGrid, 'Wind x, y', iL);
            this.inputs.xWind = GUI.addField(this.inputGrid, iL-1, 2, env.xWind);
            this.inputs.yWind = GUI.addField(this.inputGrid, iL-1, 3, env.yWind);

            iL = GUI.addLabel(this.inputGrid, '---------------------', iL);

            iL = GUI.addLabel(this.inputGrid, 'Choose Simulation to Load', iL);
            this.inputs.fireToPlot = GUI.addDropDown(this.inputGrid, iL-1,...
                FireController.getSavedFires);
        end

        function makeTextOutput(this)
            this.textOut = uitextarea(Parent=this.topGrid, Editable='off', Value={''});
            GUI.addToPanel(this.textOut, 3)
        end

        function makeControlPanel(this)
            this.controlPanel = uigridlayout(Parent=this.topGrid);
            GUI.addToPanel(this.controlPanel, 4)

            this.controlPanel.ColumnWidth = {'1x'};
            this.controlPanel.RowHeight = {'1x', '1x'};

            this.controls.plotInitialCondition = GUI.addButton(this.controlPanel, 1, ...
                'Plot Initial Condition', @(~,~) this.plotInitialCondition());

            this.controls.runFire = GUI.addButton(this.controlPanel, 2, ...
                'Simulate Fire', @(~,~) this.runFire());

            this.controls.plotFireSim = GUI.addButton(this.controlPanel, 3, ...
                'Plot Chosen Fire Simulation', @(~,~) this.plotFireSimulation());
        end

        function plotInitialCondition(this)
            FireController.handleAction(enumActionType.plotInitialCondition, this);
        end

        function runFire(this)
            FireController.handleAction(enumActionType.runFire, this);
            this.refreshFires();
        end

        function plotFireSimulation(this)
            FireController.handleAction(enumActionType.plotFireSimulation, this);
        end

        function inp = getInputs(this)
            inp.fireType   = enumFireType(this.inputs.fireType.Value);
            inp.frontShape = enumFrontShape(this.inputs.frontShape.Value);
            inp.spatialScheme = enumSpatialScheme(this.inputs.spatialScheme.Value);
            inp.dx = this.inputs.dx.Value;
            inp.dy = this.inputs.dy.Value;
            inp.dt = this.inputs.dt.Value;
            inp.T = this.inputs.T.Value;
            inp.X  = [this.inputs.xMin.Value this.inputs.xMax.Value];
            inp.Y  = [this.inputs.yMin.Value this.inputs.yMax.Value];
            inp.xWind = this.inputs.xWind.Value;
            inp.yWind = this.inputs.yWind.Value;
        end

        function setInputsToIC(this, ic)
            % inverse of getInputs; T not stored on the IC so left alone
            env = ic.environment;

            this.inputs.fireType.Value   = char(string(ic.fireType));
            this.inputs.frontShape.Value = char(string(ic.shape));
            this.inputs.spatialScheme.Value = char(string(ic.spatialScheme));

            this.inputs.dx.Value = env.dx;
            this.inputs.dy.Value = env.dx;   % dy ignored for now, as Environment.fromStruct
            this.inputs.dt.Value = env.dt;

            this.inputs.xMin.Value = env.X(1);
            this.inputs.xMax.Value = env.X(2);
            this.inputs.yMin.Value = env.Y(1);
            this.inputs.yMax.Value = env.Y(2);

            this.inputs.xWind.Value = env.xWind;
            this.inputs.yWind.Value = env.yWind;
        end

        function name = getSimName(this)
            name = this.inputs.fireToPlot.Value;
        end

        function refreshFires(this)
            this.inputs.firesToPlot.Items = FireController.getSavedFires();
        end

        function out(this, msg)
            lines = this.textOut.Value;
            if numel(lines) == 1 && isempty(lines{1})
                lines = {};
            end
            this.textOut.Value = [lines; {char(msg)}];
            scroll(this.textOut, 'bottom');
        end

        function outInitialCondition(this, ic)
            this.out(sprintf('Initial condition: %s, r0 = %g, dx = %g', ...
                    string(ic.shape), ic.r0, ic.environment.dx));
        end
    end
    methods (Static)
        function gui = start()
            gui = GUI();
            gui.fig.Visible = "off";
            gui.makeComponents();
            gui.fig.Visible = "on";
        end

        function addToPanel(comp, pNum)
            arguments
                comp matlab.graphics.Graphics
                pNum int8
            end
            comp.Layout.Row    = 1 + (pNum > 2);
            comp.Layout.Column = 2 - mod(pNum, 2);
        end

        function [row, lbl] = addLabel(gr, text, row)
            lbl = uilabel(gr, Text=text);
            lbl.Layout.Row = row;
            lbl.Layout.Column = 1;
            row = row+1;
        end

        function d = addDropDown(gr, row, dropItems)
            d = uidropdown(gr, Items=dropItems);
            d.Layout.Row = row;
            d.Layout.Column = [2 3];
        end

        function b = addButton(gr, row, text, cb)
            b = uibutton(gr, Text=text, ButtonPushedFcn=cb);
            b.Layout.Row = row;
            b.Layout.Column = 1;
        end

        function f = addField(gr, row, col, value)
            f = uieditfield(gr, 'numeric', Value=value);
            f.Layout.Row = row;
            f.Layout.Column = col;
        end
    end
end
