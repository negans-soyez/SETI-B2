package structure
{
    port def FuelOutPort;
    port def FuelInPort;

    
    part def FuelTankAssembly {
        port FuelTankPort : FuelOutPort;
    }

    part def Engine{
        port EngineFuelPort : FuelInPort;
    }

    interface def FuelInterface{
        end supplierPort : FuelOutPort;
        end consumerPort : FuelInPort;
    }


    part def Vehicule {

        part tankAssy: FuelTankAssembly;
        part eng: Engine;

        interface : FuelInterface connect
            supplierPort ::> tankAssy.FuelTankPort to 
            consumerPort ::> eng.EngineFuelPort;
        
    }

    part vehicule : Vehicule;

}