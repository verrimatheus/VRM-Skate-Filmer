#pragma once
#include <math.h>

// Angles in radians, Y up, Z forward. State lives only for the physics claim.
namespace dingosdk::placement_aim {
struct State {
    double yaw{}, pitch{}, lean{};
};
inline double wrap(double x) noexcept { return atan2(sin(x), cos(x)); }
inline double limit(double x, double amount) noexcept { return fmax(-amount, fmin(amount, x)); }
inline double follow(double delta, double dt, double tau, double speed) noexcept {
    return limit(delta * -expm1(-dt / tau), speed * dt);
}
// Pivot height, pivot depth and signed optical-axis offset are in world metres.
// Only yaw goes to the rigid placement. Pitch and lean drive articulated visuals.
inline bool advance(State& state, double x, double y, double z, double height, double depth,
                    double offset, double dt) noexcept {
    if (!isfinite(x) || !isfinite(y) || !isfinite(z) || !isfinite(dt) || dt <= 0 ||
        !isfinite(height) || !isfinite(depth) || !isfinite(offset) ||
        fabs(height) > 20 || fabs(depth) > 20 || fabs(offset) > 20) return false;
    const double range = hypot(x, z);
    if (range < .2 || range > 10000 || fabs(y) > 10000) return false;
    // Never turn by more than a 30 Hz frame after a long stall.
    dt = fmin(dt, 1.0 / 30.0);
    const double error = wrap(atan2(x,z) - state.yaw);
    if (fabs(error) > .0015)
        state.yaw = wrap(state.yaw + follow(error, dt, .055, 5.2));
    state.lean += follow(.28 * state.pitch - state.lean, dt, .12, 1.2);
    const double dy = y - height, dz = fmax(.1, range - depth);
    const double target = atan2(dy, dz) - asin(limit(offset / hypot(dy,dz), .95));
    state.pitch += follow(fmax(-.66, fmin(1.01, target)) - state.pitch, dt, .075, 2.6);
    return true;
}
}
