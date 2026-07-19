#ifndef RIDER_H
#define RIDER_H

#include <string>
#include <vector>
#include <iostream>
#include "Ride.h"

// Same idea as Driver but from the rider's side - keeps a private list
// of rides they've requested, only reachable through requestRide() and
// viewRides().
class Rider {
private:
    std::string riderID;
    std::string name;
    std::vector<Ride*> requestedRides;

public:
    Rider(const std::string& riderID, const std::string& name)
        : riderID(riderID), name(name) {}

    void requestRide(Ride* ride) {
        requestedRides.push_back(ride);
    }

    void viewRides() const {
        std::cout << "Rider[" << riderID << "] " << name
                  << " | Ride History (" << requestedRides.size() << "):\n";
        // this loop doesn't care whether each ride is Standard or
        // Premium - rideDetails() just does the right thing either way
        for (const Ride* r : requestedRides) {
            std::cout << "    - " << r->rideDetails() << "\n";
        }
    }
};

#endif
