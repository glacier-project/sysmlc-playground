// A thermostat that simulates its own room: in `heating` the temperature rises by
// 0.8 degrees a second, in `idle` it falls by 0.3, and the mode switches when the
// temperature passes the setpoint plus or minus the hysteresis.
package Thermostat {
    private import ScalarValues::*;
    private import SI::*;
    private import ISQ::DurationValue;

    state def ThermostatBehavior {
        in attribute setpoint : Real default 21.0;
        in attribute hysteresis : Real default 0.5;
        inout attribute temperature : Real := 18.0;

        // Checked at startup and after every assignment: if one fails, the program
        // stops with an error.
        assert constraint tempBand {
            temperature >= 5.0 and temperature <= 40.0
        }
        assert constraint setpointPositive { setpoint > 5.0 }

        entry;
            then heating;

        // Each mode has one timer that changes the temperature every second, and one
        // transition without a trigger that switches mode. A transition without a
        // trigger is checked every time its state is entered, so here once a second.
        state heating;
        state idle;

        transition first heating
            accept after 1 [s]
            do assign temperature := temperature + 0.8
            then heating;
        // Warm enough: stop heating.
        transition first heating
            if temperature >= setpoint + hysteresis
            then idle;
        transition first idle
            accept after 1 [s]
            do assign temperature := temperature - 0.3
            then idle;
        // Too cold: heat again.
        transition first idle
            if temperature <= setpoint - hysteresis
            then heating;
    }

    part def Thermostat { exhibit state : ThermostatBehavior; }

    part thermostatSystem {
        part plant : Thermostat;
    }
}
