// SPDX-License-Identifier: Apache-2.0
#include <doctest.h>

#include <string>

#include "vitals/platform/platform.hpp"

namespace platform = vitals::platform;

TEST_CASE("platform reports a name and an OS") {
    const std::string n = platform::name();
    CHECK((n == "qnx" || n == "posix" || n == "win32"));
    CHECK_FALSE(platform::os_description().empty());
}

TEST_CASE("monotonic clock never goes backwards") {
    std::int64_t prev = platform::monotonic_ns();
    REQUIRE(prev >= 0);
    for (int i = 0; i < 100000; ++i) {
        const std::int64_t now = platform::monotonic_ns();
        REQUIRE(now >= prev);
        prev = now;
    }
}

TEST_CASE("clock tick is positive") {
    CHECK(platform::clock_tick_ns() > 0);
}

TEST_CASE("wall clock reads a present-day date") {
    // Between the start of 2020 and the start of 2100, in nanoseconds since 1970.
    const std::int64_t t = platform::wall_clock_ns();
    CHECK(t > 1577836800LL * 1000000000LL);
    CHECK(t < 4102444800LL * 1000000000LL);
}
