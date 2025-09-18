local t=Def.ActorFrame{}

-- Screens that we can access
local ScreenNames = {
	{"Start","Cave_WelcomeToTheme" },
	{"Options","ScreenOptionsService" },
	{"About","Cave_About" },
	{"Exit","ScreenEdit" },
	{"Dialog Test","DialogTest" },
}

------- Globals -----
local CurrChoice = 1;
------- Globals -----

local function VerifyValues()
	SBank:GetChild("MoveChoice"):play()
	-- Current Menu Choice
	if CurrChoice <= 0 					then CurrChoice = #ScreenNames end
	if CurrChoice >= #ScreenNames+1 	then CurrChoice = 1 end
end

--------------------------------------------------------
-- Input Callback
--------------------------------------------------------
local function ScrollInput(event)
	if not event.PlayerNumber then return end
	if ToEnumShortString(event.type) == "FirstPress" then
		if event.GameButton == "Start" then
			SBank:GetChild("StartSound"):play()
			CAVE:FinishScreen(ScreenNames[CurrChoice][2])
		end
		if event.GameButton == "MenuDown" or event.GameButton == "MenuRight" then
			CurrChoice = CurrChoice + 1
			VerifyValues()
		end
		if event.GameButton == "MenuUp" or event.GameButton == "MenuLeft" then
			CurrChoice = CurrChoice - 1
			VerifyValues()
		end
		MESSAGEMAN:Broadcast("UpdateAllValues")
	end
end

--------------------------------------------------------
-- Additional Actors
--------------------------------------------------------

local Controller = Def.ActorFrame{
	OnCommand=function(self) MESSAGEMAN:Broadcast("UpdateAllValues") SCREENMAN:GetTopScreen():AddInputCallback(ScrollInput) end;
};

local SoundBank = Def.ActorFrame{ OnCommand=function(self) SBank = self end;
	Def.Sound{Name="StartSound",File=THEME:GetPathS("", "Common start")},
	Def.Sound{Name="MoveChoice",File=THEME:GetPathS("", "move")},
};

local StaticItems = Def.ActorFrame{
	Def.Sprite{Name="Title",Texture=THEME:GetPathG("","Title");
	OnCommand=function(self)
		self:xy(S_CX,S_CY-100):zoom(2):Pix()
	end; };
};

local ChoiceStrip = Def.ActorFrame{}

local SaveAnimation = {
	{Frame=0, Delay=0.1},
	{Frame=1, Delay=0.1},
	{Frame=2, Delay=0.1},
	{Frame=3, Delay=0.1},
	{Frame=4, Delay=0.1},
	{Frame=5, Delay=0.1},
	{Frame=2, Delay=0.1},
	{Frame=1, Delay=0.1},
}

for i=1,#ScreenNames do
	ChoiceStrip[#ChoiceStrip+1] = Def.ActorFrame{
		OnCommand=function(self) self:y(30*i) end;

		Def.Sprite{ Texture=THEME:GetPathG("","MyChar");
		OnCommand=function(self) self:SetStateProperties(QuoteAnim.Right.Walk):x(-80):zoom(1.5):Pix() end;
		UpdateAllValuesMessageCommand=function(self) self:visible( CurrChoice == i and true or false) end;
		};

		Def.Sprite{ Texture=THEME:GetPathG("","Save");
		OnCommand=function(self) self:x(80):zoom(1.5):Pix():SetStateProperties(SaveAnimation) end;
		};

		Def.BitmapText{
		Font="Common Normal",
		OnCommand=function(self)
			self:settext( ScreenNames[i][1] ):halign(0):zoom(1):PixelFont():x(-50)
		end;
		};
	};
end

t[#t+1] = Controller
t[#t+1] = SoundBank
t[#t+1] = StaticItems
t[#t+1] = ChoiceStrip..{ OnCommand=function(self) self:Center() end; };

return t;