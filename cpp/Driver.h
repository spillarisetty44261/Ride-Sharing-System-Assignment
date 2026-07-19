#ifndef DRIVER_H
#define DRIVER_H

#include <string>
#include <vector>
#include <iostream>
#include "Ride.h"

// Represents a driver and the rides they've completed. assignedRides
// is private on purpose - the only way to add to it is through
// addRide(), nobody outside this class can mess with the list directly.
class Driver {
private:
    std::string driverID;
    std::string name;
    double rating;
    std::vector<Ride*> assignedRides;

public:
    Driver(const std::string& driverID, const std::string& name, double rating)
        : driverID(driverID), name(name), rating(rating) {}

    void addRide(Ride* ride) {
        assignedRides.push_back(ride);
    }

    int getRideCount() const {
        return static_cast<int>(assignedRides.size());
    }

    // prints out the driver's info plus every ride they've done
    void getDriverInfo() const {
        std::cout << "Driver[" << driverID << "] " << name
                  << " | Rating: " << rating
                  << " | Completed Rides: " << assignedRides.size() << "\n";
        for (const Ride* r : assignedRides) {
            std::cout << "    - " << r->rideDetails() << "\n";
        }
    }
};

#endif
