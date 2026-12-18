package structure
{
    part def Vehicule;
    part vehicule : Vehicule {

        part tankAssy: FuelTankAssembly;
        part eng: Engine;

        interface : FuelInterface connect
            supplierPort ::> tankAssy.FuelTankPort to 
            consumerPort ::> eng.EngineFuelPort;
        
    }

    part def FuelTankAssembly {
        port FuelTankPort : FuelOutPort;
    }

    part def Engine{
        port EngineFuelPort : FuelInPort;
    }

    port def FuelOutPort;
    port def FuelInPort;

    interface def FuelInterface{
        end supplierPort : FuelOutPort;
        end consumerPort : FuelInPort;
    }

}