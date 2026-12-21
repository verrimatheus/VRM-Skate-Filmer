#pragma once
#include "stance.h"
namespace dingosdk::profile_runtime {
struct Footwork {
 double foot[2]{},start{},arc{},phase{},duration{},height{};
 int active=-1,last=-1;
 bool turning=false,gliding=false;
 // Hysteresis prevents toggling between strides and a planted swivel.
 bool glide(double yaw,double range,double dt){
  if(range<4.0)gliding=true;
  if(range>5.0)gliding=false;
  if(!gliding)return false;
  active=last=-1;turning=false;phase=height=0;
  dt=std::clamp(dt,0.,1./30.);
  double mid=center();
  double err=Stance::wrap(yaw-mid);
  double amount=std::clamp(err*(1-std::exp(-dt/.042)),-12*dt,12*dt);
  double spread=std::clamp(Stance::wrap(foot[1]-mid),-12*Stance::deg,12*Stance::deg);
  spread=std::copysign(std::max(0.,std::abs(spread)-dt*2.5),spread);
  foot[0]=Stance::wrap(mid+amount-spread);
  foot[1]=Stance::wrap(mid+amount+spread);
  return true;
 }
 double center()const{return Stance::wrap(foot[0]+.5*Stance::wrap(foot[1]-foot[0]));}
 // Shift both foot frames only when a pass is about to exhaust torso travel.
 double pivot(double yaw,double dt,double weight){
  double error=Stance::wrap(yaw-center());
  double excess=error-std::clamp(error,-36*Stance::deg,36*Stance::deg);
  dt=std::clamp(dt,0.,1./30.);
  double shift=weight*std::clamp(excess*(1-std::exp(-dt/.026)),-11*dt,11*dt);
  if(std::abs(shift)<.0001)return 0;
  for(auto& a:foot)a=Stance::wrap(a+shift);
  start=Stance::wrap(start+shift);
  return shift;
 }
 int advance(double yaw,double dt,double nearWeight=0){
  constexpr double d=Stance::deg;
  double error=Stance::wrap(yaw-center());
  double urgency=std::clamp((std::abs(error)/d-16)/20.,0.,1.);
  double fast=nearWeight*urgency*urgency*(3-2*urgency);
  if(active<0){
   if(std::abs(error)>(32-9*nearWeight)*d)turning=true;
   if(std::abs(error)<16*d)turning=false;
   int i=last<0?(error>0?1:0):1-last;
   double gap=Stance::wrap(foot[1-i]-foot[i]);
   if(!turning && std::abs(gap)<.002)return -1;
   double bound=(16+7*fast)*d;
   double lead=turning?std::clamp(Stance::wrap(yaw-foot[1-i])-std::copysign(12*d,error),-bound,bound):0;
   double reach=(28+16*fast)*d;
   arc=std::clamp(gap+lead,-reach,reach);
   if(std::abs(arc)<.01){if(!turning)return -1; arc=gap;}
   active=i;start=foot[i];phase=0;
   double normal=std::clamp(.30-.13*std::abs(error),.185,.29);
   duration=normal+fast*(.119-normal);
  }
  int i=active;
  phase=std::min(1.,phase+std::clamp(dt,0.,1./30.)/duration);
  double t=phase;
  // Blend in minimum jerk for a quieter takeoff and landing.
  double u=t*t*(3-2*t),v=t*t*t*(10+t*(6*t-15));
  foot[i]=Stance::wrap(start+arc*(.75*u+.25*v));
  // Slightly earlier peak with a longer, softer descent.
  double bell=4*t*(1-t);
  height=std::min(.032,std::abs(arc)*.088)*bell*bell*bell*(1.20-.40*t);
  if(phase>=1){last=i;active=-1;}
  return i;
 }
};
}
