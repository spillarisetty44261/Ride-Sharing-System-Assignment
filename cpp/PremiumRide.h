#ifndef PREMIUM_RIDE_H
#define PREMIUM_RIDE_H

#include "Ride.h"

// The fancier ride option - higher booking fee, a luxury surcharge on
// top, and double the per-mile rate. Basically the same idea as
// StandardRide but everything costs more.
class PremiumRide : public Ride {
private:
    static constexpr double PREMIUM_RATE_MULTIPLIER = 2.0;
    static constexpr double BOOKING_FEE = 3.50;
    static constexpr double LUXURY_SURCHARGE = 5.00;

public:
    PremiumRide(const std::string& rideID,
                const std::string& pickupLocation,
                const std::string& dropoffLocation,
                double distance)
        : Ride(rideID, pickupLocation, dropoffLocation, distance) {}

    // completely different pricing than StandardRide even though the
    // method signature is identical - that's the polymorphism part
    double fare() const override {
        return BOOKING_FEE + LUXURY_SURCHARGE +
               (getDistance() * BASE_RATE_PER_MILE * PREMIUM_RATE_MULTIPLIER);
    }

    // reuses Ride's formatting instead of rewriting it, just tacks a
    // tag on the end so you can tell premium rides apart in the output
    std::string rideDetails() const override {
        return Ride::rideDetails() + " [PREMIUM]";
    }
};

#endif
