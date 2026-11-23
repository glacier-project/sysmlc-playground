package ChargingStation {
    private import ScalarValues::*;
    private import NumericalFunctions::*;
    private import SI::*;
    private import ISQ::DurationValue;

    item def PlugIn;
    item def StopRequest;
    item def Reset;
    item def AuthResult {
        attribute code : Integer;
    }
    item def SessionReport {
        attribute energy : Real;
        attribute sessions : Integer;
    }

    // A charging point for electric cars. When a car plugs in, the station checks
    // the cable and locks the connector, then asks for authorization, with a
    // timeout and a limited number of retries. It charges in three phases (ramp
    // up, bulk, top off), pauses to cool down when it gets too hot, and reports
    // the energy of each session.
    state def ChargingStationBehavior {
        port commPort;

        in attribute targetEnergy : Real default 22.0;
        in attribute rampRate : Real default 4.0;
        in attribute bulkRate : Real default 11.0;
        in attribute topOffRate : Real default 3.0;
        in attribute tempLimit : Real default 70.0;
        in attribute coolThreshold : Real default 55.0;
        in attribute maxAuthRetries : Integer default 2;
        // Written as 2.0, not 2, so that it can also be set to a fraction of a second.
        attribute authTimeout : DurationValue default 2.0 [s];
        attribute sessionEnergy : Real := 0.0;
        attribute totalEnergy : Real := 0.0;
        attribute temperature : Real := 30.0;
        attribute sessions : Integer := 0;
        attribute authRetries : Integer := 0;

        assert constraint energyAccounting {
            sessionEnergy >= 0.0 and sessionEnergy <= targetEnergy
            and totalEnergy >= 0.0
        }
        // Bulk charging can overshoot the limit by one step before it stops to cool
        // down, so the check allows 10 degrees more.
        assert constraint thermalEnvelope {
            temperature >= 0.0 and temperature <= tempLimit + 10.0
        }
        assert constraint retryBudget {
            authRetries >= 0 and authRetries <= maxAuthRetries + 1
        }

        entry;
            then idle;

        state idle;

        // Check the cable, then lock the connector.
        state handshake {
            entry;
                then checkCable;
            state checkCable;
            state lockConnector;
            transition first checkCable accept after 0.3 [s] then lockConnector;
            transition first lockConnector accept after 0.4 [s] then done;
        }

        state authorizing;
        state authRetry;
        state rampUp;
        state bulk;
        state cooling;
        state topOff;
        state finishing;
        state faulted;

        transition first idle accept PlugIn via commPort then handshake;
        transition first handshake then authorizing;

        // Authorization. Code 1 means granted. Any other code, or no answer in time,
        // uses up one retry. When the retries run out, the station is faulted.
        transition first authorizing
            accept r : AuthResult via commPort
            if r.code == 1
            do assign authRetries := 0
            then rampUp;
        transition first authorizing
            accept r : AuthResult via commPort
            if r.code != 1
            then authRetry;
        transition first authorizing accept after authTimeout then authRetry;

        transition first authRetry
            if authRetries < maxAuthRetries
            do assign authRetries := authRetries + 1
            then authorizing;
        transition first authRetry
            if authRetries >= maxAuthRetries
            do assign authRetries := authRetries + 1
            then faulted;

        // Charging. As in the thermostat, each phase has a one-second timer that adds
        // energy and heat, and a transition without a trigger that moves on.
        transition first rampUp
            accept after 1 [s]
            do action {
                assign sessionEnergy :=
                    min(sessionEnergy + rampRate, targetEnergy);
                assign temperature := temperature + 3.0;
            }
            then rampUp;
        transition first rampUp
            if sessionEnergy >= targetEnergy * 0.2
            then bulk;

        transition first bulk
            accept after 1 [s]
            do action {
                assign sessionEnergy :=
                    min(sessionEnergy + bulkRate, targetEnergy);
                assign temperature := temperature + 5.0;
            }
            then bulk;
        // These two can both hold at once. SysML allows either, and Rosetta takes
        // the first one declared, so the station cools down first.
        transition first bulk if temperature >= tempLimit then cooling;
        transition first bulk
            if sessionEnergy >= targetEnergy * 0.9
            then topOff;

        transition first cooling
            accept after 1 [s]
            do assign temperature := max(temperature - 8.0, 25.0)
            then cooling;
        transition first cooling if temperature <= coolThreshold then bulk;

        transition first topOff
            accept after 1 [s]
            do action {
                assign sessionEnergy :=
                    min(sessionEnergy + topOffRate, targetEnergy);
                assign temperature := max(temperature - 1.0, 25.0);
            }
            then topOff;
        transition first topOff
            if sessionEnergy >= targetEnergy
            then finishing;

        // A stop request ends the session early, in any phase.
        transition first rampUp accept StopRequest via commPort then finishing;
        transition first bulk accept StopRequest via commPort then finishing;
        transition first cooling accept StopRequest via commPort then finishing;
        transition first topOff accept StopRequest via commPort then finishing;

        // Add the session to the totals and report it.
        transition first finishing
            accept after 0.5 [s]
            do action {
                assign totalEnergy := totalEnergy + sessionEnergy;
                assign sessions := sessions + 1;
                send new SessionReport(sessionEnergy, sessions) via commPort;
                assign sessionEnergy := 0.0;
            }
            then idle;

        transition first faulted
            accept Reset via commPort
            do assign authRetries := 0
            then idle;
    }

    // The test: plug in, get denied once, get granted, and expect the session
    // report within 30 s.
    state def ChargingStationTest {
        attribute verdict : Integer := 0;
        assert constraint testPassed { verdict == 0 }

        port commPort;

        entry; then plugWait;
        state plugWait;
        state authDenyWait;
        state authGrantWait;
        state sessionWait;
        state fail {
            entry assign verdict := 1;
        }

        // 0.2 s: plug in.
        transition first plugWait
            accept after 0.2 [s]
            do send new PlugIn() via commPort
            then authDenyWait;
        // 1.2 s: denied (code 7). The station retries.
        transition first authDenyWait
            accept after 1.0 [s]
            do send new AuthResult(7) via commPort
            then authGrantWait;
        // 1.6 s: granted.
        transition first authGrantWait
            accept after 0.4 [s]
            do send new AuthResult(1) via commPort
            then sessionWait;
        transition first sessionWait accept SessionReport via commPort then done;
        transition first sessionWait accept after 30.0 [s] then fail;
        transition first fail then done;
    }

    part def ChargingStation       { port commPort; exhibit state : ChargingStationBehavior; }
    part def ChargingStationTester { port commPort; exhibit state : ChargingStationTest; }

    part chargingStationSystem {
        part plant : ChargingStation;
        part tb    : ChargingStationTester;
        interface plant.commPort to tb.commPort;
    }
}
