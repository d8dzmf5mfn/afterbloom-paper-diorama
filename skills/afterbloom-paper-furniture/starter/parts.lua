-- Small joinery vocabulary. Work in local units. All palette indices are zero based.
-- The rasterizer tests the visible face after each quarter turn. Layers describe
-- physical parts rather than compositing order.
return function(r)
  local abs,min,max,floor,sin,cos,pi=math.abs,math.min,math.max,math.floor,math.sin,math.cos,math.pi
  local P={r=r}
  local still,sliding={},{}
  local assembling=false
  local support=nil
  local function solid(part,a,b,A,B,lo,hi)
    if not assembling then still[#still+1]={a,b,A,B,lo,hi,part} end
  end
  -- Test the entire swept box, including travel between keys. Positive clearance
  -- keeps a drawer inside its bay even when the camera hides the intersection.
  local legs={}
  function P.clearance(knee)
    -- The upper tenon must actually seat in a rail or the underside of a board.
    -- Check the joint at its centre, not its apparent overlap in the drawing.
    for _,leg in ipairs(legs) do
      local found=false
      for _,v in ipairs(still) do
        if v~=leg.shape and leg.x>=v[1] and leg.x<=v[3] and leg.y>=v[2] and leg.y<=v[4]
          and leg.h>=v[5]-.05 and leg.h<=v[6]+.05 then found=true;break end
      end
      if not found then
        error(('unseated post at (%.1f,%.1f), height %.1f. Seat the post in a rail or use the actual underside height.'):format(leg.x,leg.y,leg.h))
      end
    end
    if knee then
      assert(support,'knee check requires p.frame')
      local left,right=-support.inner,support.inner
      for _,v in ipairs(still) do
        -- Only restrict the front approach. The rear rail is behind the sitter.
        if v[5]<knee[2] and v[4]>0 then
          if v[3]<0 then left=max(left,v[3])
          elseif v[1]>0 then right=min(right,v[1])
          else error('stationary rail blocks the central knee opening') end
        end
      end
      for _,v in ipairs(sliding) do
        if v[5]<knee[2] and v[4]>0 then
          if v[3]<0 then left=max(left,v[3])
          elseif v[1]>0 then right=min(right,v[1])
          else error('move the sliding assembly to one side of the knee opening') end
        end
      end
      assert(right-left>=knee[1],('clear knee width %.1f < %.1f. Widen the whole frame or move the drawer.'):format(right-left,knee[1]))
    end
    for _,q in ipairs(sliding) do
      for _,v in ipairs(still) do
        local ds=min(v[3],q[3])-max(v[1],q[1])
        local df=min(v[4],q[4])-max(v[2],q[2])
        local dz=min(v[6],q[6])-max(v[5],q[5])
        if min(ds,df,dz)>.01 then
          error(('tray hits layer %d at s=%.1f..%.1f f=%.1f..%.1f h=%.1f..%.1f. Move the obstruction or narrow the bay.'):format(v[7],v[1],v[3],v[2],v[4],v[5],v[6]))
        end
      end
    end
  end
  local function oak(v)
    return ({1,13,14,15,16,17,33,34,35})[max(1,min(9,floor(v+.5)))]
  end
  function P.solid(i) return function()return i end end
  function P.flank(level)
    return function(t,h,n,lo,hi)
      local c=level-n*1.46
      if h<lo+.77 then return 14 end
      if h>hi-.8 then return oak(c+.7) end
      if abs(h-lo-1.6-.28*sin(t*.28))<.32 and t%28<17 then c=c-.76 end
      return oak(c)
    end
  end
  -- A solid does not create a hollow. Build open boxes as bottom + four rails.
  function P.stock(part,a,b,A,B,lo,hi,tone,top)
    assert(a<A and b<B and lo<hi,'bad timber bounds')
    solid(part,a,b,A,B,lo,hi)
    tone=tone or 5.1
    local brush=type(tone)=='function' and tone or P.flank(tone)
    local crown=type(top)=='function' and top or P.solid(top or 33)
    r.box(a,b,A,B,lo,hi,part,brush,crown)
    for z=lo,hi,1 do r.shadow(a,b,A,B,z) end
    r.shadow(a,b,A,B,hi)
  end
  -- A breadboard edge, planks of different value, split grain and one knot.
  -- Furnish the local top face with a small inlay function, returning nil elsewhere.
  function P.boards(part,a,b,A,B,z,thick,inlay)
    local width=A-a
    local n=max(2,floor((B-b)/7+.5))
    local pitch=(B-b)/n
    local function grain(x,y)
      local u,v=x-a,y-b
      local rim=min(u,v,A-x,B-y)
      if rim<.8 then return 15 end
      if rim<1.63 then return 35 end
      if u<3.5 or u>width-3.5 then return 33 end
      if abs(min(u,width-u)-4)<.47 then return 15 end
      if inlay then
        local c=inlay(x,y)
        if c then return c end
      end
      local j=floor(v/pitch)
      local yy=v-j*pitch
      if yy<.61 then return 15 end
      if yy<1.24 then return 34 end
      local shade=({6.5,7,5.9,6.34,7.4})[1+j%5]
      local dx=(u-width*.29)*.39
      local dy=v-pitch*1.55
      local radius=dx*dx+dy*dy
      if radius<1.2 then return 15 end
      if abs(radius-5.7)<1.5 then return 16 end
      local ribbon=yy+.47*sin(x*.21+j)+cos(x*.094-j)*.6+dy*math.exp(-radius*.08)
      if abs(ribbon-3.7)<.43 and (u+9*j)%34<21 then shade=shade-.98 end
      if abs(ribbon-4.56)<.36 and (u+9*j)%34<14 then shade=shade+.8 end
      return oak(shade)
    end
    P.stock(part,a,b,A,B,z-thick,z,5.4,grain)
  end
  -- Turned post, including a collar, toe and tenon. The caller chooses locations.
  function P.post(part,s,f,height,radius)
    local pad=radius*1.10
    solid(part,s-pad,f-pad,s+pad,f+pad,0,height)
    legs[#legs+1]={shape=still[#still],x=s,y=f,h=height}
    local sections={{0,.69,3},{.04,.91,5},{.10,1,6},{.15,.63,4},{.19,.61,4},
      {.22,.80,6},{.25,.66,4},{.68,.91,5},{.74,.98,6},{.78,.85,4},
      {.82,1.10,6},{.87,.96,5},{1,.96,4}}
    for i=2,#sections do
      local bottom,l,tone=table.unpack(sections[i-1])
      local top,u=table.unpack(sections[i])
      local slope=(l-u)*radius/((top-bottom)*height)
      local steps=math.ceil(5*max(abs(l-u)*radius,(top-bottom)*height))
      for j=0,steps do
        local z=height*(bottom+(top-bottom)*j/steps)
        local rad=radius*(l+(u-l)*j/steps)
        r.turning(s,f,z,rad,slope,part,function(dx,dy)
          return oak(tone+.5-1.65*dx+.35*dy+max(-1,min(1,slope)))
        end)
        if j%3==0 or j==steps then r.shadow_turn(s,f,z,rad) end
      end
    end
  end
  -- Bail pull with two bosses. Positive f is always the working side.
  function P.pull(part,s,f,h,half)
    for _,sign in ipairs({-1,1}) do
      r.box(s+half*sign-1,f,s+half*sign+1,f+1.8,h-1,h+1.45,part,
        function(_,z,dx) return z<h-.45 and 14 or dx>0 and 33 or 35 end,P.solid(65))
    end
    for i=0,72 do
      local q=i*pi/72
      for j=0,4 do
        local x=s+half*cos(q)
        local z=h-2.7*sin(q)+j*.29
        r.dot(x,f+1.7+sin(q)*1.3,z,part,j<2 and 1 or (i<24 and 65 or 35),0,1,0)
      end
    end
  end
  -- Front faces +f. Depth is measured from the front lip to the back.
  -- At least three units of a sliding box must remain inside the runners.
  function P.tray(part,metal,s,front,z,width,depth,height,travel,t)
    assert(width>=14 and height>=6 and travel>=0 and travel<=depth-3,'tray exceeds rails')
    local lo,hi=s-width/2,s+width/2
    local nose=front+travel*t
    local back=nose-depth
    sliding[#sliding+1]={lo,front-depth,hi,front-1+travel,z,z+height-.65}
    sliding[#sliding+1]={lo-.6,front-1.2,hi+.6,front+.55+travel,z,z+height}
    if support then
      -- The runners stay attached to the underside. The side walls slide
      -- between them, with a lip under the bottom and a stop at the back.
      assert(z>1.5 and z+height<=support.under,'tray must fit beneath the board')
      assert(lo-2.1>=-support.inner and hi+2.1<=support.inner,'tray runners hit posts: increase frame halfWidth or move tray inward')
      assert(front-depth>=-support.depth+1.6,'tray back hits rear rail')
      local part0=support.layer
      for _,x in ipairs({lo-2.1,hi+.8}) do
        P.stock(part0,x,front-depth,x+1.3,front-1.45,z-1.3,support.under,4.3)
      end
      P.stock(part0,lo-2.1,front-depth,lo+1.3,front-1.45,z-1.3,z,4.4)
      P.stock(part0,hi-1.3,front-depth,hi+2.1,front-1.45,z-1.3,z,4.4)
      P.stock(part0,lo-2.1,front-depth-1,hi+2.1,front-depth,z-1.3,support.under,3.0)
    end
    assembling=true
    P.stock(part,lo,back,hi,nose-1,z,z+1,3.5,16)
    P.stock(part,lo,back,hi,back+1,z+1,z+height-1,4.8,33)
    for _,a in ipairs({lo,hi-1.3}) do
      P.stock(part,a,back+1,a+1.3,nose-1,z+1,z+height-.65,5.2,34)
    end
    local function panel(u,h,dx)
      local edge=min(h-z,z+height-h,width/2+.6-abs(u-s))
      if edge<.8 then return 14 end
      if edge<1.6 then return dx<0 and 35 or 33 end
      return oak(5.18-1.12*dx+.44*sin(.4*u+.58*h))
    end
    P.stock(part,lo-.6,nose-1.2,hi+.6,nose+.55,z,z+height,panel,34)
    P.pull(metal,s,nose+.55,z+height*.57,min(4.2,width*.18))
    assembling=false
  end
  -- Upright panel with a gently cut crown. Use it for a rail, crest or shield.
  function P.crest(part,a,A,f,lo,hi,rise,detail)
    solid(part,a,f-1,A,f+1,lo,hi+rise)
    local function top(x)
      return hi+rise*(.5+.5*cos(pi*(2*(x-a)/(A-a)-1)))
    end
    for _,sign in ipairs({-1,1}) do
      local function brush(x,h,dx,l,H)
        if detail then
          local c=detail(x,h,sign)
          if c then return c end
        end
        if H-h<.95 or h-l<.9 or min(x-a,A-x)<.9 then return 14 end
        if H-h<2 or h-l<1.85 then return 34 end
        if H-h<3.2 then return 16 end
        if min(x-a,A-x)<2.5 then return 33 end
        if h-l<3.3 then return 15 end
        return oak(5.2-dx*1.12+.36*cos(h+sin(x*.24)))
      end
      r.wall('f',f+sign,a,A,lo,top,part,brush,sign)
    end
    for _,side in ipairs({-1,1}) do
      r.wall('s',side<0 and a or A,f-1,f+1,lo,hi,part,P.flank(4.7),side)
    end
    for s=a,A,.29 do
      for y=f-1,f+1,.3 do r.dot(s,y,top(s),part,y<f and 35 or 34,0,0,1) end
      r.shadow(s-.5,f-1,s+.5,f+1,top(s))
    end
  end
  -- Inlay drawn in object space. Avoid plotting disconnected points in screen space.
  function P.stamp(rows,key,cx,cy,pitch)
    pitch=pitch or 1
    local n=#rows[1]
    for _,line in ipairs(rows) do assert(#line==n,'inlay rows must have equal length') end
    return function(x,y)
      local j=floor((y-cy)/pitch+#rows/2)+1
      local i=floor((x-cx)/pitch+n/2)+1
      if rows[j] and i>0 and i<=n then return key[rows[j]:sub(i,i)] end
    end
  end
  -- Gold-ruled leather, felt or enamel field, viewed on its actual top plane.
  function P.inset(part,a,b,A,B,h,colors,detail)
    colors=colors or {67,60,24,83,35}
    local function paint(s,f)
      local v=min(s-a,A-s,f-b,B-f)
      local u=max(min(s-a,A-s),min(f-b,B-f))
      if v<.72 then return colors[1] end
      if v<1.5 then return colors[5] end
      if v<2.35 then return colors[2] end
      if u<4.6 and v<3.6 then return colors[5] end
      if detail then local k=detail(s,f);if k then return k end end
      return f<b+3.5 and colors[4] or colors[3]
    end
    r.flat(a,b,A,B,h+.2,part,paint)
  end
  -- Bound ledger, deck of letters or small paper packet. The visible ink is
  -- sparse groupings on a cream field. The binding wraps over the page block.
  function P.folio(part,s,f,z,width,depth,leather)
    local a,b=s-width*.5,f-depth*.5
    local A,B=a+width,b+depth
    P.stock(part,a,b,A,B,z,z+1,3,leather or 60)
    P.stock(part,a+1,b+1,A-.7,B-.7,z+1,z+2,P.solid(37),function(x,y)
      local u,v=x-s,y-f
      if x<a+2 then return leather or 60 end
      if (u-width*.23)^2+(v-depth*.16)^2<2.7 then return 41 end
      if (abs(v+depth*.18)<.51 or abs(v)<.51) and u>2-width*.5 and u<width*.2 and abs(u+1)>.5 then return 47 end
      return y<b+2 and 37 or 5
    end)
  end
  -- Glazed vessel with a recessed mouth, brass collar and optional slender tools.
  function P.vessel(part,s,f,z,radius,height,tools)
    local profile={{0,.64},{.12,.89},{.3,1},{.76,.97},{.84,.78},{.94,.8},{1,.77}}
    local blues={67,60,59,86,87,28}
    for j=2,#profile do
      local h0,r0=table.unpack(profile[j-1])
      local h1,r1=table.unpack(profile[j])
      local slope=radius*(r0-r1)/(height*(h1-h0))
      for k=0,13 do
        local t=k/13
        local h=h0+(h1-h0)*t
        local rad=radius*(r0+(r1-r0)*t)
        r.turning(s,f,z+h*height,rad,slope,part,function(u,v)
          if h>.83 then return u<-.15 and 65 or 34 end
          if h<.1 then return 60 end
          if u<-.31 and u>-.67 and h>.4 and h<.72 then return 28 end
          return blues[max(1,min(6,floor(3.6-1.95*u+slope*.6)))]
        end)
      end
    end
    local mouth=radius*.56
    r.flat(s-mouth,f-mouth,s+mouth,f+mouth,z+height+.1,part,function(x,y)
      if (x-s)^2+(y-f)^2<mouth^2 then return 67 end
    end)
    for i,tool in ipairs(tools or {}) do
      local length,ds,df,col=table.unpack(tool)
      for k=0,160 do
        local u=k/160
        local x,y=s+ds*u,f+df*u
        for dx=-.74,.76,.36 do
          r.dot(x+dx,y,z+height+length*u,part,u>.85 and 15 or dx<-.05 and (col or 35) or 33,0,1,0)
        end
      end
    end
  end
  -- General four-legged case support. Choose the top separately. The posts
  -- end exactly at its underside and the front opening stays free of rails.
  function P.frame(legsPart,railPart,halfWidth,halfDepth,under,radius)
    assert(halfWidth>radius*2 and halfDepth>radius*2 and under>13)
    local a,b=halfWidth,halfDepth
    support={inner=a-radius*1.10,depth=b,under=under,layer=railPart}
    for _,x in ipairs({-a,a}) do
      for _,y in ipairs({-b,b}) do
        P.post(legsPart,x,y,under,radius)
        P.stock(railPart,x-radius,y-radius,x+radius,y+radius,under-4.5,under,5.1,33)
      end
      P.stock(railPart,x-1.45,-b,x+1.45,b,under-5,under,4.5)
    end
    P.stock(railPart,-a,-b-1.4,a,-b+1.4,under-6,under,4.8)
  end
  return P
end
