classdef enumSpreadModel
    enumeration
        entropyCondition
        fendellWolff
    end
    methods
        function windMov = apply(this, windMov, normal)
            switch this
                case enumSpreadModel.entropyCondition
                    windMov = max(windMov, 0);
                case enumSpreadModel.fendellWolff
                    
            end
        end
    end
end