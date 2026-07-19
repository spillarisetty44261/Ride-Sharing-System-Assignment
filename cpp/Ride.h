#ifndef RIDE_H
#define RIDE_H

#include <string>
#include <iomanip>
#include <sstream>

// Base class for all rides. Holds the stuff every ride has in common:
// an ID, pickup/dropoff locations, and the distance traveled.
//
// I made everything here private and only exposed it through getters,
// there's no reason for outside code to be able to change a ride's
// details after it's been created, so no setters either.
//
// fare() is pure virtual because a plain "Ride" doesn't really mean
// anything on its own, only StandardRide/PremiumRide know how to
// actually price a trip. rideDetails() has a default version since
// most of the formatting is the same across ride types.
class Ride {
private:
    std::string rideID;
    std::string pickupLocation;
    std::string dropoffLocation;
    double distance; // miles

protected:
    // subclasses use this as a starting point for their own rates
    static constexpr double BASE_RATE_PER_MILE = 1.50;

public:
    Ride(const std::string& rideID,
         const std::string& pickupLocation,
         const std::string& dropoffLocation,
         double distance)
        : rideID(rideID),
          pickupLocation(pickupLocation),
          dropoffLocation(dropoffLocation),
          distance(distance) {}

    // needs to be virtual since we're deleting through base pointers elsewhere
    virtual ~Ride() = default;

    // getters only - ride details shouldn't change once created
    std::string getRideID() const { return rideID; }
    std::string getPickupLocation() const { return pickupLocation; }
    std::string getDropoffLocation() const { return dropoffLocation; }
    double getDistance() const { return distance; }

    // every ride type has to implement this itself
    virtual double fare() const = 0;

    // default formatting, PremiumRide tacks a bit extra onto this later
    virtual std::string rideDetails() const {
        std::ostringstream out;
        out << std::fixed << std::setprecision(2);
        out << "Ride[" << rideID << "] " << pickupLocation << " -> " << dropoffLocation
            << " | " << distance << " mi | Fare: $" << fare();
        return out.str();
    }
};

#endif
