-- Sky tint is painted into each recessed light. The diagonal reflections
-- depend on the angle between the daylight and the moving plane of glass.
local min,max,abs,floor,sin=math.min,math.max,math.abs,math.floor,math.sin
return function(m,side,theta)
  local inside=m.by>=0
  local nx=(inside and m.bx or -m.bx)*.707107
  local ny=abs(m.by)*.707107
  local sweep=side*theta*10.4+nx*3.2
  return function(u,h)
    local x=side*(32-u)
    local q=x+h*.57+sweep
    local c=24
    if h>46 then c=inside and 94 or 59
    elseif h>33 then c=inside and 27 or 94
    elseif h>21 then c=inside and 26 or 25
    else c=inside and 25 or 24 end
    -- Large pieces of sky and reflected window light, kept in clusters.
    if h>48 and h<54 and x> -24 and x< -8 then c=inside and 87 or 94 end
    if h>=39 and x>3 and x<25 and h<44+floor(1.6*sin(x*.23)) then c=inside and 87 or 86 end
    if h<22 and (x<-15 and h<17+.15*abs(x) or x>11 and h<15+.19*x) then
      c=inside and 83 or 69
      if h<15 or x< -23 then c=inside and 70 or 68 end
    end
    if h<13.7 and abs(x)<12.6 then c=inside and 24 or 70 end
    if h>23 and h<28 and x> -11 and x<20 then c=inside and 27 or 25 end
    if (q>9.2 and q<13.5 or q>34.1 and q<38.8) and h>18.5 then
      c=inside and 87 or 27
      if h>33 and h<47 then c=88 end
    end
    if (q>14.5 and q<15.84 or q>40 and q<41.44) and h>31 then c=inside and 28 or 88 end
    if h>51 and x< -3 then c=inside and 94 or 59 end
    if ny<.28 then
      if h>34 and h<47 then c=94 else c=60 end
    elseif nx>.84 and c==25 then c=24 end
    return c
  end
end
