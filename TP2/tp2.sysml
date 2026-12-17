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

        //******************** Interfaces ***********************/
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
            port torqueIn : ~MechanicalTorque;
            port torqueOut : MechanicalTorque;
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
            port powerIn : PowerInterface;
            port powerOut : ~PowerInterface;
            port powerCtrl : ~Control;
        }

        //******************** STRUCTURE DU SYSTEME ***********************/
        part def EMA_SAD {

            attribute angleStowed : Real = 0;
            attribute angleDeployed : Real = 90;
            attribute maxDeployementTime : Real = 60;
            attribute operatingTempMin : Real = -30;
            attribute operatingTempMax : Real = 85;
            attribute minNumberDeployement : Integer = 10;

            /*part motor: BLDCMotor;
            part gearbox: HarmonicDrive;
            part positionSensor: Encoder;
            part lock: MechanicalLock;
            part controlUnit: EMAController;
            part powerSwitch: PowerControl;*/

            part motor : BLDCMotor {
                port power :>> power;
                port motorCtrl :>> motorCtrl;
                port torque :>> torque;
            }

            part gearbox : HarmonicDrive {
                port torqueIn :>> torqueIn;
                port torqueOut :>> torqueOut;
            }

            part positionSensor : Encoder {
                port torque :>> torque;
                port position :>> position;
            }

            part lock : MechanicalLock {
                port lockCtrl :>> lockCtrl;
                port torque :>> torque;
            }

            part controlUnit : EMAController {
                port can :>> can;
                port telemetry :>> telemetry;
                port position :>> position;
                port motorCtrl :>> motorCtrl;
                port lockCtrl :>> lockCtrl;
                port powerCtrl :>> powerCtrl;
            }

            part powerSwitch : PowerControl {
                port powerIn :>> powerIn;
                port powerOut :>> powerOut;
                port powerCtrl :>> powerCtrl;
            }

            port canPort: CANInterface;
            port powerPort: PowerInterface;
            port telemetryPort: StatusTelemetry;
            port solarPanel : MechanicalTorque;

            connect controlUnit.motorCtrl to  motor.motorCtrl;
            connect controlUnit.lockCtrl to lock.lockCtrl;
            connect controlUnit.powerCtrl to powerSwitch.powerCtrl;
            connect powerSwitch.powerOut to motor.power;
            connect positionSensor.position to controlUnit.position;
            connect motor.torque to gearbox.torqueIn;
            connect gearbox.torqueOut to lock.torque;
            connect gearbox.torqueOut to positionSensor.torque;

            bind canPort = controlUnit.can;
            bind powerPort = powerSwitch.powerIn;
            bind telemetryPort = controlUnit.telemetry;
            bind solarPanel = gearbox.torqueOut;
        }
    }

    package Behaviour {

    }

    package Requirements {
        private import ScalarValues::*;
        private import Structure::*;
        private import ISQ::*;
        private import SI::*;

        requirement def DeploymentAngleRequirement {
            doc /*The EMA shall be capable of rotating the solar array from 0 degree (stowed) to 90 degree (deployed position). */
        
            attribute minAngle: Real;
            attribute maxAngle: Real;

            require constraint angle { minAngle == 0.0 and maxAngle == 90}
        }

        requirement <'REQ-401'> DeploymentAngle : DeploymentAngleRequirement{
            subject ema : EMA_SAD;
            attribute :>> minAngle = ema.angleStowed;
            attribute :>> maxAngle = ema.angleDeployed;
        }

        requirement def DeploymentTimeRequirement {
            doc /*The complete deployment shall be executed in less than 60 seconds */
        
            attribute maxTime: Real;

            require constraint time { maxTime <= 60}
        }

        requirement <'REQ-402'> DeploymentTime : DeploymentTimeRequirement{
            subject ema : EMA_SAD;
            attribute :>> maxTime = ema.maxDeployementTime;
        }

        requirement def PositionFeedbackRequirement {
            doc /*The EMA shall provide angular position feedback with a resolution of at least 0.1 degree*/
        
            attribute resolutionPosition: Real;

            require constraint resolution { resolutionPosition <= 0.1}
        }

        requirement <'REQ-403'> PositionFeedback : PositionFeedbackRequirement{
            subject positionSensor : Encoder;
            attribute :>> resolutionPosition = positionSensor.resolution;
        }


    }
}