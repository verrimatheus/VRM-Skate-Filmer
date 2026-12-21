-- VRM Skate Filmer 0.6.21. Articulation experiment with rigid fallback.
local O=reskate.objects
local models={own_bkvrmfilmer_vf_high="high",own_bkvrmfilmer_vf_low="low",
    own_bkvrmfilmer_vf_sit="sit",
    own_bkvrmfilmer_vf_rest="rest",
    own_bkvrmfilmer_vf_left="left",
    own_bkvrmfilmer_vf_right="right",
    own_bkvrmfilmer_vf_roll="roll",
}
models.own_bkvrmfilmer_vf_high_led="high"
models.own_bkvrmfilmer_vf_low_led="low"
models.own_bkvrmfilmer_vf_sit_led="sit"
models.own_bkvrmfilmer_vf_rest_led="rest"
models.own_bkvrmfilmer_vf_left_led="left"
models.own_bkvrmfilmer_vf_right_led="right"
models.own_bkvrmfilmer_vf_roll_led="roll"
local seats={}
local standing={}
for _,pose in ipairs({"high","left","right"}) do
    for _,suffix in ipairs({"fixed","fixed_led","hand"}) do
        local item="own_bkvrmfilmer_vf_"..pose..suffix
        models[item]=pose
        seats[item]=true
        standing[item]=true
    end
end
for _,pose in ipairs({"sit","rest"}) do
    for _,suffix in ipairs({"fixed","fixed_led"}) do
        local item="own_bkvrmfilmer_vf_"..pose..suffix
        models[item]=pose
        seats[item]=true
    end
end
for _,pose in ipairs({"high","low","sit","rest","left","right","roll"}) do
    local item="own_bkvrmfilmer_vf_"..pose.."phone"
    models[item]=pose
    if pose=="sit" or pose=="rest" then seats[item]=true end
end
local lensHeight={sit=0.8941,rest=0.7692,left=1.4902,right=1.4835,roll=0.2062}
local actors={}
local blockedUntil=0
local scanAt,level=0,nil
local cfg={lead=.21,range=60,step=math.rad(95)}
local function note(a,msg)
    if msg==a.msg then return end
    a.msg=msg
    local line=tostring(a.id).." "..msg
    reskate.log("VRM Filmer 0.6.21 | "..line)
    pcall(reskate.storage.set,"diagnostico",line)
end
-- Articulated visual path. Only dedicated lower-body placements may draw parts.
-- A complete 0.5.0 item always stays in measurement mode.
local function wrap(x) return math.atan2(math.sin(x),math.cos(x)) end
local E=reskate.entities
local bases={own_bkvrmfilmer_v6base_high="high",own_bkvrmfilmer_v6base_low="low"}
local slots={}
local parts={"torso","leftupper","leftfore","rightupper","rightfore","camera"}
local function detach(a)
    if not a.slot then return end
    for i=1,#parts do pcall(E.remove,a.slot+i) end
    slots[a.slot]=nil
    a.slot=nil
end
local registry={}
local function inspect(a)
    if registry.level~=level then registry={level=level} end
    if not registry.list then
        registry.list=E.blueprints("world/custom/",true) or {}
    end
    local pose=a.pose
    local root="items/customprops/vrm_skate_filmer__vf_"..pose
    local count=0
    local names={}
    for i,part in ipairs(parts) do
        local path=root.."_"..part.."_bp"
        local stem="vrm_skate_filmer__vf_"..pose.."_"..part
        local match=nil
        for _,candidate in ipairs(registry.list) do
            if string.find(string.lower(candidate),stem.."_%d+_%d+_bp$") then
                if match then match=nil break end
                match=candidate
            end
        end
        path=match or path
        names[i]=path
        if E.bounds(path) then count=count+1 end
    end
    local whole=E.bounds(root.."_ecsPrefab")~=nil
    if bases[a.item] and count==#parts then a.names=names end
    a.assets=string.format("parts %d/6 prefab %s",count,tostring(whole))
end
local function frame(p,k,yaw,pitch,h,z,wy,wz)
    local c,s=math.cos(yaw),math.sin(yaw)
    local u,v=math.sin(pitch),math.cos(pitch)
    local dz=k*(wz+u*h-v*z)
    return {matrix={k*c,0,-k*s,0,-k*s*u,v*k,-k*c*u,0,k*s*v,k*u,k*c*v,0,
        p.x+s*dz,p.y+k*(wy-v*h-u*z),p.z+c*dz,1}}
end
-- Two-link solver in world space. Endpoints use the same rest mesh as split.py.
local function plus(a,b) return {a[1]+b[1],a[2]+b[2],a[3]+b[3]} end
local function sub(a,b) return {a[1]-b[1],a[2]-b[2],a[3]-b[3]} end
local function mul(a,s) return {a[1]*s,a[2]*s,a[3]*s} end
local function dot(a,b) return a[1]*b[1]+a[2]*b[2]+a[3]*b[3] end
local function length(a) return math.sqrt(dot(a,a)) end
local function unit(a) return mul(a,1/math.max(1e-8,length(a))) end
local function cross(a,b)
    return {a[2]*b[3]-a[3]*b[2],a[3]*b[1]-a[1]*b[3],a[1]*b[2]-a[2]*b[1]}
end
local function point(m,v)
    local out={}
    for i=1,3 do out[i]=m[12+i]+m[i]*v[1]+m[4+i]*v[2]+m[8+i]*v[3] end
    return out
end
-- Map a segment's local endpoints onto a world-space bone without shearing it.
local function bone(a,b,start,finish,k,body)
    local axis=unit(sub(b,a))
    local world=unit(sub(finish,start))
    -- Shortest rotation from the torso frame avoids roll flips near vertical.
    local function transform(v)
        local out={}
        for i=1,3 do out[i]=(body[i]*v[1]+body[4+i]*v[2]+body[8+i]*v[3])/k end
        return out
    end
    local source=transform(axis)
    local normal=cross(source,world)
    local denom=1+dot(source,world)
    local m={}
    for j=1,3 do
        local v={body[4*j-3]/k,body[4*j-2]/k,body[4*j-1]/k}
        local rotated
        if denom<1e-6 then
            local side=unit(cross(source,math.abs(source[2])<.9 and {0,1,0} or {1,0,0}))
            rotated=sub(mul(side,2*dot(side,v)),v)
        else
            local turn=cross(normal,v)
            rotated=plus(plus(v,turn),mul(cross(normal,turn),1/denom))
        end
        for i=1,3 do m[4*j-4+i]=k*rotated[i] end
        m[4*j]=0
    end
    for i=1,3 do m[12+i]=start[i]-a[1]*m[i]-a[2]*m[4+i]-a[3]*m[8+i] end
    m[16]=1
    return {matrix=m}
end
local function arm(side,body,camera,k,h,z,low)
    local shoulder={side*.226,h,z}
    local elbow={side*.289,h-.285,z+.201}
    local grip={side*.095,h+(low and -.208 or .221)-.046,z+(low and .456 or .354)+side*.035}
    local a=point(body,shoulder)
    local c=point(camera,grip)
    local upper=k*length(sub(elbow,shoulder))
    local fore=k*length(sub(grip,elbow))
    local d=length(sub(c,a))
    local axis=unit(sub(c,a))
    local pole=sub(point(body,elbow),a)
    local bend=unit(sub(pole,mul(axis,dot(axis,pole))))
    local along=math.clamp((upper*upper-fore*fore+d*d)/(2*math.max(d,.0001)),-upper,upper)
    local joint=plus(plus(a,mul(axis,along)),mul(bend,math.sqrt(math.max(0,upper*upper-along*along))))
    return bone(shoulder,elbow,a,joint,k,body),bone(elbow,grip,joint,c,k,body)
end

-- A critically damped pan head. Limit speed and acceleration on both axes.
-- Keep angles unwrapped across the +/-pi seam and ease out on reversals.
local function axisStep(value,rate,delta,dt,frequency,speed,acceleration)
    local n=math.max(1,math.ceil(dt*120))
    local h=dt/n
    local target=value+delta
    for i=1,n do
        local accel=frequency*frequency*(target-value)-2*frequency*rate
        rate=math.clamp(rate+h*math.clamp(accel,-acceleration,acceleration),-speed,speed)
        value=value+h*rate
    end
    return value,rate
end
local function smoothTarget(a,player,now,actual)
    local p=a.origin
    local dx,dz=player.x-p.x,player.z-p.z
    local range=math.sqrt(dx*dx+dz*dz)
    local dt=math.clamp((now-(a.panTime or now))*.001,0,1/30)
    if not a.panTime or now-a.panTime>250 then
        a.pan,a.rate=actual,0
    end
    a.panTime=now
    local angle=math.atan2(dx,dz)
    if a.seat then
        local offset=wrap(angle-a.seat)
        -- Ease to neutral behind the shoulders, without a flip at +/- pi.
        local fade=math.clamp((math.pi-math.abs(offset))/math.rad(68),0,1)
        angle=a.seat+math.clamp(offset,-math.rad(60),math.rad(60))*fade*fade*(3-2*fade)
    end
    local delta=wrap(angle-a.pan)
    if math.abs(delta)>math.rad(165) and a.rate*delta<0 and math.abs(a.rate)>.35 then
        delta=delta+(a.rate>0 and 2*math.pi or -2*math.pi)
    end
    local u=standing[a.item] and math.clamp((6-range)/4,0,1) or 0
    local near=u*u*(3-2*u)
    a.pan,a.rate=axisStep(a.pan,a.rate,delta,dt,23+19*near,4.3+3*near,27+60*near)
    if standing[a.item] and a.pose=="high" then
        local catch=math.clamp((6-range)/3,0,1)
        catch=catch*catch*(3-2*catch)
        local correction=math.clamp(wrap(angle-a.pan),-dt*14,dt*14)
        a.pan=a.pan+catch*correction
        a.rate=a.rate*(1-catch)
    end
    if a.seat then
        local limit=math.rad(60)
        local d=wrap(a.pan-a.seat)
        if math.abs(d)>limit then a.pan=a.seat+math.clamp(d,-limit,limit) a.rate=0 end
    end
    -- The runtime already damps vertical aim. Avoid adding a second pitch delay.
    return vector.create(p.x+math.sin(a.pan)*range,player.y,p.z+math.cos(a.pan)*range)
end
local function visual(a,player,now)
    local p=a.origin
    if bases[a.item] then player=a.artTarget or player end
    if not p or not player.y then return end
    if not a.assets or (not a.names and a.probes<3 and now>=a.probeAt) then
        a.probes=(a.probes or 0)+1 a.probeAt=now+12000
        if a.probes>1 and now>=(registry.refresh or 0) then registry.list=nil registry.refresh=now+5000 end
        a.assets="bounds unavailable"
        if E and E.bounds then pcall(inspect,a) end
    end
    local k=a.scale or 1
    local low=a.pose=="low" or (lensHeight[a.pose] or 2)<1.2
    local hip,z=low and .53 or .94,low and .205 or .055
    local dx,dz=(player.x-p.x)/k,(player.z-p.z)/k
    local range=math.sqrt(dx*dx+dz*dz)
    if range<.25 or range*k>60 then return end
    local dt=math.min(.1,math.max(0,(now-(a.time or now))*.001))
    local yaw=math.atan2(dx,dz)
    local fresh=not a.time or now-a.time>300
    if fresh then a.yaw=yaw a.pitch=0 end
    a.time=now
    local function follow(error,tau,limit)
        return math.clamp(error*(1-math.exp(-dt/tau)),-limit*dt,limit*dt)
    end
    if fresh then a.aimRate,a.pitchRate=0,0 end
    a.yaw,a.aimRate=axisStep(a.yaw,a.aimRate,wrap(yaw-a.yaw),math.min(dt,1/30),21,4.2,24)
    -- The camera leads. Shoulder rotation follows more slowly, with a reach limit.
    if fresh then a.chest=a.yaw end
    a.chest=a.chest+follow(wrap(a.yaw-a.chest),.16,math.rad(185))
    a.chest=a.yaw-math.clamp(wrap(a.yaw-a.chest),-.32,.32)
    local lean=a.pitch*.28
    if a.native then a.yaw,a.pitch,lean=a.native.x,a.native.y,a.native.z end
    local sy=hip+.506*math.cos(lean)+z*math.sin(lean)
    local sz=z*math.cos(lean)-.506*math.sin(lean)
    local dy=(player.y-p.y)/k-sy
    local depth=math.max(.15,range-sz)
    -- Lens axis is offset vertically from the shoulder line, especially in Low Angle.
    local offset=low and -.208 or .221
    if lensHeight[a.pose] then offset=lensHeight[a.pose]-hip-.506 end
    local pitch=math.atan2(dy,depth)-math.asin(math.clamp(offset/math.sqrt(dy*dy+depth*depth),-.95,.95))
    pitch=math.clamp(pitch,math.rad(-38),math.rad(58))
    if not a.native then a.pitch,a.pitchRate=axisStep(a.pitch,a.pitchRate,pitch-a.pitch,math.min(dt,1/30),24,2.2,15) end
    local degrees=math.deg(a.pitch)
    a.minPitch=math.min(a.minPitch or degrees,degrees)
    a.maxPitch=math.max(a.maxPitch or degrees,degrees)
    if a.names and not a.disabled then
        if not a.slot then
            local id=#parts
            while slots[id] do id=id+#parts end
            slots[id]=true a.slot=id
        end
        local body=frame(p,k,a.chest,lean,hip,0,hip,0)
        local camera=frame(p,k,a.yaw,a.pitch,hip+.506,z,sy,sz)
        -- Keep the camera pivot at the torso's shoulder centre while panning.
        local centre={0,hip+.506,z}
        local shift=sub(point(body.matrix,centre),point(camera.matrix,centre))
        for i=1,3 do camera.matrix[12+i]=camera.matrix[12+i]+shift[i] end
        local lu,lf=arm(-1,body.matrix,camera.matrix,k,hip+.506,z,low)
        local ru,rf=arm(1,body.matrix,camera.matrix,k,hip+.506,z,low)
        local transforms={body,lu,lf,ru,rf,camera}
        for i,name in ipairs(a.names) do
            local ok,result=pcall(E.set,a.slot+i,name,transforms[i],false,nil,{solid=false})
            if not ok or not result then
                detach(a) a.disabled=true break
            end
        end
    end
    if now>=(a.visualReport or 0) then
        a.visualReport=now+5000
        local state=a.slot and "requested" or "simulation"
        if a.slot and E.status then
            local ready=0
            for i=1,#parts do
                local status=E.status(a.slot+i)
                if status=="ready" then ready=ready+1 end
                if status=="missing" then
                    detach(a) a.disabled=true state="missing" break
                end
            end
            if ready==#parts then state="ready" end
        end
        pcall(reskate.storage.set,a.item.."_rig",string.format("0.6.21 %s %s %s pitch %.1f min %.1f max %.1f",tostring(a.id),state,a.assets,degrees,a.minPitch,a.maxPitch))
    end
end

local function free(a)
    detach(a)
    if a.owned then pcall(O.physics,a.id,nil) end
    actors[a.id]=nil
end
local function reset()
    for _,a in pairs(actors) do free(a) end
end
local function scan(now)
    local l=reskate.level.current()
    local map=l and l.name
    if level~=map then reset() level=map blockedUntil=0 end
    if not map then return end
    local list=O.list()
    if not list then return end
    local found={}
    for _,o in ipairs(list) do
        if models[o.item] or bases[o.item] then found[o.id]=o end
    end
    for id,a in pairs(actors) do
        if not found[id] or found[id].item~=a.item then free(a) end
    end
    for id,o in pairs(found) do
        if not actors[id] then
            actors[id]={id=id,item=o.item,pose=bases[o.item] or models[o.item],tryAt=now+350}
        end
        actors[id].scale=o.scale
        if seats[o.item] and not standing[o.item] then actors[id].seat=o.heading end
    end
end

local rad,deg=math.rad,math.deg

local nextEdit=0
-- Sample the player even while the editor owns one or more placements.
local track={}
local function samplePlayer(player,now,source)
    if track.level~=level or track.source~=source then track={level=level,source=source} end
    -- Separate per-frame predictor for native aim. Do not change stock move cadence.
    local dt=(now-(track.at or now))*.001
    local px,py,pz=player.x,player.y,player.z
    if dt>0 and dt<=.10 and math.abs(py-track.py)<1.2 then
        local vx,vy,vz=(px-track.px)/dt,(py-track.py)/dt,(pz-track.pz)/dt
        local alpha=1-math.exp(-dt/.042)
        if vx*vx+vz*vz>625 then vx,vz=0,0 track.fx,track.fz=0,0 end
        if vx*track.fx+vz*track.fz<0 then track.fx,track.fz=0,0 end
        track.fx=track.fx+alpha*(vx-track.fx)
        track.fz=track.fz+alpha*(vz-track.fz)
        if vy*track.fy<0 or math.abs(vy)<.08 then track.fy=0 end
        track.fy=track.fy+alpha*(math.clamp(vy,-7,7)-track.fy)
    else
        track.fx,track.fy,track.fz=0,0,0
    end
    -- Rise above recent hip height. Ignore small pumping motions and reacquire on seeks.
    if dt<=0 or dt>.10 or math.abs(py-track.py)>1.2 or (px-track.px)^2+(pz-track.pz)^2>9 then
        track.floorY,track.chest=py,0
    else
        local rise=py-track.floorY
        track.floorY=track.floorY+rise*(1-math.exp(-dt/(rise>0 and 1.45 or .16)))
        local f=math.clamp((rise-.23)/.52,0,1)
        track.chest=track.chest+(.43*f*f*(3-2*f)-track.chest)*(1-math.exp(-dt/.082))
    end
    track.px,track.py,track.pz,track.at=px,py,pz,now
    local dx,dz=player.x,player.z
    -- Estimate horizontal speed over a short window. Ignore teleports.
    if not track.sample or now-track.sample>220 or (dx-track.dx)^2+(dz-track.dz)^2>9 then
        track.vx,track.vz=0,0
        track.sample,track.dx,track.dz=now,dx,dz
    elseif now-track.sample>=48 then
        local seconds=(now-track.sample)*.001
        local vx,vz=(dx-track.dx)/seconds,(dz-track.dz)/seconds
        if vx*vx+vz*vz<625 then
            -- Discard stale momentum on a reversal or sharp brake.
            local old2=track.vx^2+track.vz^2
            if old2>1 and (vx*track.vx+vz*track.vz<=0 or vx^2+vz^2<.25*old2) then
                track.vx,track.vz=0,0
            end
            local alpha=1-math.exp(-seconds/.055)
            track.vx,track.vz=track.vx+alpha*(vx-track.vx),track.vz+alpha*(vz-track.vz)
        else track.vx,track.vz=0,0 end
        track.sample,track.dx,track.dz=now,dx,dz
    end
end
local function aim(a,player,now,lead)
    if now<a.tryAt then return end
    if not a.owned then
        local ok,why=O.physics(a.id,{dynamic=false,surface=false})
        if not ok then a.tryAt=now+1800 note(a,tostring(why)) return end
        a.owned=true
        a.tryAt=now+60
        return
    end
    local m=O.motion(a.id)
    if not m then free(a) return end
    local prev=a.native
    a.native=nil
    if m.editing then a.origin=nil a.prevTime=nil a.panTime=nil return end
    local p=m.position
    -- Standing torso motion includes a tilt compensation offset. Never use it as a placement edit.
    if not a.origin or m.generation~=a.gen or m.edit_revision~=a.anchorRevision or (not standing[a.item] and
        (p.x-a.origin.x)^2+(p.y-a.origin.y)^2+(p.z-a.origin.z)^2>.0001) then
        a.origin,a.gen,a.anchorRevision=p,m.generation,m.edit_revision
        a.pending,a.lastPose=nil,nil
        prev=nil a.panTime=nil
        a.tilt,a.tiltRate,a.tiltAt,a.tiltMax,a.seenMax,a.tiltMin=0,0,nil,0,0,0
        a.gapSum,a.gapPeak,a.gapN,a.commandSum,a.maxStep=0,0,0,0,0
        a.totalHeld,a.totalChecked,a.totalSent,a.totalFailed=0,0,0,0
        a.reportAt,a.count,a.failed,a.held,a.checked=now+(a.pose=="high" and 1500 or 5000),0,0,0,0
        a.sum,a.n,a.peak,a.moving,a.motionSum=0,0,0,0,0
        note(a,bases[a.item] and "fixed base" or (O.aim and "native" or "move"))
    end
    local dx,dz=player.x-a.origin.x,player.z-a.origin.z
    local distance=dx*dx+dz*dz
    if distance<.04 or distance>cfg.range^2 then return end
    local q=m.rotation
    local n=math.sqrt(q[1]^2+q[2]^2+q[3]^2+q[4]^2)
    if n<.9 or n>1.1 then return end
    local x,y,z,w=q[1]/n,q[2]/n,q[3]/n,q[4]/n
    local actual=math.atan2(2*(w*y+x*z),1-2*(y*y+x*x))

    local observed=math.asin(math.clamp(2*(y*z-w*x),-1,1))
    local allowed=O.aim and a.raised and 5.25 or .5
    if x*x+z*z>math.sin(rad(allowed))^2 then note(a,"tilted placement skipped") return end
    -- Never rotate a lower-body placement, even when native aim exists.
    if bases[a.item] then
        a.artTarget={x=player.x+.055*track.fx,y=player.y+track.chest+math.clamp(.055*track.fy,-.22,.22),z=player.z+.055*track.fz}
        return
    end
    local target=math.atan2(dx,dz)
    local speed=math.sqrt(track.vx^2+track.vz^2)
    local err=math.abs(deg(wrap(target-actual)))
    a.sum,a.n,a.peak=a.sum+err,a.n+1,math.max(a.peak,err)
    if speed>1 then a.moving=a.moving+1 a.motionSum=a.motionSum+err end
    if O.aim then
        local low=a.pose=="low" or (lensHeight[a.pose] or 2)<1.2
        local k=a.scale or 1
        -- Update the optical pivot as the shoulders rotate around the waist.
        local lean=prev and prev.z or 0
        local cs,sn=math.cos(lean),math.sin(lean)
        local z0=low and .205 or .055
        local pivot=vector.create(((low and .53 or .94)+.506*cs+z0*sn)*k,(z0*cs-.506*sn)*k,(low and -.208 or .221)*k)
        if lensHeight[a.pose] then pivot=vector.create(pivot.x,pivot.y,(lensHeight[a.pose]-(low and .53 or .94)-.506)*k) end
        local v=math.sqrt(track.fx^2+track.fz^2)
        local r=math.sqrt(distance)
        local lateral=math.abs(dx*track.fz-dz*track.fx)/r
        local rush=standing[a.item] and math.clamp((6-r)/4,0,1)*math.clamp((lateral-3)/6,0,1) or 0
        local look=math.min(.109+.045*rush,(.58+.11*rush)*r/math.max(1,v))*math.clamp((v-.25)/.75,0,1)
        local lift=math.clamp(.055*track.fy,-.22,.22)*math.clamp((math.abs(track.fy)-.15)/.35,0,1)
        if standing[a.item] and a.pose=="high" then
            local close=math.clamp((6-r)/3,0,1)
            look=look+(math.min(.009,look)-look)*close*close*(3-2*close)
        end
        local predicted=vector.create(player.x+look*track.fx,player.y+lift+track.chest,player.z+look*track.fz)
        local paired=prev and a.prevTime and now-a.prevTime<=100
        if paired then
            local gap=math.abs(deg(wrap(prev.x-actual)))
            a.gapN,a.gapSum,a.gapPeak=a.gapN+1,a.gapSum+gap,math.max(a.gapPeak,gap)
        end
        -- Use the camera height for downhill shots, retaining low-angle composition on level ground.
        local dt=math.clamp((now-(a.tiltAt or now))*.001,0,1/30)
        a.tiltAt=now
        local limit=rad(10)
        local lens=(lensHeight[a.pose] or (low and .828 or 1.495))*k
        local chest=player.y+lift+(track.source=="hips" and .48 or 1.45)
        local deltaY=chest-a.origin.y-lens
        local horizontal=math.max(.8,math.sqrt(distance))
        local down=math.atan2(math.min(0,deltaY+.14),horizontal)
        local up=math.atan2(math.max(0,deltaY-math.max(0,1.45-lens)-.14),horizontal)
        local jump=limit*math.clamp((track.chest-.045)/.36,0,1)
        local goal=math.clamp(down<0 and down or math.max(up,jump),-limit,limit)
        a.tilt,a.tiltRate=axisStep(a.tilt,a.tiltRate,goal-a.tilt,dt,19,rad(39),rad(300))
        a.tilt=math.clamp(a.tilt,-limit,limit)
        a.native=O.aim(a.id,smoothTarget(a,predicted,now,actual),pivot,a.tilt)
        if a.native and math.abs(a.tilt)>.0001 then a.raised=true end
        a.tiltMin=math.min(a.tiltMin,a.tilt)
        a.tiltMax=math.max(a.tiltMax,a.tilt)
        a.seenMax=math.max(a.seenMax,observed)
        a.prevTime=now
        if a.native then
            a.count=a.count+1
            a.commandSum=a.commandSum+math.abs(deg(wrap(target-a.native.x)))
            if paired then a.maxStep=math.max(a.maxStep,math.abs(deg(wrap(a.native.x-prev.x)))) end
        else a.failed=a.failed+1 end
        if now>=a.reportAt then
            local line=string.format("0.6.21 %s native mean/max %.2f/%.2f ticks %d refused %d moving %d pitch %.2f",
                tostring(a.id),a.sum/a.n,a.peak,a.count,a.failed,a.moving,deg(a.native and a.native.y or 0))
            line=line..string.format(" tiltMin %.2f tiltMax %.2f seenMax %.2f",deg(a.tiltMin),deg(a.tiltMax),deg(a.seenMax))
            line=line..string.format(" cmdMean %.2f gap %.2f/%.2f pairs %d stepMax %.2f movingMean %.2f",
                a.commandSum/math.max(1,a.count),a.gapSum/math.max(1,a.gapN),a.gapPeak,a.gapN,a.maxStep,a.motionSum/math.max(1,a.moving))
            a.gapSum,a.gapPeak,a.gapN,a.commandSum,a.maxStep=0,0,0,0,0
            pcall(reskate.storage.set,a.item,line)
            if a.moving>=3 then pcall(reskate.storage.set,a.item.."_moving",line) end
            a.reportAt,a.count,a.failed=now+(a.pose=="high" and 1500 or 5000),0,0
            a.sum,a.n,a.peak,a.moving,a.motionSum=0,0,0,0,0
        end
        return
    end
    if a.pending and now-a.sent>=300 then
        a.checked=a.checked+1
        if math.abs(wrap(actual-a.pending))<rad(3) then a.held=a.held+1 end
        a.pending=nil
    end
    if now>=a.reportAt then
        local line=string.format("0.6.21 %s move mean/max %.2f/%.2f moving %d/%d sent %d failed %d held %d/%d goal %.1f actual %.1f",
            tostring(a.id),a.sum/a.n,a.peak,a.moving,a.n,a.count,a.failed,a.held,a.checked,deg(target),deg(actual))
        local function mean(sum,n)
            if n==0 then return "-" end
            return string.format("%.2f",sum/n)
        end
        line=line.." movingMean "..mean(a.motionSum,a.moving).." slowMean "..mean(a.sum-a.motionSum,a.n-a.moving).." fallback "..tostring(a.fallback or 0)
        a.totalHeld=a.totalHeld+a.held
        a.totalChecked=a.totalChecked+a.checked
        a.totalSent=a.totalSent+a.count
        a.totalFailed=a.totalFailed+a.failed
        line=line..string.format(" sessionHeld %d/%d edits %d rejected %d",a.totalHeld,a.totalChecked,a.totalSent,a.totalFailed)
        if a.checked>0 or a.failed>0 then pcall(reskate.storage.set,a.item.."_active",line) end
        a.fallback=0
        pcall(reskate.storage.set,a.item,line)
        if a.moving>=3 then pcall(reskate.storage.set,a.item.."_moving",line) end
        a.reportAt,a.count,a.failed,a.held,a.checked=now+(a.pose=="high" and 1500 or 5000),0,0,0,0
        a.sum,a.n,a.peak,a.moving,a.motionSum=0,0,0,0,0
    end
    if a.pending or (now>=blockedUntil and now<nextEdit) then return end
    lead=math.min(lead,.85*math.sqrt(distance)/math.max(1,speed))
    if speed<.5 then lead=0 end
    local goal=math.atan2(dx+lead*track.vx,dz+lead*track.vz)
    local tolerance=speed<.5 and rad(1) or rad(2)
    if math.abs(wrap(goal-actual))<tolerance then return end
    if now<blockedUntil then
        -- Park validation rejected the layout. Never delete items in the plugin.
        if now<(a.retry or 0) then return end
        if a.lastPose and math.abs(wrap(goal-a.lastPose))<rad(2) and now-a.sent<1500 then return end
        local yaw=wrap(actual+math.clamp(wrap(goal-actual),-cfg.step,cfg.step))
        a.retry=now+255
        local ok,why=O.pose(a.id,a.origin,{0,math.sin(yaw/2),0,math.cos(yaw/2)})
        if ok then
            a.fallback=(a.fallback or 0)+1
            a.pending,a.sent,a.lastPose=yaw,now,yaw
        else
            note(a,tostring(why))
        end
        return
    end
    return {actor=a,goal=goal,p=p,tolerance=tolerance}
end

local function commit(c,now)
    local a=c.actor
    -- Re-read the saved placement at dispatch. Never write a cached position or scale.
    for _,o in ipairs(O.list() or {}) do
        if o.id==a.id and o.item==a.item then
            local p=o.position
            if (p.x-c.p.x)^2+(p.y-c.p.y)^2+(p.z-c.p.z)^2>.0025 then
                note(a,"layout position mismatch") a.tryAt=now+500 return
            end
            local delta=wrap(c.goal-o.heading)
            if math.abs(delta)<c.tolerance then a.tryAt=now+160 return end
            local yaw=wrap(o.heading+math.clamp(delta,-cfg.step,cfg.step))
            nextEdit=now+255
            a.sent=now
            local ok,why=O.move(a.id,p,yaw,o.scale)
            if ok then
                a.pending=yaw
                a.count=a.count+1
                note(a,"move")
            else
                a.failed=a.failed+1
                if string.find(tostring(why),"object that is not installed",1,true) then
                    blockedUntil=now+30000
                    pcall(reskate.storage.set,"last_missing_item",tostring(why))
                else
                    a.tryAt=now+600
                end
                note(a,tostring(why))
            end
            return
        end
    end
end
local function tick()
    local now=reskate.time.now()
    if now>=scanAt then scanAt=now+300 scan(now) end
    if not next(actors) then return end
    local joint=reskate.skater.joint and reskate.skater.joint("hips")
    local player=joint and joint.position or reskate.skater.position()
    if not player then track={} return end
    samplePlayer(player,now,joint and joint.position and "hips" or "root")
    local count=0
    for _ in pairs(actors) do count=count+1 end
    local lead=math.min(.3,math.max(cfg.lead,.13*count))
    local best
    for _,a in pairs(actors) do

        local ok,c=pcall(aim,a,player,now,lead)
        if actors[a.id] and not a.visualError then
            local worked,err=pcall(visual,a,player,now)
            if not worked then detach(a) a.visualError=true note(a,tostring(err)) end
        end
        if not ok then a.tryAt=now+2000 note(a,tostring(c))
        elseif c and (not best or (a.sent or 0)<(best.actor.sent or 0)) then best=c end
    end
    if best then commit(best,now) end
end
local controller={id="controller"}
reskate.on("tick",function()
    local ok,why=pcall(tick)
    if not ok then note(controller,tostring(why)) end
end)
reskate.on("unload",reset)

