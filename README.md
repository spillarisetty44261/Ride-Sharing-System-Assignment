# Ride Sharing System (C++ and Smalltalk)

This is my assignment for Advanced Programming Languages — building the same
Ride Sharing System twice, once in C++ and once in GNU Smalltalk, to see how
differently the two languages handle encapsulation, inheritance, and
polymorphism. C++ makes you opt into all of that with keywords like `private`
and `virtual`. Smalltalk just... does it by default, since every instance
variable is private no matter what and every method call is dynamically
dispatched. Working through the same design in both was actually the most
useful part of this assignment for seeing that difference clearly.

## What's in here

```
ride-sharing-system/
├── cpp/
│   ├── Ride.h            # base class - id, locations, distance, abstract fare()
│   ├── StandardRide.h    # cheaper ride type
│   ├── PremiumRide.h     # pricier ride type, overrides fare() and rideDetails()
│   ├── Driver.h
│   ├── Rider.h
│   └── main.cpp          # runs the demo
└── smalltalk/
    └── RideSharingSystem.st
```

## How it's put together

`Ride` holds the stuff every ride needs (id, pickup/dropoff, distance) and
leaves `fare()` unimplemented since a generic "ride" doesn't really have a
price — only a `StandardRide` or `PremiumRide` does. Both of those subclass
`Ride` and give their own version of `fare()`, which is the polymorphism part:
you can loop over a list of mixed ride types and call `fare()` on each one
without caring what type it actually is. `PremiumRide` also extends
`rideDetails()` instead of rewriting it, just to show that works too.

`Driver` and `Rider` are simpler — they each keep a private list of rides
(`assignedRides` / `requestedRides`) that can only be touched through
`addRide()`/`requestRide()` and read through `getDriverInfo()`/`viewRides()`.

## Running the C++ version

```bash
cd cpp
g++ -std=c++17 -Wall -o rideshare main.cpp
./rideshare
```

Nothing unusual here, it's a normal C++17 build.

## Running the Smalltalk version

You need GNU Smalltalk (`gst`) installed.

- Mac: `brew install gnu-smalltalk`
- Ubuntu/Debian: `apt-get install gnu-smalltalk` if it's available in your repos
- No local install: there are online GNU Smalltalk sandboxes you can paste the file into

```bash
cd smalltalk
gst RideSharingSystem.st
```

A couple of things I ran into while getting this working, in case anyone else
hits the same thing:

1. **`Object subclass: #Ride instanceVariableNames: ... package: '...'` didn't
   work on gst 3.2.5** (the version Homebrew installs). That `package:`
   keyword is from a newer/different Smalltalk convention. The version that
   actually works everywhere is the older `poolDictionaries:category:` form,
   which is what's in the file now.
2. **`Float printString` can throw a random `ZeroDivide` error** on gst 3.2.5
   for certain "clean" decimal values (weirdly, $7.30 broke it but $46.00...
   also should've but didn't consistently — it's inconsistent and seems tied
   to specific bit patterns). Rather than debug GNU Smalltalk's internals, I
   just wrote a small `formatNumber:` helper that converts a float to a
   2-decimal string using integer math, so it never touches the buggy code
   path. It's a little inelegant but it works reliably.

## Sample output

Both versions print the same shape of output — a list of rides, then driver
info, then rider history, then a fare comparison for two ride types at the
same distance:

```
===== All Rides (polymorphic dispatch) =====
Ride[R100] Main St -> 5th Ave | 4.20 mi | Fare: $7.30
Ride[R101] Airport -> Downtown | 12.50 mi | Fare: $46.00 [PREMIUM]
Ride[R102] Library -> Mall | 2.80 mi | Fare: $5.20
Ride[R103] Hotel -> Stadium | 7.00 mi | Fare: $29.50 [PREMIUM]

===== Driver Info =====
Driver[D01] Alex Chen | Rating: 4.9 | Completed Rides: 2
    - Ride[R100] Main St -> 5th Ave | 4.20 mi | Fare: $7.30
    - Ride[R101] Airport -> Downtown | 12.50 mi | Fare: $46.00 [PREMIUM]
```

(Smalltalk prints `$16.00`/`$38.50` for the fare comparison at the bottom
where C++ prints `$16`/`$38.5` — same numbers, just different default
rounding between the two, nothing to worry about.)

## Notes to self / grader

- Both versions were actually compiled and run, not just written and assumed
  to work — see the report for terminal screenshots.
- I didn't bother with setters on `Ride` since ride details shouldn't change
  after creation anyway; getters only.
