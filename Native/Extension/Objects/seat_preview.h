#pragma once
#include <array>
#include <string_view>
#include <cstdint>
namespace dingosdk::profile_runtime {
struct StudioRig {
    std::string_view upper;
    const char* lower;
    float waist;
    bool standing;
    bool board;
};
inline constexpr StudioRig studio_rigs[] = {
    {"own_bkvrmfilmer_vf_carryfixed", "own_bkvrmfilmer_vf_carrylegs", 1.005f, true, false},
    {"own_bkvrmfilmer_vf_squatfixed", "own_bkvrmfilmer_vf_squatlegs", .405f, false, false},
    {"own_bkvrmfilmer_vf_kneelfixed", "own_bkvrmfilmer_vf_kneellegs", .576f, false, false},
    {"own_bkvrmfilmer_vf_ledgefixed", "own_bkvrmfilmer_vf_ledgelegs", .570f, false, false},
    {"own_bkvrmfilmer_vf_ridefixed", "own_bkvrmfilmer_vf_ridelegs", 1.017f, false, true},
    {"own_bkvrmfilmer_vf_casualfixed", "own_bkvrmfilmer_vf_casuallegs", .978f, true, false},
};
inline constexpr const StudioRig* studio_rig(std::string_view key) {
    for (const auto& rig : studio_rigs)
        if (key == rig.upper || key == rig.lower) return &rig;
    return nullptr;
}
inline constexpr const char* seat_pairs[][2]={
{"own_bkvrmfilmer_vf_carryfixed","own_bkvrmfilmer_vf_carry"},
{"own_bkvrmfilmer_vf_squatfixed","own_bkvrmfilmer_vf_squat"},
{"own_bkvrmfilmer_vf_kneelfixed","own_bkvrmfilmer_vf_kneel"},
{"own_bkvrmfilmer_vf_ledgefixed","own_bkvrmfilmer_vf_ledge"},
{"own_bkvrmfilmer_vf_ridefixed","own_bkvrmfilmer_vf_ride"},
{"own_bkvrmfilmer_vf_casualfixed","own_bkvrmfilmer_vf_casual"},
{"own_bkvrmfilmer_vf_roverfixed","own_bkvrmfilmer_vf_rover"},
{"own_bkvrmfilmer_vf_roverlfixed","own_bkvrmfilmer_vf_roverl"},
{"own_bkvrmfilmer_vf_roverlfixed_led","own_bkvrmfilmer_vf_roverl_led"},
{"own_bkvrmfilmer_vf_roverfixed_led","own_bkvrmfilmer_vf_rover_led"},
{"own_bkvrmfilmer_vf_highfixed","own_bkvrmfilmer_vf_high"},
{"own_bkvrmfilmer_vf_highfixed_led","own_bkvrmfilmer_vf_high_led"},
{"own_bkvrmfilmer_vf_highhand","own_bkvrmfilmer_vf_highphone"},
{"own_bkvrmfilmer_vf_leftfixed","own_bkvrmfilmer_vf_left"},
{"own_bkvrmfilmer_vf_leftfixed_led","own_bkvrmfilmer_vf_left_led"},
{"own_bkvrmfilmer_vf_lefthand","own_bkvrmfilmer_vf_leftphone"},
{"own_bkvrmfilmer_vf_rightfixed","own_bkvrmfilmer_vf_right"},
{"own_bkvrmfilmer_vf_rightfixed_led","own_bkvrmfilmer_vf_right_led"},
{"own_bkvrmfilmer_vf_righthand","own_bkvrmfilmer_vf_rightphone"},

        {"own_bkvrmfilmer_vf_sitphone","own_bkvrmfilmer_vf_sitmobile"},
        {"own_bkvrmfilmer_vf_restphone","own_bkvrmfilmer_vf_restmobile"},
        {"own_bkvrmfilmer_vf_sitfixed","own_bkvrmfilmer_vf_sit"},
        {"own_bkvrmfilmer_vf_sitfixed_led","own_bkvrmfilmer_vf_sit_led"},
        {"own_bkvrmfilmer_vf_restfixed","own_bkvrmfilmer_vf_rest"},
        {"own_bkvrmfilmer_vf_restfixed_led","own_bkvrmfilmer_vf_rest_led"}};
inline const char* filmer_lower(std::string_view item){
    if (const auto* rig = studio_rig(item); rig && rig->upper == item) return rig->lower;
if(item=="own_bkvrmfilmer_vf_roverlfixed" || item=="own_bkvrmfilmer_vf_roverlfixed_led") return "own_bkvrmfilmer_vf_roverllegs";
if(item=="own_bkvrmfilmer_vf_roverfixed" || item=="own_bkvrmfilmer_vf_roverfixed_led") return "own_bkvrmfilmer_vf_roverlegs";
if(item=="own_bkvrmfilmer_vf_highfixed" || item=="own_bkvrmfilmer_vf_highfixed_led" || item=="own_bkvrmfilmer_vf_highhand") return "own_bkvrmfilmer_vf_highlegs";
if(item=="own_bkvrmfilmer_vf_leftfixed" || item=="own_bkvrmfilmer_vf_leftfixed_led" || item=="own_bkvrmfilmer_vf_lefthand") return "own_bkvrmfilmer_vf_leftlegs";
if(item=="own_bkvrmfilmer_vf_rightfixed" || item=="own_bkvrmfilmer_vf_rightfixed_led" || item=="own_bkvrmfilmer_vf_righthand") return "own_bkvrmfilmer_vf_rightlegs";
if(item=="own_bkvrmfilmer_vf_sitfixed" || item=="own_bkvrmfilmer_vf_sitfixed_led" || item=="own_bkvrmfilmer_vf_sitphone") return "own_bkvrmfilmer_vf_sitlegs";
if(item=="own_bkvrmfilmer_vf_restfixed" || item=="own_bkvrmfilmer_vf_restfixed_led" || item=="own_bkvrmfilmer_vf_restphone") return "own_bkvrmfilmer_vf_restlegs";
return nullptr;}
inline const char* articulated_seat(std::string_view key) {
    for(const auto& pair:seat_pairs) if(key==pair[1]) return pair[0];
    return nullptr;
}
template<class Items>
bool full_seat_preview(std::array<std::uint32_t,20>& words,const Items& items) {
    if (words[16]!=4 || words[1]!=0) return false;
    for(const auto& pair:seat_pairs) {
        const auto from=items.find(pair[0]);
        if(from==items.end() || !from->second.build_kit || from->second.hash!=words[0]) continue;
        const auto to=items.find(pair[1]);
        if(to==items.end() || !to->second.build_kit || !to->second.hash) return false;
        words[0]=to->second.hash;
        return true;
    }
    return false;
}
}
