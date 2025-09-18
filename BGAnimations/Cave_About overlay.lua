local t=Def.ActorFrame{}

--------------------------------------------------------
-- Input Callback
--------------------------------------------------------
local function ScrollInput(event)
	if not event.PlayerNumber then return end
	if ToEnumShortString(event.type) == "FirstPress" then
		if event.GameButton == "Start" then CAVE:FinishScreen( Branch.ToTitle() ) end
	end
end

--------------------------------------------------------
-- Additional Actors
--------------------------------------------------------
local CText = string.format( THEME:GetString("CaveText","Credits"), CAVE.Credits.Prog, CAVE.Credits.OGWork, CAVE:GenSpecialThanks() )

local Controller = Def.ActorFrame{
	OnCommand=function(self) SCREENMAN:GetTopScreen():AddInputCallback(ScrollInput) end;
};

local StaticItems = Def.ActorFrame{
	GenerateBackground("bkLight");
	LoadActor( THEME:GetPathG("","WideInterpreter"), {File="TextBox", TileAmmount=22} )..{
		OnCommand=function(self) self:zoom(2):xy(S_CX,S_CY-180) end;
	};
	Def.BitmapText{ Font="Common Normal", Text=CText,
	OnCommand=function(self) self:Center():zoom(0.8):PixelFont() end; };
};

t[#t+1] = Controller
t[#t+1] = StaticItems

return t;