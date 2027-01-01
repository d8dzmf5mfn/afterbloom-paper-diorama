-- One cycle lasts 3200 ms. The steam moves in screen space in each view.
-- A short pulse travels up the same path as the curl, gradually lifting
-- the tail clear. Two currents have different heights and launch phases.
local pi,sin,cos,floor,max,min,abs=math.pi,math.sin,math.cos,math.floor,math.max,math.min,math.abs
local tau=2*pi
local function round(a)return floor(a+.5)end
local function ease(t)
  t=max(0,min(t,1))
  return t*t*(3-2*t)
end
local function warm(t,put)
  local p=t*tau
  -- A reflection clings to the light-facing side. Do not translate the
  -- entire tea ellipse to suggest movement. Small ripples break its edge.
  local function stroke(x,y,n,ink)
    for k=0,n-1 do put(7,x+k,y,ink) end
  end
  local wave=sin(p+.4)
  local dx=round(sin(p)*1.4)
  stroke(36+dx,48+round(.68*wave),4,85)
  stroke(36+dx,47+round(.68*wave),3,35)
  stroke(38+dx,46+round(.68*wave),3,35)
  stroke(39+dx,46+round(.68*wave),2,65)
  stroke(43+dx,45+round(.6*wave),2,85)
  stroke(38+round(cos(p)),51,3+round(wave),64)
  stroke(41+round(cos(p)),51,2,85)
  stroke(51+round(cos(p)),52+round(.54*cos(p)),4,85)
  if sin(p-.4)>.15 then stroke(55,51,2+max(0,round(wave)),62) end
  -- Each row intersects a rising ribbon. Its bends are advected upward
  -- with height. Use a trimmed head, shadowed flank and short lit neck.
  local function wisp(q,x0,y0,height,hand)
    for i=1,height do
      local a=i/height
      local radius=1.42+.65*sin(pi*a)
      local phase=tau*(q-a*1.26)
      local bend=sin(phase)*(.49+4.25*a)+sin(2*phase-.43)*.50
      local x=x0+hand*bend+3.4*a*a
      local strength=.59+.41*sin(phase+1.28)
      local fade=ease(a*7)*(1-ease((a-.67)*3.06))
      local spread=fade*(strength+.15*(1-a))
      local r=radius*spread
      if spread>.245 then
        local first=math.ceil(x-r)
        local last=floor(x+r)
        if first>last then first=round(x);last=first end
        for u=first,last do
          local edge=abs(x-u)
          local c=spread<.37 and 19 or spread<.68 and 21 or 5
          if edge>r*.67 and first~=last then c=spread<.52 and 20 or 22 end
          if i<5 then c=57 elseif i>height*.79 and c==19 then c=92 end
          put(8,u,y0-i,c)
        end
      end
    end
  end
  wisp(t+.56,43.9,49,40,1)
  wisp(t+.24,52.9,48,29,-1)
end
local times={}
for i=1,40 do times[i]=i<=4 and 100 or (i>=17 and i<=22) and 60 or i>=39 and 100 or 80 end
local function motion()
  local timeline={}
  local total=0
  for i=1,40 do
    local n=times[i]
    timeline[#timeline+1]={ms=n,phase=total/3200}
    total=total+n
  end
  assert(total==3200)
  return timeline,warm
end
return motion
