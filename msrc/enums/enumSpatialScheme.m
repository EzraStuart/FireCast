classdef enumSpatialScheme    
    enumeration
        upWind
        centralDifferences
    end

    methods
        function getCFL(this)
            switch this
                case enumSpatialScheme.upWind
                    
                case enumSpatialScheme.centralDifferences
                    
            end
        end
    end
end