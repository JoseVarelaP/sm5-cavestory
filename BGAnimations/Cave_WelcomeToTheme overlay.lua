------- Globals -----
local TextEvent = 0;
local CurrentTextString = 1;
local t = Def.ActorFrame{};
------- Globals -----

-- This is the fallback text, essencially what will play no matter what.
local TextToPlay = {
	{1,"Hello there, welcome to the theme!"},
	{1,"Sorry, I had to... it's always nice seeing new faces around."},
	{2,"Now, you're about to play an early version of the Cave Story theme for SM5."},
	{1,"One of the mayor things he's trying to accomplish is to make the theme as small as possible."},
	{2,"I do want to mention one thing, you might better not use this theme for any coding learning."},
	{2,"Almost everything is optimized and minimized to the brim that you might not get it."},
	{1,"Feedback would be really appreciated on this, as the creator is working on it every day while in uni!"},
	{1,"So, if you have anything to say, check the contact file that is inside the theme folder."},
	{2,"Just don't go too hard on him, alright? He's a sensible guy."},
};
--------------------------------------------------------
-- Check functions
--------------------------------------------------------
local function CheckForEnd()
	if TextEvent > 1 and TextEvent == #TextToPlay-1 then
		CAVE:FinishScreen( Branch.ToTitle() )
	else
		TextEvent = TextEvent + 1
		MESSAGEMAN:Broadcast("UpdateTextBox")
	end
end

--------------------------------------------------------
-- Input Callback
--------------------------------------------------------
local function ScrollInput(event)
	if not event.PlayerNumber then return end
	if ToEnumShortString(event.type) == "FirstPress" then
		if event.GameButton == "Start" then CheckForEnd() end
		if event.GameButton == "Back" then CAVE:ExitConfirmation(Branch.ToTitle()) end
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
};

t[#t+1] = Controller
t[#t+1] = SoundBank

--------------------------------------------------------
-- Dialog Box
--------------------------------------------------------
local function ReturnString() return TextToPlay[CurrentTextString][2] or "" end
local function ReturnFace() return TextToPlay[CurrentTextString][1] or 0 end

t[#t+1] = CAVE:ShowBox( ReturnString(), S_CX, S_B-140, 3 )..{
	UpdateTextBoxMessageCommand=function(self)
		CurrentTextString = CurrentTextString + 1
		MESSAGEMAN:Broadcast("TEXTBOXRestartTextBox")
		self:GetChild("CharFace"):setstate( ReturnFace() )
		self:GetChild("TextBox"):settext( ReturnString() )
	end;
};



return t;