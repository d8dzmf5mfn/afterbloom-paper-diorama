-- Test world-space contacts on the fabric mesh, before projective occlusion.
local join=app.fs.joinPath
local root=app.fs.filePath(app.fs.filePath(debug.getinfo(1,'S').source:sub(2)))
local q=dofile(join(root,'src','quilt.lua'))
local r={sx=1,fx=-1,sy=1,fy=1,W=224,H=168}
r.project=function(s,f,z)return 112+s-f,104+(s+f)/2-z end
local max,min,abs=math.max,math.min,math.abs
local samples=0
local low,high,rail,inset,post,mattress=100,0,100,100,100,100
local clashes={}
local peak=0
r.dot=function(s,f,z,p)
  samples=samples+1
  low=min(z,low)
  high=max(high,abs(f))
  peak=max(peak,z)
  local value=abs(f)
  if z<=17.75 then rail=min(rail,value-26.47) end
  if z<17.75 and value<26.47 then clashes.rail=(clashes.rail or 0)+1 end
  if value<24.48 then
    local t=math.max(0,(value-21.95)/2.55)
    local edge=25.8-2.72*(1-math.sqrt(math.max(.001,1-t*t)))
    mattress=min(mattress,z-edge)
    if z<edge then clashes.mattress=(clashes.mattress or 0)+1 end
  end
  if value>23.8 then post=min(post,43.5-abs(s)) end
  inset=min(inset,44.62-abs(s))
end
q.fixed(r)
local at=dofile(join(root,'src','fold_time.lua'))
for i=0,48 do q.lift(r,at(i/2)) end
print('cloth samples',samples,'min height',low,'max width from centre',high,'peak',peak,'rail clearance',rail,'footboard',inset,'post',post,'sheet',mattress)
for k,v in pairs(clashes)do print('intersections',k,v) end
assert(rail>=0 and inset>=0 and post>=0 and mattress>=0 and high<=30)
print('Clearance verified')
