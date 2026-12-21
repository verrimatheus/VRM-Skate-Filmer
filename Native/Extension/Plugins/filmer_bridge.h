#pragma once
#include <cstdint>
#include <string_view>
namespace dingosdk::filmer_light {
inline bool (*bridge)(std::string_view,std::uint64_t,bool,float,float,float,float,float){};
}
