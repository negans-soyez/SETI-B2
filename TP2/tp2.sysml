package EMA_SD {

    package Structure {

        //******************** SIGNAUX ***********************/
        //signaux externe du système (transmis ou fourni par l'actionneur)
        item def DeploymentCommand;
        item def Position;
        item def MotorCurrent;
        item def Status;
        item def ElectricalPower;

        //Signaux interne du système (entre composants)
        item def ControlSignal;
        item def TelemetrySignal;
        item def MechanicalTorqueSignal;

        //******************** INTERFACES ***********************/
        // Interfaces 
        port def CANInterface {
            in item cmd : DeploymentCommand;
            out item telem : TelemetrySignal;
        }

        port def PowerInterface {
            in item power : ElectricalPower;
        }

        port def  StatusTelemetry {
            out item pos : Position;
            out item motor : MotorCurrent;
            out item status : Status;
        }

        // Interface signaux internes
        port def Control {
            out item ctrl : ControlSignal;
        }

        port def Telemetry {
            out item telem : TelemetrySignal;
        }

        port def MechanicalTorque {
            out item mech : MechanicalTorqueSignal;
        }

        //******************** COMPOSANTS ***********************/
        //composants
        part def EMAController {
            port can : CANInterface;
            port telemetry : StatusTelemetry;
            port motorCtrl : Control;
            port lockCtrl : Control;
            port powerCtrl : Control;
        }

        part def BLDCMotor {
            port power : PowerInterface;
            port motorCtrl : ~Control;
            port torque : MechanicalTorque;
        }

        part def HarmonicDrive {
            port entree : ~MechanicalTorque;
            port sortie : MechanicalTorque;
        }

        part def Encoder {
            attribute resolution = 0.1 ;
            port torque : ~MechanicalTorque;
            port angle : Telemetry;
        }

        part def MechanicalLock {   
            attribute maxTorque = 15;
            port lockCtrl : ~Control;
            port torque : ~MechanicalTorque;
        }

        part def PowerControl {
            port entree : PowerInterface;
            port sortie : ~PowerInterface;
            port powerCtrl : ~Control;
        }

        //******************** STRUCTURE DU SYSTEME ***********************/
        part def EMA_SAD {

            attribute angleStowed = 0;
            attribute angleDeployed = 90;
            attribute maxDeployementTime = 60;
            attribute operatingTempMin = -30;
            attribute operatingTempMax = 85;
            attribute minNumberDeployement = 10;

            part motor: BLDCMotor;
            part gearbox: HarmonicDrive;
            part positionSensor: Encoder;
            part lock: MechanicalLock;
            part controlUnit: EMAController;
            part powerSwitch: PowerControl;

            port canPort: CANInterface;
            port powerPort: PowerInterface;
            port telemetryPort: StatusTelemetry;

        }

    }

    package Behaviour {

    }

    package Requirements {

    }
}