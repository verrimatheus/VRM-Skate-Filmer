#pragma once
#include <optional>
namespace dingosdk {
 // Only valid inside the synchronous, permission-checked objects.pose call.
 struct RoverHeading {
    inline static thread_local std::optional<double> current;
    std::optional<double> saved = current;
    explicit RoverHeading(std::optional<double> value){ current=value; }
    ~RoverHeading(){ current=saved; }
 };
}
