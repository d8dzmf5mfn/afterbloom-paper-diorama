-- Fireside chair, one design with four views. Units are 1/20 floor square.
-- Draw the joinery and the textiles separately, keeping a common floor pivot.
-- The height of each surface also defines its shadow. No mirrored lighting.
local folder=app.fs.filePath(debug.getinfo(1,"S").source:sub(2))
local root=app.fs.filePath(folder)
app.fs.makeAllDirectories(app.fs.joinPath(root,'masters'))
app.fs.makeAllDirectories(app.fs.joinPath(root,'preview','sprites'))
local pal=Palette{fromFile=app.fs.joinPath(root,'src/afterbloom_iso_paper.gpl')}
local P={}
for i=0,95 do
  local c=pal:getColor(i)
  P[i]=app.pixelColor.rgba(c.red,c.green,c.blue,255)
end
local wood={13,14,15,16,17,34,35}
local darkwood={0,1,14,15,16,17,80}
local velvet={68,69,60,24,83,83,94}
local piping={60,24,56,83,94,87,88}
local brass={14,15,32,33,34,35,65}
local quilt={75,39,40,41,42,29,30}
local cream={16,18,47,80,89,38,4}
local abs,min,max,floor,sin,cos,sqrt=math.abs,math.min,math.max,math.floor,math.sin,math.cos,math.sqrt
local W,H=128,120
local xAxis,yAxis,pixels,shade
-- Local axes s across the chair, f from the back to the knees.
local function ink(s,f,h,palkey,level,layer,nS,nF,nH)
  local u,v=s*xAxis[1]+f*yAxis[1],s*xAxis[2]+f*yAxis[2]
  local x,y=floor(64+u-v+.5),floor(84+(u+v)*.5-h+.5)
  local z=u+v+h
  local i=y*W+x
  local old=pixels[i]
  if not old or old.z < z then
    local nx,ny=nS*xAxis[1]+nF*yAxis[1],nS*xAxis[2]+nF*yAxis[2]
    local q=level+1.32*nH+.84*ny-.55*nx
    -- A few pairs of warp threads turn at the edge of a velvet highlight.
    if palkey==velvet and q>3 and q<5.45 then
      local cell=floor(s*.5)+floor(f*.5)+floor(h)
      if cell%6==0 and (x+2*y)%9<4 then q=q+.43 end
    end
    local value=max(1,min(7,floor(q+.50)))
    pixels[i]={z=z,h=h,ramp=palkey,tone=value,layer=layer}
  end
  local sx=floor(64+u-v-h*.46+.5)
  local sy=floor(84+(u+v)*.5+h*.17+.5)
  local j=sy*W+sx
  if not shade[j] or shade[j]>h then shade[j]=h end
end
local function pin(s,f,h,rad,ramp,tone,layer)
  for i=0,26 do
    local a=i*math.pi/13;local c,d=cos(a),sin(a)
    ink(s+c*rad,f+d*rad,h,ramp,tone,layer,c,d,0)
  end
end
local function turned_leg(side,front)
  local s,f=14*side,14*front
  -- Bun feet, a small brass collar and a tapered square joining block.
  local profile={1.96,2.65,2.72,2.40,1.82,1.7,1.96,2.35,2.36,1.96,2.16,2.84,3.0,2.98,2.91}
  for j=0,42 do
    local h=j/3;local n=floor(h)+1
    local r=profile[n]+((profile[n+1] or profile[n])-profile[n])*(h%1)
    local c=wood
    if n==5 or n==10 then c=darkwood end
    if n==8 then c=brass end
    pin(s+.055*(11-h)*side,f+.055*(11-h)*front,h,r,c,3.48+(n==3 and 1 or 0),1)
  end
end
local function rim(s,f,h,hw,hd,ramp,tone,layer)
  for a=-hw,hw,.4 do for side=-1,1,2 do
    ink(s+a,f+side*hd,h,ramp,tone,layer,0,side,0)
  end end
  for a=-hd,hd,.4 do for side=-1,1,2 do
    ink(s+side*hw,f+a,h,ramp,tone,layer,side,0,0)
  end end
end
local function frame()
  for s=-1,1,2 do for f=-1,1,2 do turned_leg(s,f) end end
  for h=10.5,16,.25 do
    local r=(h>=14 and 17.6 or 16.4)
    rim(0,0,h,r,r,h<12 and darkwood or wood,h>15 and 4 or 3.45,1)
  end
  for s=-17,17,.5 do for f=-17,17,.5 do ink(s,f,16,wood,3,1,0,0,1) end end
  for k=-12,12,.5 do
    local top=10.5+2.2*math.sin((k+12)*math.pi/24)
    for h=top,14,.5 do ink(k,16.8,h,wood,3.6,1,0,1,0) end
    if abs(k)%6<1.1 then ink(k,17.9,14.45,brass,5,1,0,1,0) end
  end
end
local function pad()
  -- Crown of the cushion slopes down into the welt.
  for s=-14,14,.28 do for f=-9.7,17.5,.28 do
    local a=max(0,abs(s)-10.6);local b=max(0,abs(f-3.8)-10.4)
    if a*a+b*b<3.4^2 then
      local edge=max(0,3.4-sqrt(a*a+b*b))
      local h=20.8+min(2.6,edge*.94)+.22*cos(s*.35)-.25*cos(f*.27)
      local tint=3.2+.34*sin(f*.36)+.2*cos(s*.55)
      if f< -1 then tint=tint-.7 end
      if abs(s)>9 then tint=tint-.6 end
      if abs(s)<10 and f>9 then tint=tint+.53 end
      if edge<.8 then
        ink(s,f,h,piping,4.3,2,s*.03,f*.031,1)
      else
        ink(s,f,h,velvet,tint,2,s*.022,f*.022,1)
      end
      if edge<.7 then for j=16,h,.4 do
        local c=(j>18.4 and j<19.4) and piping or velvet
        local ns=abs(s)>10.6 and s*.074 or 0
        local nf=abs(f)>10 and f*.072 or 0
        ink(s,f,j,c,2.85+(j-16)*.31,2,ns,nf,0)
      end end
    end
  end end
end
local function arch(s)
  return 52.5+5.0*cos(s*.094)+1.8*cos(s*.30)
end
local function lean(h,s)
  return -12-(h-18)*.132+abs(s)*.088
end
local function back()
  -- Blackwood rear stiles carry into a scalloped top rail.
  for side=-1,1,2 do
    for h=12,54,.29 do
      local s=side*(14.9+.75*math.cos(h*.12))
      local f=lean(h,s)
      local rr=2.22
      if h>47 then rr=2.55+sin(h*1.3)*.6 end
      pin(s,f,h,rr,wood,h>49 and 4.46 or 3.6,3)
    end
  end
  for s=-16,16,.25 do
    local crest=arch(s)
    for h=14.0,crest,.29 do
      local f=lean(h,s)
      local dist=crest-h
      local tone=dist<1.45 and 4.95 or (dist<4 and 3.88 or 2.92)
      -- The back has a recessed field of boards, with a warm raised rail.
      local c=wood
      local recess=0
      if dist>5 and abs(s)<13 and h>21 then
        c=darkwood
        recess=.75
        tone=4.3
        if ((s+12.5)%6.3)<1 then tone=2.7 end
        if ((s+12.5)%6.3)>5.5 then tone=5.5 end
        local d=abs(s)+abs(h-36)*.68
        if abs(d-8)<.7 then c=brass;tone=5.3 end
        if abs(s)<.48 and h>30 and h<42 then c=brass;tone=5.6 end
        if abs(abs(s)-2.0)<1.6 and abs((h-32)-floor(abs(s)) )<1.3 then c=brass;tone=5.7 end
        if abs(abs(s)-2.0)<1.6 and abs((h-36)-floor(abs(s)) )<1.3 then c=brass;tone=5.7 end
      end
      if h<22 and h>18 then
        tone=(h<19.8 and 2.3 or 4.7)
        recess=-.95
      end
      if dist<2.5 and abs(s)>5 and abs(s)<12 then
        tone=4.92
        if dist>1.8 then tone=3.24 end
      end
      ink(s,f-1.85+recess,h,c,tone,3,0,-1,0)
      ink(s,f+1.85,h,wood,dist<2 and 5.0 or 3.4,3,0,1,0)
      if dist<.45 or abs(s)>15.6 then
        for j=-2,2,.32 do ink(s,f+j,h,wood,4.33,3,s*.05,0,1) end
      end
      if dist>4.1 and h>=18 and abs(s)<13.65 then
        local a=13.6-abs(s)
        local b=dist-4.1
        local lip=min(1,a*.47,b*.41)
        local d=2.5+lip*2.4+cos(s*.18)*.86
        local tuft=abs((s+4.5+4.5*(floor((h-21)/9)%2))%9-4.5)+abs((h-21)%9-4.5)
        local p=velvet
        local value=4.01
        if h>42 then value=value+.74 end
        if h<28 then value=value-.65 end
        if min(a,b)<1.1 then p=piping;value=5.24
        elseif min(a,b)<1.8 then value=2.8
        elseif tuft<.8 then p=brass; value=5.4
        elseif tuft<1.7 then value=1.64
        elseif tuft<2.8 then value=value-.8
        elseif tuft>6.2 then value=value+.63 end
        ink(s,f+d,h,p,value,4,s*.04,1,lip*.18)
        if min(a,b)<1.2 then
          for q=1.75,d,.32 do ink(s,f+q,h,velvet,3.05,4,s*.06,0,.1) end
        end
      end
    end
    -- The crest has a narrow glint and one central brass star.
    if abs(s)<3.35 then
      for h=crest-2,crest+1,.38 do
        if abs(s)*.68+abs(h-crest+.6)<2.5 then
          ink(s,lean(h,s)+2.1,h,brass,5.8,3,0,1,.3)
        end
      end
    end
  end
end
local function arms()
  for side=-1,1,2 do
    for h=15,30,.3 do
      local w=1.55+1.1*abs(cos((h-15)*.21))+.37*cos(h*1.65)
      pin(side*15.5,13.45,h,w,(h>23 and h<24) and brass or wood,3.75,5)
    end
    for f=-15,18,.25 do
      local high=33+3*math.cos((f+16)*.122)+.115*(f-4)
      local r=3.2+.5*cos(f*.38)
      if f>15 then r=r*sqrt(max(.04,1-((f-15)/3.4)^2)) end
      local s=side*16
      for a=-r,r,.27 do
        local lid=high-(a/r)^2
        local low=high-3.45-1.3*sin(f*.28)
        if f>12 then low=low-(f-12)*.56 end
        local gloss=3.8
        if a<-r+1.1 or a>r-1.1 then gloss=4.86 end
        if f>9 and f<13 and abs(a)<1.12 then gloss=4.96 end
        if f>-11 and f<4 and a>.76 and a<1.56 then gloss=3.1 end
        ink(s+a,f,lid,wood,gloss,5,a*.23,0,1)
        ink(s+a,f,low,wood,2.36,5,0,0,-1)
        if f>17.6 or abs(a)>r-.4 then for h=low,lid,.38 do
          local face=h-low<1.55 and 2.5 or 3.5
          if f>10.7 and f<15.1 and abs(h-low-2.6)<1.45 then face=4.9 end
          ink(s+a,f,h,wood,face,5,a*.25,f*.045,0)
        end end
      end
    end
  end
end
local function shawl()
  -- The woven runner turns over ONE arm. The fringe hangs under gravity.
  for f=-10,3,.25 do
    local high=33+3*cos((f+16)*.122)+.115*(f-4)
    local billow=.67*cos(f*1.36)+.19*sin(f*3.2)
    for k=-8,23,.3 do
      local s,h,ns,up
      if k<0 then
        s=-11.8+.56*sin(f*.8);h=high+1.2+k;ns=1;up=.13
      elseif k<8 then
        s=-11.8-k;h=high+1.45+billow*.42-(k-4)^2*.051;ns=0;up=1
      else
        s=-19.68-billow*.42;h=high+8.8-k+sin(f)*.33;ns=-1;up=.02
      end
      local t=4.35+billow
      local ramp=quilt
      if k>18 or (k>15 and k<16.4) or abs(f+3.5)>5.75 then ramp=cream end
      if k>20 and (f+10)%3<1.25 then ramp=nil end
      if k<15 and abs(f+3.5)+abs(k-11)<2.75 then ramp=cream end
      if ramp then ink(s,f,h,ramp,t,6,ns,0,up) end
    end
  end
end
local axes={{0,-1},{1,0},{0,1},{-1,0}}
local layers={'Legs and apron','Seat','Crest and stiles','Tufted back','Arms','Handwoven throw'}
local function output(turn)
  pixels={};shade={}
  xAxis=axes[turn+1]
  yAxis=axes[(turn+1)%4+1]
  frame();pad();back();arms();shawl()
  local sprite=Sprite(W,H,ColorMode.RGB)
  sprite:setPalette(pal)
  local cels={sprite.cels[1].image}
  sprite.layers[1].name=layers[1]
  for i=2,#layers do
    local layer=sprite:newLayer();layer.name=layers[i]
    cels[i]=sprite:newCel(layer,1,Image(sprite.spec)).image
  end
  local silhouette=Image(sprite.spec)
  for i,a in pairs(pixels) do
    local x,y=i%W,floor(i/W)
    local edge=not pixels[i-1] or not pixels[i+1] or not pixels[i+W] or not pixels[i-W]
    local contact=false
    for _,q in ipairs({-1,1,-W,W}) do
      if pixels[i+q] and pixels[i+q].z > a.z+11 then contact=true end
    end
    local tone=contact and max(1,a.tone-1) or a.tone
    cels[a.layer]:drawPixel(x,y,P[a.ramp[tone]])
    if edge then
      local c=1
      if not pixels[i-W] and a.h>=15 then c=a.ramp[max(2,tone-1)] end
      if a.layer==6 then c=75 end
      cels[a.layer]:drawPixel(x,y,P[c])
    end
  end
  -- Overlap parts hidden by a nearer cut. For a one-pixel exposed
  -- join, keep the ink with the surrounding part so a layer can be edited.
  for k=1,#layers do
    local cel=cels[k]
    for y=1,H-2 do for x=1,W-2 do
      local i=y*W+x
      if cel:getPixel(x,y)~=0 then
        local n=0;local nearest
        for _,j in ipairs({-1,1,-W,W}) do
          if cel:getPixel((i+j)%W,floor((i+j)/W))~=0 then n=n+1 end
          if pixels[i+j] then nearest=pixels[i+j] end
        end
        if n==0 and nearest and nearest.layer~=k then
          cels[nearest.layer]:drawPixel(x,y,cel:getPixel(x,y))
          cel:drawPixel(x,y,0)
        end
      end
    end end
  end
  for i,h in pairs(shade) do
    silhouette:drawPixel(i%W,floor(i/W),P[h<4 and 1 or 2])
  end
  local out=Image(sprite.spec);out:drawSprite(sprite,1)
  local id='fireside_'..turn
  sprite:saveAs(app.fs.joinPath(root,'masters/'..id..'.aseprite'))
  out:saveAs(app.fs.joinPath(root,'preview/sprites/'..id..'.png'))
  silhouette:saveAs(app.fs.joinPath(root,'preview/sprites/'..id..'_cast.png'))
  sprite:close()
end
for turn=0,3 do output(turn) end
