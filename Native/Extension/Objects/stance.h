#pragma once
#include <array>
#include <cmath>
#include <algorithm>
namespace dingosdk::profile_runtime {
struct Stance {
 double angle{},speed{};
 bool ready{},moving{};
 static constexpr double deg=3.141592653589793/180.;
 static double wrap(double a){return std::atan2(std::sin(a),std::cos(a));}
 double constrain(double yaw,double nearWeight=0) const {
  double cap=(42+10*nearWeight)*deg;
  return wrap(angle+std::clamp(wrap(yaw-angle),-cap,cap));
 }
 static double closePan(double filtered,double target,double dt,double nearWeight){
  double error=wrap(target-filtered);
  double gain=nearWeight*std::clamp((std::abs(error)-.3*deg)/(2*deg),0.,1.);
  dt=std::clamp(dt,0.,1./30.);
  return wrap(filtered+gain*std::clamp(error*(1-std::exp(-dt/.009)),-10.*dt,10.*dt));
 }
 std::array<float,4> rotation()const{return {0,float(std::sin(angle*.5)),0,float(std::cos(angle*.5))};}
 void step(double yaw,double dt,double nearWeight=0){
  dt=std::clamp(dt,0.,1./30.);
  double e=wrap(yaw-angle);
  if(std::abs(e)>(32-9*nearWeight)*deg)moving=true;
  if(std::abs(e)<15*deg)moving=false;
  double cap=(180+90*nearWeight)*deg;
  double goal=moving?std::clamp((8+4*nearWeight)*(e-std::copysign(12*deg,e)),-cap,cap):0;
  speed+=(goal-speed)*(1-std::exp(-dt/.075));
  if(std::abs(speed)<.001 && !moving)speed=0;
  angle=wrap(angle+speed*dt);
 }
};
}
