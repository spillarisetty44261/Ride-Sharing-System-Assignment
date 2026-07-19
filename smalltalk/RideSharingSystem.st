"Ride Sharing System - GNU Smalltalk version
Same design as the C++ version in this project: a Ride base class,
StandardRide/PremiumRide subclasses, and Driver/Rider classes.
Run with: gst RideSharingSystem.st"

"--- Ride: the base class ---
Instance variables in Smalltalk are private by default, there's
no dot-notation or pointer trick that lets other code reach into
another object's variables. So encapsulation here isn't really a
choice I made, it's just how the language works. The accessor
methods below are the only way in or out."
Object subclass: #Ride
    instanceVariableNames: 'rideID pickupLocation dropoffLocation distance'
    classVariableNames: 'BaseRatePerMile'
    poolDictionaries: ''
    category: 'RideSharing'.

Ride class extend [
    "Smalltalk doesn't have constructors like C++ does, so the usual
     pattern is a class-side method that makes a new instance and
     sets it up before handing it back."
    id: anID pickup: aPickup dropoff: aDropoff distance: aDistance [
        | r |
        r := self new.
        r setRideID: anID pickup: aPickup dropoff: aDropoff distance: aDistance.
        ^r
    ]

    baseRatePerMile [
        BaseRatePerMile isNil ifTrue: [ BaseRatePerMile := 1.50 ].
        ^BaseRatePerMile
    ]

    "GNU Smalltalk 3.2.5 (what Homebrew installs) has a bug where
     Float>>printString throws a ZeroDivide error for certain 'clean'
     decimal values like 7.3 or 16.0 - something goes wrong in its
     internal fraction-based printing algorithm. Rather than fight
     that, this just formats a number to 2 decimal places by hand
     using integer math, which never touches the buggy code path."
    formatNumber: aNumber [
        | scaled whole frac fracStr |
        scaled := (aNumber * 100) rounded.
        whole := scaled // 100.
        frac := scaled \\ 100.
        fracStr := frac printString.
        fracStr size = 1 ifTrue: [ fracStr := '0', fracStr ].
        ^whole printString, '.', fracStr
    ]
]

Ride extend [
    "called once from the constructor above, not meant to be used elsewhere"
    setRideID: anID pickup: aPickup dropoff: aDropoff distance: aDistance [
        rideID := anID.
        pickupLocation := aPickup.
        dropoffLocation := aDropoff.
        distance := aDistance.
    ]

    "getters - read only, ride details don't change after creation"
    rideID [ ^rideID ]
    pickupLocation [ ^pickupLocation ]
    dropoffLocation [ ^dropoffLocation ]
    distance [ ^distance ]

    "every real ride type needs its own fare formula, so this just
     throws if you ever call it directly on a plain Ride - basically
     the same idea as a pure virtual function in C++"
    fare [
        ^self subclassResponsibility
    ]

    "default way of printing a ride's info, PremiumRide extends this
     below instead of rewriting it from scratch"
    rideDetails [
        ^'Ride[', rideID, '] ', pickupLocation, ' -> ', dropoffLocation,
          ' | ', (Ride formatNumber: distance), ' mi | Fare: $',
          (Ride formatNumber: self fare)
    ]
]


"--- StandardRide ---
Just inherits everything from Ride and adds its own fare formula:
a small booking fee plus the base per-mile rate."
Ride subclass: #StandardRide
    instanceVariableNames: ''
    classVariableNames: 'BookingFee'
    poolDictionaries: ''
    category: 'RideSharing'.

StandardRide class extend [
    bookingFee [
        BookingFee isNil ifTrue: [ BookingFee := 1.00 ].
        ^BookingFee
    ]
]

StandardRide extend [
    fare [
        ^StandardRide bookingFee + (self distance * Ride baseRatePerMile)
    ]
]


"--- PremiumRide ---
Costs more across the board: bigger booking fee, a luxury surcharge,
and double the per-mile rate. Same fare message as StandardRide, but
totally different math underneath - that's the polymorphism part."
Ride subclass: #PremiumRide
    instanceVariableNames: ''
    classVariableNames: 'BookingFee LuxurySurcharge RateMultiplier'
    poolDictionaries: ''
    category: 'RideSharing'.

PremiumRide class extend [
    bookingFee [
        BookingFee isNil ifTrue: [ BookingFee := 3.50 ].
        ^BookingFee
    ]
    luxurySurcharge [
        LuxurySurcharge isNil ifTrue: [ LuxurySurcharge := 5.00 ].
        ^LuxurySurcharge
    ]
    rateMultiplier [
        RateMultiplier isNil ifTrue: [ RateMultiplier := 2.0 ].
        ^RateMultiplier
    ]
]

PremiumRide extend [
    fare [
        ^PremiumRide bookingFee + PremiumRide luxurySurcharge +
          (self distance * Ride baseRatePerMile * PremiumRide rateMultiplier)
    ]

    "reuses Ride's version with super instead of copy-pasting the
     formatting, just adds a tag on the end"
    rideDetails [
        ^(super rideDetails), ' [PREMIUM]'
    ]
]


"--- Driver ---
Keeps a private list of completed rides. addRide: is the only way to
add to it, getDriverInfo is the only way to read it back."
Object subclass: #Driver
    instanceVariableNames: 'driverID name rating assignedRides'
    classVariableNames: ''
    poolDictionaries: ''
    category: 'RideSharing'.

Driver class extend [
    id: anID name: aName rating: aRating [
        | d |
        d := self new.
        d setDriverID: anID name: aName rating: aRating.
        ^d
    ]
]

Driver extend [
    setDriverID: anID name: aName rating: aRating [
        driverID := anID.
        name := aName.
        rating := aRating.
        assignedRides := OrderedCollection new.
    ]

    addRide: aRide [
        assignedRides add: aRide.
    ]

    rideCount [
        ^assignedRides size
    ]

    getDriverInfo [
        Transcript showCr: 'Driver[', driverID, '] ', name,
            ' | Rating: ', (Ride formatNumber: rating),
            ' | Completed Rides: ', assignedRides size printString.
        assignedRides do: [ :r |
            Transcript showCr: '    - ', r rideDetails.
        ].
    ]
]


"--- Rider ---
Mirrors Driver but from the rider's side - private list of requested
rides, only reachable through requestRide: and viewRides."
Object subclass: #Rider
    instanceVariableNames: 'riderID name requestedRides'
    classVariableNames: ''
    poolDictionaries: ''
    category: 'RideSharing'.

Rider class extend [
    id: anID name: aName [
        | r |
        r := self new.
        r setRiderID: anID name: aName.
        ^r
    ]
]

Rider extend [
    setRiderID: anID name: aName [
        riderID := anID.
        name := aName.
        requestedRides := OrderedCollection new.
    ]

    requestRide: aRide [
        requestedRides add: aRide.
    ]

    viewRides [
        Transcript showCr: 'Rider[', riderID, '] ', name,
            ' | Ride History (', requestedRides size printString, '):'.
        "doesn't matter if each ride is Standard or Premium under the
         hood, rideDetails just dispatches to the right one at runtime"
        requestedRides do: [ :r |
            Transcript showCr: '    - ', r rideDetails.
        ].
    ]
]


"--- putting it all together ---"
| rides driver1 rider1 sample1 sample2 |

rides := OrderedCollection new.
rides add: (StandardRide id: 'R100' pickup: 'Main St' dropoff: '5th Ave' distance: 4.2).
rides add: (PremiumRide id: 'R101' pickup: 'Airport' dropoff: 'Downtown' distance: 12.5).
rides add: (StandardRide id: 'R102' pickup: 'Library' dropoff: 'Mall' distance: 2.8).
rides add: (PremiumRide id: 'R103' pickup: 'Hotel' dropoff: 'Stadium' distance: 7.0).

Transcript showCr: '===== All Rides (polymorphic dispatch) ====='.
rides do: [ :r | Transcript showCr: r rideDetails ].

driver1 := Driver id: 'D01' name: 'Alex Chen' rating: 4.9.
driver1 addRide: (rides at: 1).
driver1 addRide: (rides at: 2).

rider1 := Rider id: 'U01' name: 'Jordan Lee'.
rider1 requestRide: (rides at: 1).
rider1 requestRide: (rides at: 2).
rider1 requestRide: (rides at: 3).

Transcript showCr: ''.
Transcript showCr: '===== Driver Info ====='.
driver1 getDriverInfo.

Transcript showCr: ''.
Transcript showCr: '===== Rider History ====='.
rider1 viewRides.

Transcript showCr: ''.
Transcript showCr: '===== Fare Comparison (same distance, different type) ====='.
sample1 := StandardRide id: 'R200' pickup: 'Point A' dropoff: 'Point B' distance: 10.0.
sample2 := PremiumRide id: 'R201' pickup: 'Point A' dropoff: 'Point B' distance: 10.0.
Transcript showCr: '10 miles as StandardRide: $', (Ride formatNumber: sample1 fare).
Transcript showCr: '10 miles as PremiumRide:  $', (Ride formatNumber: sample2 fare).
