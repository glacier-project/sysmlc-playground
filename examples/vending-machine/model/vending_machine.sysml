// A vending machine: coins add credit, and once the credit covers the price you
// pick a product.
package VendingMachine {
    private import ScalarValues::*;
    private import SI::*;

    enum def Product :> String {
        enum cola = "cola";
        enum water = "water";
    }

    item def Coin {
        attribute value : Integer;
    }
    item def Selection {
        attribute product : Product;
    }
    item def Dispensed {
        attribute product : Product;
        attribute change : Integer;
    }

    state def VendingMachineBehavior {
        port commPort;

        attribute credit : Integer := 0;
        attribute price : Integer := 3;
        // Give every attribute a default: Rosetta turns it into a state variable of
        // the reactor.
        attribute chosen : Product := Product::water;

        // Checked after every assignment: selling must never take the credit below 0.
        assert constraint creditNonNegative { credit >= 0 }

        entry;
            then idle;

        state idle;
        state paid;

        // Not enough yet: keep the coin and wait for more.
        transition first idle
            accept coin : Coin via commPort
            if credit + coin.value < price
            do assign credit := credit + coin.value
            then idle;
        // Enough: wait for a selection.
        transition first idle
            accept coin : Coin via commPort
            if credit + coin.value >= price
            do assign credit := credit + coin.value
            then paid;
        // Sell the product. What is left of the credit is reported as change.
        transition first paid
            accept sel : Selection via commPort
            do action {
                assign chosen := sel.product;
                assign credit := credit - price;
                send new Dispensed(chosen, credit) via commPort;
            }
            then idle;
    }

    // The test, one step every 0.1 s:
    //   0.1 s  a coin of 2: credit 2, not enough for the price of 3
    //   0.2 s  another coin of 2: credit 4, the machine waits for a selection
    //   0.3 s  select cola, and expect Dispensed back within 5 s
    // Each state sends on entry, so it is already active when the answer comes.
    state def VendingMachineTest {
        attribute verdict : Integer := 0;
        assert constraint testPassed { verdict == 0 }

        port commPort;

        entry; then starting;
        state starting;
        state coin1Wait {
            entry send new Coin(2) via commPort;
        }
        state coin2Wait {
            entry send new Coin(2) via commPort;
        }
        state dispenseWait {
            entry send new Selection(Product::cola) via commPort;
        }
        state fail {
            entry assign verdict := 1;
        }

        transition first starting
            accept after 0.1 [s]
            then coin1Wait;
        transition first coin1Wait
            accept after 0.1 [s]
            then coin2Wait;
        transition first coin2Wait
            accept after 0.1 [s]
            then dispenseWait;
        transition first dispenseWait accept Dispensed via commPort then done;
        transition first dispenseWait accept after 5.0 [s] then fail;
        transition first fail then done;
    }

    part def VendingMachine       { port commPort; exhibit state : VendingMachineBehavior; }
    part def VendingMachineTester { port commPort; exhibit state : VendingMachineTest; }

    part vendingMachineSystem {
        part plant : VendingMachine;
        part tb    : VendingMachineTester;
        interface plant.commPort to tb.commPort;
    }
}
