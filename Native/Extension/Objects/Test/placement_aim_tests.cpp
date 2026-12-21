#include "../placement_aim.h"
#include <stdio.h>
using namespace dingosdk::placement_aim;
int main() {
    const double pi=3.141592653589793;
    State idle{};
    for (int i=0; i<300; ++i)
        if (!advance(idle,(i%2?.004:-.004),1,4,1.4,.055,.221,1./60.) || idle.yaw!=0) return 5;
    if (!advance(idle,4,1,0,1.4,.055,.221,.18) || idle.yaw>5.2/30.) return 6;
    for (int fps=30; fps<=120; fps*=2) {
        for(int low=0;low<2;++low) {
            State p{};
            double sum=0, rise=0, rest=0;
            for(int i=0;i<=10*fps;++i) {
                const double t=double(i)/fps, angle=pi*fmin(8,t)/4;
                const double jump=fmax(0,1-pow((t-4)/.45,2))*1.1;
                const State old=p;
                if(!advance(p,4*sin(angle),1+jump,4*cos(angle),low?1.036:1.446,
                            low?.205:.055,low?-.208:.221,1./fps)) return 1;
                if(fabs(wrap(p.yaw-old.yaw))>5.201/fps || fabs(p.pitch-old.pitch)>2.601/fps) return 2;
                if(i>=fps && i<8*fps) sum+=fabs(wrap(angle-p.yaw))*180/pi/(7*fps);
                if(i==fps) rest=p.pitch;
                if(i==4*fps) rise=(p.pitch-rest)*180/pi;
            }
            if(sum>3 || rise<10 || fabs(p.pitch-rest)>.001 || fabs(p.yaw)>.00151) return 3;
            if(advance(p,0,0,0,1,0,0,.01) || advance(p,NAN,0,4,1,0,0,.01)) return 4;
            printf("PASS fps=%d low=%d meanYaw=%.3f rise=%.3f\n",fps,low,sum,rise);
        }
    }
}
