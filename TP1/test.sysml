part def vehicule {
    attribute mass = engine.mass + chassis.mass + wheels.mass;
    attribute status : vehiculeStatus;
    port engine {
        attribute mass;
    }

    port chassis {
        attribute mass;
    }

    port wheels {
        attribute mass;
        attribute number;
    }
}

attribute def vehiculeStatus {
    attribute gearSetting;
}