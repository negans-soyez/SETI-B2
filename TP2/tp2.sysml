package EMA_SD {
    

    package Structure {
        private import ScalarValues::*;


        //******************** SIGNAUX ***********************/
        //signaux externe du système (transmis ou fourni par l'actionneur)
        item def DeploymentCommand;
        item def Position;
        item def MotorCurrent;
        item def Status;
        item def ElectricalPower;

        //Signaux interne du système (entre composants)
        item def ControlSignal;
        item def FeedBackSignal;
        item def MechanicalTorqueSignal;

        //******************** PORTS ***********************/
        // Interfaces 
        port def CANInterface {
            in item cmd : DeploymentCommand;
            out item telem : FeedBackSignal;
        }

        port def PowerInterface {
            in item power : ElectricalPower;
        }

        port def StatusTelemetry {
            out item pos : Position;
            out item motor : MotorCurrent;
            out item status : Status;
        }

        // Interface signaux internes
        port def Control {
            out item ctrl : ControlSignal;
        }

        port def FeedBack {
            out item telem : FeedBackSignal;
        }

        port def MechanicalTorque {
            out item mech : MechanicalTorqueSignal;
        }

        //******************** INTERFACES ***********************/
        interface def ControlLink {
            end ctrlPort : Control;
            end targetPort : ~Control;
        }

        interface def PowerLink {
            end sourcePort : ~PowerInterface;
            end loadPort : PowerInterface;
        }

        interface def FeedBackLink {
            end sensorPort : FeedBack;
            end ctrlPort : ~FeedBack;
        }

        interface def TorqueLink {
            end outTorque : MechanicalTorque;
            end inTorque : ~MechanicalTorque;
        }

        //******************** COMPOSANTS ***********************/
        //composants
        part def EMAController {
            port can : CANInterface;
            port telemetry : StatusTelemetry;
            port position : ~FeedBack;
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
            attribute resolution : Real = 0.1 ;
            port torque : ~MechanicalTorque;
            port position : FeedBack;
        }

        part def MechanicalLock {   
            attribute maxTorque : Real = 15;
            port lockCtrl : ~Control;
            port torque : ~MechanicalTorque;
        }

        part def PowerControl {
            port entree : PowerInterface;
            port sortie : ~PowerInterface;
            port powerCtrl : ~Control;
        }

        part def SolarPanel {
            port entree : ~MechanicalTorque;
        }

        //******************** STRUCTURE DU SYSTEME ***********************/
        part def EMA_SAD {

            attribute angleStowed : Real = 0;
            attribute angleDeployed : Real = 90;
            attribute maxDeployementTime : Real = 60;
            attribute operatingTempMin : Real = -30;
            attribute operatingTempMax : Real = 85;
            attribute minNumberDeployement : Integer = 10;

            part motor: BLDCMotor;
            part gearbox: HarmonicDrive;
            part positionSensor: Encoder;
            part lock: MechanicalLock;
            part controlUnit: EMAController;
            part powerSwitch: PowerControl;
            part solar: SolarPanel;

            port canPort: CANInterface;
            port powerPort: PowerInterface;
            port telemetryPort: StatusTelemetry;
            port solarPanel : MechanicalTorque;

            /*connect controlUnit.motorCtrl to  motor.motorCtrl;
            connect controlUnit.lockCtrl to lock.lockCtrl;
            connect controlUnit.powerCtrl to powerSwitch.powerCtrl;
            connect powerSwitch.sortie to motor.power;
            connect positionSensor.position to controlUnit.position;
            connect motor.torque to gearbox.entree;
            connect gearbox.sortie to lock.torque;
            connect gearbox.sortie to positionSensor.torque;*/

            // Connexions internes via interface def
            interface : ControlLink connect
                ctrlPort ::> controlUnit.motorCtrl to
                targetPort ::> motor.motorCtrl;

            interface : ControlLink connect
                ctrlPort ::> controlUnit.lockCtrl to
                targetPort ::> lock.lockCtrl;

            interface : ControlLink connect
                ctrlPort ::> controlUnit.powerCtrl to
                targetPort ::> powerSwitch.powerCtrl;

            interface : PowerLink connect
                sourcePort ::> powerSwitch.sortie to
                loadPort ::> motor.power;

            interface : FeedBackLink connect
                sensorPort ::> positionSensor.position to
                ctrlPort ::> controlUnit.position;

            interface : TorqueLink connect
                outTorque ::> motor.torque to
                inTorque ::> gearbox.entree;

            interface : TorqueLink connect
                outTorque ::> gearbox.sortie to
                inTorque ::> lock.torque;

            interface : TorqueLink connect
                outTorque ::> gearbox.sortie to
                inTorque ::> positionSensor.torque;

            bind canPort = controlUnit.can;
            bind powerPort = powerSwitch.entree;
            bind telemetryPort = controlUnit.telemetry;
            bind solarPanel = gearbox.sortie;
        }
    }

    package Behaviour {

    }

    package Requirements {

    }
}