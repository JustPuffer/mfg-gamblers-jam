state = {};
state.current = nil;

state.idle = function(player)
  --player.drawnImg = player.idleImg;
  player.hsp = 0;
  if player.moveDir != 0 then
    player.hsp = player.moveDir * player.spd;
    player.state = run;
  end 
end

state.run = function(player)
  --player.drawnImg = player.runImg;
  player.hsp = player.moveDir * player.spd;
  if player.moveDir == 0 then
    player.state = idle;
  end 
end

state.jump = function(player)
  --player.drawnImg = player.jumpImg;
  player.hsp = player.moveDir * player.spd;

  if player.touchingGround then
    player.state = idle;
  end 
end 

function state.update(player)
  local fn = state[player.state]
  if fn then fn(player) end
end

return state
