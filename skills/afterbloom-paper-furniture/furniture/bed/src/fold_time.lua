-- Spend more of the 24 intervals in the fast middle of the curl. The
-- motion itself is still eased independently along the edge of the quilt.
return function(frame)
  local t=frame/24
  local mid=.561
  local eased=((t-mid)^3+mid^3)/(mid^3+(1-mid)^3)
  return .64*t+.39*eased
end
