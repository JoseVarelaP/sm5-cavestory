local args = ...
local File = args.File
local Wd = 82
local TAm = args.TileAmmount
local t = Def.ActorFrame{}
local Fr = LoadActor(THEME:GetPathG('',''..File))..{ InitCommand=function(self) self:pause():Pix() end };

t[#t+1] = Fr..{ InitCommand=function(self) self:Plc(0,1,-Wd/2,0) end };
t[#t+1] = Fr..{ InitCommand=function(self) self:Plc(1,0.5,0,0) end };
t[#t+1] = Fr..{ InitCommand=function(self) self:Plc(2,0,Wd/2,0) end };
for i=1,TAm do
t[#t+1] = Fr..{ InitCommand=function(self) self:Plc(3,1,-Wd/2,(8*i)) end };
t[#t+1] = Fr..{ InitCommand=function(self) self:Plc(4,0.5,0,(8*i)) end };
t[#t+1] = Fr..{ InitCommand=function(self) self:Plc(5,0,Wd/2,(8*i)) end };
end
t[#t+1] = Fr..{ InitCommand=function(self) self:Plc(6,1,-Wd/2,(8+8*TAm)) end };
t[#t+1] = Fr..{ InitCommand=function(self) self:Plc(7,0.5,0,(8+8*TAm)) end };
t[#t+1] = Fr..{ InitCommand=function(self) self:Plc(8,0,Wd/2,(8+8*TAm)) end };

return t;