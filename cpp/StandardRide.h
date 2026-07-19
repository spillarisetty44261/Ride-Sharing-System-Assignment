#ifndef STANDARD_RIDE_H
#define STANDARD_RIDE_H

#include "Ride.h"

// Basic ride type - a small flat booking fee plus the standard per-mile
// rate inherited from Ride. Nothing fancy, this is the "normal" option.
class StandardRide : public Ride {
private:
    static constexpr double BOOKING_FEE = 1.00;

public:
    StandardRide(const std::string& rideID,
                 const std::string& pickupLocation,
                 const std::string& dropoffLocation,
                 double distance)
        : Ride(rideID, pickupLocation, dropoffLocation, distance) {}

    // overrides Ride's fare() with the standard pricing formula
    double fare() const override {
        return BOOKING_FEE + (getDistance() * BASE_RATE_PER_MILE);
    }
};

#endif
