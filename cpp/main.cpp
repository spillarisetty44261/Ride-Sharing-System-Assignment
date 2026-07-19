#include <iostream>
#include <vector>
#include <memory>
#include "Ride.h"
#include "StandardRide.h"
#include "PremiumRide.h"
#include "Driver.h"
#include "Rider.h"

// Quick demo of the whole system - builds a few rides, hooks up a
// driver and rider, and prints everything out so you can see it work.
int main() {
    // storing everything as Ride pointers even though the actual
    // objects are StandardRide/PremiumRide - this is what makes the
    // polymorphism below possible
    std::vector<std::unique_ptr<Ride>> rides;
    rides.push_back(std::make_unique<StandardRide>("R100", "Main St", "5th Ave", 4.2));
    rides.push_back(std::make_unique<PremiumRide>("R101", "Airport", "Downtown", 12.5));
    rides.push_back(std::make_unique<StandardRide>("R102", "Library", "Mall", 2.8));
    rides.push_back(std::make_unique<PremiumRide>("R103", "Hotel", "Stadium", 7.0));

    std::cout << "===== All Rides (polymorphic dispatch) =====\n";
    for (const auto& r : rides) {
        // r->fare() runs whichever version actually matches the object
        // it points to - StandardRide's or PremiumRide's - decided at
        // runtime, not compile time
        std::cout << r->rideDetails() << "\n";
    }

    // hook a driver up to a couple of the rides
    Driver driver1("D01", "Alex Chen", 4.9);
    driver1.addRide(rides[0].get());
    driver1.addRide(rides[1].get());

    // and a rider who requested a few
    Rider rider1("U01", "Jordan Lee");
    rider1.requestRide(rides[0].get());
    rider1.requestRide(rides[1].get());
    rider1.requestRide(rides[2].get());

    std::cout << "\n===== Driver Info =====\n";
    driver1.getDriverInfo();

    std::cout << "\n===== Rider History =====\n";
    rider1.viewRides();

    // same distance, two different ride types, to show the fare
    // formulas actually diverge
    std::cout << "\n===== Fare Comparison (same distance, different type) =====\n";
    StandardRide sample1("R200", "Point A", "Point B", 10.0);
    PremiumRide sample2("R201", "Point A", "Point B", 10.0);
    std::cout << "10 miles as StandardRide: $" << sample1.fare() << "\n";
    std::cout << "10 miles as PremiumRide:  $" << sample2.fare() << "\n";

    return 0;
}
